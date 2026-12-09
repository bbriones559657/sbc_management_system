-- IT14 Lab Exam 2, Round 2 corrections (2026-12-09)
-- DEF-03: dispose_inventory_lot accepted a blank reason and saved "Waste".
-- DEF-04: a menu variant could be saved with a price of 0.00.

-- DEF-03 ---------------------------------------------------------------
create or replace function public.dispose_inventory_lot(
  p_inventory_lot_id uuid,
  p_movement_type text,
  p_quantity numeric,
  p_reason text default null,
  p_client_request_id uuid default null
)
returns public.inventory_lots
language plpgsql
security definer
set search_path to 'public'
as $function$
declare
  v_request_result uuid;
  v_lot public.inventory_lots%rowtype;
  v_type text;
begin
  v_request_result := public.claim_client_request(
    p_client_request_id, 'LOT_DISPOSAL'
  );
  if v_request_result is not null then
    select * into v_lot from public.inventory_lots where id = v_request_result;
    return v_lot;
  end if;

  if not public.has_permission('inventory.adjust') then
    raise exception 'Permission denied';
  end if;

  v_type := upper(btrim(coalesce(p_movement_type,'')));

  if v_type not in ('WASTE','DAMAGED','EXPIRED') then
    raise exception 'Lot disposal type must be WASTE, DAMAGED, or EXPIRED';
  end if;

  if p_quantity is null or p_quantity <= 0 then
    raise exception 'Quantity must be greater than zero';
  end if;

  -- DEF-03: a written reason is required for traceability.
  if nullif(btrim(coalesce(p_reason,'')), '') is null then
    raise exception 'A disposal reason is required for traceability';
  end if;

  select *
  into v_lot
  from public.inventory_lots
  where id = p_inventory_lot_id
  for update;

  if not found or v_lot.status <> 'AVAILABLE' or v_lot.remaining_quantity <= 0 then
    raise exception 'Inventory lot is unavailable';
  end if;

  if p_quantity > v_lot.remaining_quantity then
    raise exception 'Quantity exceeds remaining lot stock';
  end if;

  update public.inventory_lots
  set
    remaining_quantity = remaining_quantity - p_quantity,
    status = case
      when remaining_quantity - p_quantity <= 0 then 'DEPLETED'
      else status
    end
  where id = p_inventory_lot_id
  returning * into v_lot;

  insert into public.stock_movements(
    inventory_item_id,
    inventory_lot_id,
    movement_type,
    quantity_delta,
    unit_cost_base,
    reference_type,
    reference_id,
    reason,
    recorded_by
  )
  values (
    v_lot.inventory_item_id,
    v_lot.id,
    v_type,
    -p_quantity,
    v_lot.unit_cost_base,
    'LOT_DISPOSAL',
    v_lot.id,
    btrim(p_reason),
    auth.uid()
  );
  perform public.record_client_request(
    p_client_request_id, 'LOT_DISPOSAL', v_lot.id
  );

  return v_lot;
end;
$function$;

-- DEF-04 ---------------------------------------------------------------
-- Selling price must be greater than zero. NOT VALID keeps any older rows
-- readable; every new or edited variant is checked.
create or replace function public.guard_menu_variant_price()
returns trigger
language plpgsql
set search_path to 'public'
as $function$
begin
  if new.price is null or new.price <= 0 then
    raise exception 'Selling price must be greater than zero';
  end if;
  return new;
end;
$function$;

drop trigger if exists trg_guard_menu_variant_price on public.menu_variants;
create trigger trg_guard_menu_variant_price
  before insert or update of price on public.menu_variants
  for each row execute function public.guard_menu_variant_price();

-- Hide any variant already saved at 0.00 (e.g. the FT-26 "Free Water" record)
-- so it no longer appears on the POS. Done before the check is added.
update public.menu_variants set is_active = false where price <= 0 and is_active;

alter table public.menu_variants
  drop constraint if exists menu_variants_price_positive;
alter table public.menu_variants
  add constraint menu_variants_price_positive check (price > 0) not valid;
