/// A slice of a consistently ordered list. A following page is available
/// when the repository fetched one extra record beyond [items].
class PagedResult<T> {
  final List<T> items;
  final bool hasMore;

  const PagedResult({required this.items, required this.hasMore});
}
