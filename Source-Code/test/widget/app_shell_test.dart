import 'package:cash_kit/app.dart';
import 'package:cash_kit/data/cash_kit_repository.dart';
import 'package:cash_kit/data/local_storage_service.dart';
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
  testWidgets('navigates across all 4 tabs cleanly', (tester) async {
    final controller = await _createLoadedController();
    await tester.pumpWidget(CashKitApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Cash Kit'), findsOneWidget);
    expect(find.text('Disaster Mode Quick-Card'), findsOneWidget);

    await tester.tap(find.text('Cash'));
    await tester.pumpAndSettle();
    expect(find.text('Cash Reserve'), findsOneWidget);
    expect(find.text('Total Emergency Reserve'), findsOneWidget);

    await tester.tap(find.text('Bills'));
    await tester.pumpAndSettle();
    expect(find.text('Critical Bills'), findsOneWidget);
    expect(find.text('Upcoming Due'), findsOneWidget);

    await tester.tap(find.text('Playbook'));
    await tester.pumpAndSettle();
    expect(find.text('Disaster Playbook'), findsOneWidget);
    expect(find.text('Backup Channels'), findsOneWidget);
  });

  testWidgets('opens and exits high-contrast Disaster Mode card',
      (tester) async {
    final controller = await _createLoadedController();
    await tester.pumpWidget(CashKitApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Disaster Mode'));
    await tester.pumpAndSettle();

    expect(find.text('DISASTER MODE'), findsOneWidget);
    expect(find.text('CASH AVAILABLE OFFLINE'), findsOneWidget);
    expect(find.text('TOP 3 URGENT BILLS'), findsOneWidget);

    await tester.tap(find.text('Exit'));
    await tester.pumpAndSettle();
    expect(find.text('Cash Kit'), findsOneWidget);
  });

  testWidgets('opens Settings and toggles light/dark theme modes',
      (tester) async {
    final controller = await _createLoadedController();
    await tester.pumpWidget(CashKitApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Settings & Backup'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(controller.settings.themeMode, ThemeMode.dark);

    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expect(controller.settings.themeMode, ThemeMode.light);
  });
}
