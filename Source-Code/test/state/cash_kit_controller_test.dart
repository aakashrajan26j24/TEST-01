import 'package:cash_kit/data/cash_kit_repository.dart';
import 'package:cash_kit/data/local_storage_service.dart';
import 'package:cash_kit/models/cash_reserve_entry.dart';
import 'package:cash_kit/models/checklist_item.dart';
import 'package:cash_kit/models/critical_payment.dart';
import 'package:cash_kit/models/payment_channel.dart';
import 'package:cash_kit/state/cash_kit_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final DateTime ref = DateTime(2026, 12, 28);

  group('CashKitController', () {
    late CashKitController controller;
    late int notifyCount;

    setUp(() async {
      final repo = CashKitRepository(InMemoryLocalStorage());
      controller = CashKitController(repo);
      notifyCount = 0;
      controller.addListener(() => notifyCount++);
      await controller.load(reference: ref);
    });

    test('loads starter snapshot and computes metrics', () {
      expect(controller.isLoaded, isTrue);
      expect(controller.totalReserve, 50000);
      expect(controller.offlineReadyReserve, 28000);
      expect(controller.estimatedCoverageDays, 60);
      expect(controller.readinessScore, greaterThan(0));
      expect(notifyCount, 1);
    });

    test('supports full cash reserve CRUD and denomination sync', () async {
      final entry = CashReserveEntry(
        id: 'new_cash',
        title: 'Kitchen Tin',
        location: ReserveLocation.homeSafe,
        amount: 1000,
        category: ReserveCategory.cash,
        updatedAt: ref,
      );
      await controller.addReserveEntry(entry);
      expect(controller.totalReserve, 51000);

      await controller.updateReserveDenominations('new_cash', {500: 4, 100: 5});
      final updated =
          controller.reserveEntries.firstWhere((e) => e.id == 'new_cash');
      expect(updated.amount, 2500);
      expect(controller.totalReserve, 52500);

      await controller.deleteReserveEntry('new_cash');
      expect(controller.totalReserve, 50000);
    });

    test('cycles payment status and manages CRUD', () async {
      final payment = CriticalPayment(
        id: 'pay_test',
        title: 'Clinic Visit',
        amount: 600,
        dueDate: ref.add(const Duration(days: 1)),
        priority: PaymentPriority.essential,
      );
      await controller.addPayment(payment);
      expect(controller.payments.any((p) => p.id == 'pay_test'), isTrue);

      await controller.cyclePaymentStatus('pay_test');
      expect(
        controller.payments.firstWhere((p) => p.id == 'pay_test').status,
        PaymentStatus.paid,
      );

      await controller.cyclePaymentStatus('pay_test');
      expect(
        controller.payments.firstWhere((p) => p.id == 'pay_test').status,
        PaymentStatus.deferred,
      );

      await controller.deletePayment('pay_test');
      expect(controller.payments.any((p) => p.id == 'pay_test'), isFalse);
    });

    test('keeps a single primary payment channel when adding primary', () async {
      await controller.addChannel(
        const PaymentChannel(
          id: 'ch_new_primary',
          name: 'Backup Satellite Pay',
          type: ChannelType.card,
          providerOrPhone: '9999',
          worksOffline: true,
          isPrimary: true,
        ),
      );
      final primaries = controller.channels.where((c) => c.isPrimary).toList();
      expect(primaries.length, 1);
      expect(primaries.first.id, 'ch_new_primary');
    });

    test('toggles and resets checklist phase and updates theme', () async {
      final beforeItem = controller.checklist
          .firstWhere((item) => item.phase == DisasterPhase.before && item.isDone);
      await controller.toggleChecklistItem(beforeItem.id);
      expect(
        controller.checklist.firstWhere((i) => i.id == beforeItem.id).isDone,
        isFalse,
      );

      await controller.resetChecklistPhase(DisasterPhase.before);
      expect(
        controller.checklistCompletion(phase: DisasterPhase.before),
        0.0,
      );

      await controller.setThemeMode(ThemeMode.dark);
      expect(controller.settings.themeMode, ThemeMode.dark);
    });

    test('exports, imports, and resets snapshots cleanly', () async {
      final exported = controller.exportSnapshotJson();
      await controller.deleteReserveEntry(controller.reserveEntries.first.id);
      expect(controller.reserveEntries.length, 4);

      await controller.importSnapshotJson(exported);
      expect(controller.reserveEntries.length, 5);

      await controller.updateSettings(
        controller.settings.copyWith(currencyCode: 'GBP', currencySymbol: '£'),
      );
      await controller.resetToDefaults(reference: ref);
      expect(controller.settings.currencyCode, 'INR');
    });
  });
}
