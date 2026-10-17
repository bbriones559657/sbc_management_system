import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sbc_management_system/models/app_navigation_item.dart';
import 'package:sbc_management_system/models/app_user_profile.dart';
import 'package:sbc_management_system/widgets/common/data_table_card.dart';
import 'package:sbc_management_system/widgets/layout/app_sidebar.dart';
import 'package:sbc_management_system/widgets/layout/app_shell.dart';

void main() {
  final sidebarOrders = find.descendant(
    of: find.byType(AppSidebar),
    matching: find.text('Orders'),
  );

  testWidgets('tablet can expand, dismiss, and still navigate from icon rail', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: AppShell(
          profile: const AppUserProfile(
            id: 'manager',
            email: 'manager@example.com',
            displayName: 'Manager',
            status: 'ACTIVE',
            roleCode: 'MANAGER',
            roleName: 'Manager',
          ),
          groups: const [
            AppNavigationGroup(
              label: 'Main',
              icon: Icons.home_outlined,
              collapsible: false,
              items: [
                AppNavigationItem(
                  label: 'Dashboard',
                  icon: Icons.dashboard_outlined,
                  destinationIndex: 0,
                ),
              ],
            ),
            AppNavigationGroup(
              label: 'Orders',
              icon: Icons.receipt_long_outlined,
              collapsible: false,
              items: [
                AppNavigationItem(
                  label: 'Orders',
                  icon: Icons.receipt_long_outlined,
                  destinationIndex: 1,
                ),
              ],
            ),
          ],
          pages: const [
            Center(child: Text('Dashboard page')),
            Center(child: Text('Orders page')),
          ],
          onSignOut: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(sidebarOrders, findsNothing);
    await tester.tap(find.byTooltip('Show navigation names'));
    await tester.pumpAndSettle();
    expect(sidebarOrders, findsOneWidget);
    await tester.tapAt(const Offset(700, 300));
    await tester.pumpAndSettle();
    expect(sidebarOrders, findsNothing);
    expect(find.text('Dashboard page'), findsOneWidget);

    await tester.tap(find.byTooltip('Show navigation names'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Orders'));
    await tester.pumpAndSettle();
    expect(find.text('Orders page'), findsOneWidget);
    expect(sidebarOrders, findsNothing);

    await tester.tap(find.byIcon(Icons.dashboard_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Dashboard page'), findsOneWidget);
    await tester.tap(find.byTooltip('Show navigation names'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close navigation'));
    await tester.pumpAndSettle();
    expect(sidebarOrders, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('wide table header stays visible while rows scroll', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1024, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: DataTableCard(
              headers: const ['Document', 'Date'],
              rows: [
                for (var i = 0; i < 25; i++)
                  [Text('Document $i'), Text('Date $i')],
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final header = find.text('Document', skipOffstage: false);
    final initialHeaderTop = tester.getTopLeft(header).dy;
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(header).dy, initialHeaderTop);
    expect(find.text('Document 10'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
