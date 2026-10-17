import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sbc_management_system/models/order_record.dart';
import 'package:sbc_management_system/screens/orders/orders_screen.dart';

import 'support/fake_order_repository.dart';

class _HistoryRepository extends FakeOrderRepository {
  @override
  Future<List<OrderRecord>> getOrderHistory() async => List.generate(
    51,
    (index) => OrderRecord(
      id: '#${index + 1}',
      createdAt: DateTime(2026, 10, 17).subtract(Duration(minutes: index)),
      employee: 'Cashier',
      type: 'Take Out',
      amount: 100,
      status: 'Completed',
    ),
  );
}

void main() {
  testWidgets('order history pages keep rows usable on a tablet', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(768, 1024);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: OrdersScreen(
            orderRepository: _HistoryRepository(),
            canManageOrders: false,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('#1'), findsOneWidget);
    expect(find.text('#26'), findsNothing);
    expect(find.text('Page 1'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Next'));
    await tester.pumpAndSettle();
    expect(find.text('#26'), findsOneWidget);
    expect(find.text('Page 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
