import 'package:cash_kit/app.dart';
import 'package:cash_kit/data/cash_kit_repository.dart';
import 'package:cash_kit/data/local_storage_service.dart';
import 'package:cash_kit/models/cash_reserve_entry.dart';
import 'package:cash_kit/models/critical_payment.dart';
import 'package:cash_kit/state/cash_kit_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('handles huge currency values on narrow phone without overflow',
      (tester) async {
    final controller =
        CashKitController(CashKitRepository(InMemoryLocalStorage()));
    await controller.load();
    await controller.updateSettings(
      controller.settings.copyWith(
        monthlyEssentialExpense: 98765432,
        themeMode: ThemeMode.dark,
      ),
    );
    await controller.addReserveEntry(
      CashReserveEntry(
        id: 'huge_res',
        title: 'Extremely Large Disaster Continuity Reserve',
        location: ReserveLocation.bankLiquid,
        amount: 999999999,
        category: ReserveCategory.bank,
        updatedAt: DateTime(2026, 12, 28),
      ),
    );
    await controller.addPayment(
      CriticalPayment(
        id: 'huge_pay',
        title: 'Major Hospital Emergency Deposit',
        amount: 123456789,
        dueDate: DateTime.now(),
        priority: PaymentPriority.essential,
      ),
    );

    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(CashKitApp(controller: controller));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Cash'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Bills'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Playbook'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Disaster Mode'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders cleanly on wide web viewport (1280x800)',
      (tester) async {
    final controller =
        CashKitController(CashKitRepository(InMemoryLocalStorage()));
    await controller.load();

    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(CashKitApp(controller: controller));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Cash'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Bills'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Playbook'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
