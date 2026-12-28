import 'package:cash_kit/core/utils/readiness_calculator.dart';
import 'package:cash_kit/models/app_settings.dart';
import 'package:cash_kit/models/cash_reserve_entry.dart';
import 'package:cash_kit/models/checklist_item.dart';
import 'package:cash_kit/models/critical_payment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final DateTime ref = DateTime(2026, 12, 28);
  const AppSettings settings = AppSettings(
    monthlyEssentialExpense: 30000,
    targetMonths: 3, // target = 90,000, daily burn = 1,000
  );

  group('ReadinessCalculator reserves', () {
    final List<CashReserveEntry> entries = [
      CashReserveEntry(
        id: '1',
        title: 'Home Safe Envelope',
        location: ReserveLocation.homeSafe,
        amount: 30000,
        category: ReserveCategory.cash,
        updatedAt: ref,
      ),
      CashReserveEntry(
        id: '2',
        title: 'Go-Bag Prepaid',
        location: ReserveLocation.goBag,
        amount: 15000,
        category: ReserveCategory.prepaid,
        updatedAt: ref,
      ),
      CashReserveEntry(
        id: '3',
        title: 'Savings Buffer',
        location: ReserveLocation.bankLiquid,
        amount: 45000,
        category: ReserveCategory.bank,
        updatedAt: ref,
      ),
    ];

    test('calculates total, offline-ready, goal progress, and coverage days', () {
      expect(ReadinessCalculator.totalReserve(entries), 90000);
      expect(ReadinessCalculator.offlineReadyReserve(entries), 45000);
      expect(ReadinessCalculator.goalProgress(entries, settings), 1.0);
      expect(ReadinessCalculator.estimatedCoverageDays(entries, settings), 90);
    });

    test('groups reserve totals by category and location', () {
      final byCat = ReadinessCalculator.reserveByCategory(entries);
      expect(byCat[ReserveCategory.cash], 30000);
      expect(byCat[ReserveCategory.prepaid], 15000);
      expect(byCat[ReserveCategory.bank], 45000);
      expect(byCat[ReserveCategory.other], 0);

      final byLoc = ReadinessCalculator.reserveByLocation(entries);
      expect(byLoc[ReserveLocation.homeSafe], 30000);
      expect(byLoc[ReserveLocation.goBag], 15000);
      expect(byLoc[ReserveLocation.bankLiquid], 45000);
    });

    test('handles zero target and zero expense safely', () {
      const zeroSettings = AppSettings(monthlyEssentialExpense: 0, targetMonths: 3);
      expect(ReadinessCalculator.estimatedCoverageDays(entries, zeroSettings), 0);
      expect(ReadinessCalculator.goalProgress(entries, zeroSettings), 1.0);
      expect(ReadinessCalculator.goalProgress([], zeroSettings), 0.0);
    });

    test('sums bill denominations ignoring non-positive values', () {
      expect(
        ReadinessCalculator.denominationSum({500: 10, 200: 5, 100: 0, -50: 2}),
        6000,
      );
    });
  });

  group('ReadinessCalculator payments & score', () {
    final List<CriticalPayment> payments = [
      CriticalPayment(
        id: 'p1',
        title: 'Electricity',
        amount: 2500,
        dueDate: DateTime(2026, 12, 26),
        priority: PaymentPriority.essential,
      ),
      CriticalPayment(
        id: 'p2',
        title: 'Water',
        amount: 800,
        dueDate: DateTime(2027, 1, 2),
        priority: PaymentPriority.essential,
      ),
      CriticalPayment(
        id: 'p3',
        title: 'Streaming',
        amount: 500,
        dueDate: DateTime(2027, 1, 15),
        priority: PaymentPriority.deferrable,
      ),
      CriticalPayment(
        id: 'p4',
        title: 'Rent',
        amount: 12000,
        dueDate: DateTime(2026, 12, 20),
        priority: PaymentPriority.essential,
        status: PaymentStatus.paid,
      ),
    ];

    test('computes urgent and overdue totals correctly', () {
      expect(
        ReadinessCalculator.overduePaymentsTotal(payments, reference: ref),
        2500,
      );
      expect(
        ReadinessCalculator.urgentPaymentsTotal(payments, reference: ref, windowDays: 7),
        3300,
      );
      final top = ReadinessCalculator.topUrgentPayments(payments, limit: 2);
      expect(top.map((p) => p.id).toList(), ['p1', 'p2']);
    });

    test('computes composite readiness score accurately', () {
      final List<CashReserveEntry> cashOnlyFull = [
        CashReserveEntry(
          id: 'c1',
          title: 'Full Cash Reserve',
          location: ReserveLocation.homeSafe,
          amount: 90000,
          category: ReserveCategory.cash,
          updatedAt: ref,
        ),
      ];
      final List<ChecklistItem> allDone = [
        const ChecklistItem(
          id: 'k1',
          phase: DisasterPhase.before,
          title: 'Pack go-bag cash',
          isDone: true,
        ),
      ];

      expect(
        ReadinessCalculator.readinessScore(
          entries: cashOnlyFull,
          payments: [payments[1]], // no overdue bills
          checklist: allDone,
          settings: settings,
          reference: ref,
        ),
        100,
      );

      // 1 overdue essential bill deducts 5 points
      expect(
        ReadinessCalculator.readinessScore(
          entries: cashOnlyFull,
          payments: payments,
          checklist: allDone,
          settings: settings,
          reference: ref,
        ),
        95,
      );

      // Empty state scores only the 10 bill-readiness points
      expect(
        ReadinessCalculator.readinessScore(
          entries: const [],
          payments: const [],
          checklist: const [],
          settings: settings,
          reference: ref,
        ),
        10,
      );
    });
  });
}
