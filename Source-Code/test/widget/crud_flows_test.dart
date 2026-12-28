import 'package:cash_kit/app.dart';
import 'package:cash_kit/data/cash_kit_repository.dart';
import 'package:cash_kit/data/local_storage_service.dart';
import 'package:cash_kit/models/critical_payment.dart';
import 'package:cash_kit/state/cash_kit_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<CashKitController> _createLoadedController() async {
  final controller =
      CashKitController(CashKitRepository(InMemoryLocalStorage()));
  await controller.load();
  return controller;
}

void main() {
  testWidgets('adds a new cash reserve entry through CashEntrySheet',
      (tester) async {
    final controller = await _createLoadedController();
    final int initialCount = controller.reserveEntries.length;

    await tester.pumpWidget(CashKitApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cash'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Cash'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Reserve label'),
      'Desk Drawer Cash',
    );
    await tester.enterText(
      find.widgetWithText(
        TextFormField,
        'Amount (${controller.settings.currencySymbol})',
      ),
      '3500',
    );

    await tester.tap(find.text('Add Reserve'));
    await tester.pumpAndSettle();

    expect(controller.reserveEntries.length, initialCount + 1);
    expect(
      controller.reserveEntries.any((e) => e.title == 'Desk Drawer Cash'),
      isTrue,
    );
  });

  testWidgets('marks an upcoming payment paid with one-tap toggle',
      (tester) async {
    final controller = await _createLoadedController();
    final int beforePaid =
        controller.payments.where((p) => p.status == PaymentStatus.paid).length;

    await tester.pumpWidget(CashKitApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bills'));
    await tester.pumpAndSettle();

    final Finder markPaidBtn = find.byTooltip('Mark paid').first;
    await tester.ensureVisible(markPaidBtn);
    await tester.tap(markPaidBtn);
    await tester.pumpAndSettle();

    final int afterPaid =
        controller.payments.where((p) => p.status == PaymentStatus.paid).length;
    expect(afterPaid, beforePaid + 1);
  });

  testWidgets('toggles a disaster playbook checklist item', (tester) async {
    final controller = await _createLoadedController();
    final int beforeDone = controller.checklist.where((i) => i.isDone).length;

    await tester.pumpWidget(CashKitApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Playbook'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Checklist'));
    await tester.pumpAndSettle();

    final Finder firstCheckbox = find.byType(CheckboxListTile).first;
    await tester.tap(firstCheckbox);
    await tester.pumpAndSettle();

    final int afterDone = controller.checklist.where((i) => i.isDone).length;
    expect(afterDone, isNot(equals(beforeDone)));
  });

  testWidgets('handles zero monthly expense edge case without overflow',
      (tester) async {
    final controller = await _createLoadedController();
    await controller.updateSettings(
      controller.settings.copyWith(monthlyEssentialExpense: 0),
    );

    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(CashKitApp(controller: controller));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('0 days'), findsOneWidget);
  });
}
