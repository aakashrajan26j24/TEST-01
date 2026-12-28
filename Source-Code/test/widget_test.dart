import 'package:cash_kit/app.dart';
import 'package:cash_kit/data/cash_kit_repository.dart';
import 'package:cash_kit/data/local_storage_service.dart';
import 'package:cash_kit/state/cash_kit_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders Cash Kit shell and navigates across 4 tabs', (tester) async {
    final controller =
        CashKitController(CashKitRepository(InMemoryLocalStorage()));
    await controller.load();

    await tester.pumpWidget(CashKitApp(controller: controller));
    expect(find.text('Cash Kit'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Cash'), findsOneWidget);
    expect(find.text('Bills'), findsOneWidget);
    expect(find.text('Playbook'), findsOneWidget);

    await tester.tap(find.text('Cash'));
    await tester.pumpAndSettle();
    expect(find.text('Cash Reserve'), findsOneWidget);

    await tester.tap(find.text('Bills'));
    await tester.pumpAndSettle();
    expect(find.text('Critical Bills'), findsOneWidget);

    await tester.tap(find.text('Playbook'));
    await tester.pumpAndSettle();
    expect(find.text('Disaster Playbook'), findsOneWidget);
  });
}
