import '../../models/app_settings.dart';
import '../../models/cash_reserve_entry.dart';
import '../../models/checklist_item.dart';
import '../../models/critical_payment.dart';

/// Pure calculation helpers for Cash Kit emergency readiness metrics.
class ReadinessCalculator {
  ReadinessCalculator._();

  /// Total value across all emergency reserve entries.
  static double totalReserve(List<CashReserveEntry> entries) {
    return entries.fold<double>(0.0, (sum, entry) => sum + entry.amount);
  }

  /// Total value immediately spendable offline (physical cash + prepaid).
  static double offlineReadyReserve(List<CashReserveEntry> entries) {
    return entries
        .where((e) => e.isOfflineReady)
        .fold<double>(0.0, (sum, entry) => sum + entry.amount);
  }

  /// Sum grouped by [ReserveCategory].
  static Map<ReserveCategory, double> reserveByCategory(
    List<CashReserveEntry> entries,
  ) {
    final Map<ReserveCategory, double> totals = {
      for (final category in ReserveCategory.values) category: 0.0,
    };
    for (final entry in entries) {
      totals[entry.category] = (totals[entry.category] ?? 0.0) + entry.amount;
    }
    return totals;
  }

  /// Sum grouped by [ReserveLocation].
  static Map<ReserveLocation, double> reserveByLocation(
    List<CashReserveEntry> entries,
  ) {
    final Map<ReserveLocation, double> totals = {
      for (final location in ReserveLocation.values) location: 0.0,
    };
    for (final entry in entries) {
      totals[entry.location] = (totals[entry.location] ?? 0.0) + entry.amount;
    }
    return totals;
  }

  /// Progress toward target emergency reserve, clamped to `0.0..1.0`.
  static double goalProgress(
    List<CashReserveEntry> entries,
    AppSettings settings,
  ) {
    final double target = settings.targetReserveAmount;
    final double saved = totalReserve(entries);
    if (target <= 0) {
      return saved > 0 ? 1.0 : 0.0;
    }
    return (saved / target).clamp(0.0, 1.0);
  }

  /// Estimated days of essential living expenses covered by current reserves.
  static int estimatedCoverageDays(
    List<CashReserveEntry> entries,
    AppSettings settings,
  ) {
    final double burn = settings.dailyEssentialBurn;
    if (burn <= 0) return 0;
    return (totalReserve(entries) / burn).floor().clamp(0, 9999);
  }

  /// Total amount for a map of denomination -> note count.
  static double denominationSum(Map<int, int> denominations) {
    double sum = 0.0;
    denominations.forEach((value, count) {
      if (value > 0 && count > 0) {
        sum += value * count;
      }
    });
    return sum;
  }

  /// Total amount of upcoming payments due within [windowDays] or overdue.
  static double urgentPaymentsTotal(
    List<CriticalPayment> payments, {
    DateTime? reference,
    int windowDays = 7,
  }) {
    final DateTime now = reference ?? DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime cutoff = today.add(Duration(days: windowDays));

    return payments
        .where((p) {
          if (p.status != PaymentStatus.upcoming) return false;
          final DateTime due =
              DateTime(p.dueDate.year, p.dueDate.month, p.dueDate.day);
          return !due.isAfter(cutoff);
        })
        .fold<double>(0.0, (sum, p) => sum + p.amount);
  }

  /// Total amount of upcoming payments that are strictly past due.
  static double overduePaymentsTotal(
    List<CriticalPayment> payments, {
    DateTime? reference,
  }) {
    final DateTime now = reference ?? DateTime.now();
    return payments
        .where((p) => p.isOverdue(now))
        .fold<double>(0.0, (sum, p) => sum + p.amount);
  }

  /// Upcoming payments sorted with overdue/soonest essential bills first.
  static List<CriticalPayment> topUrgentPayments(
    List<CriticalPayment> payments, {
    int limit = 3,
  }) {
    final List<CriticalPayment> upcoming = payments
        .where((p) => p.status == PaymentStatus.upcoming)
        .toList();
    upcoming.sort((a, b) {
      final int dateCmp = a.dueDate.compareTo(b.dueDate);
      if (dateCmp != 0) return dateCmp;
      return a.priority.index.compareTo(b.priority.index);
    });
    return upcoming.take(limit).toList();
  }

  /// Checklist completion fraction (`0.0..1.0`), optionally filtered by phase.
  static double checklistCompletion(
    List<ChecklistItem> items, {
    DisasterPhase? phase,
  }) {
    final Iterable<ChecklistItem> scoped =
        phase == null ? items : items.where((item) => item.phase == phase);
    final List<ChecklistItem> list = scoped.toList();
    if (list.isEmpty) return 0.0;
    final int done = list.where((item) => item.isDone).length;
    return (done / list.length).clamp(0.0, 1.0);
  }

  /// Composite readiness score from 0 to 100.
  ///
  /// Breakdown:
  /// - Reserve goal progress: up to 50 points
  /// - Offline-ready cash ratio: up to 20 points
  /// - Disaster checklist progress: up to 20 points
  /// - No overdue essential/important bills: up to 10 points (-5 each)
  static int readinessScore({
    required List<CashReserveEntry> entries,
    required List<CriticalPayment> payments,
    required List<ChecklistItem> checklist,
    required AppSettings settings,
    DateTime? reference,
  }) {
    final DateTime now = reference ?? DateTime.now();
    final double saved = totalReserve(entries);
    final double offline = offlineReadyReserve(entries);

    final double goalPoints = goalProgress(entries, settings) * 50.0;
    final double offlinePoints =
        saved <= 0 ? 0.0 : (offline / saved).clamp(0.0, 1.0) * 20.0;
    final double checklistPoints = checklistCompletion(checklist) * 20.0;

    final int overdueCriticalCount = payments
        .where(
          (p) =>
              p.isOverdue(now) &&
              (p.priority == PaymentPriority.essential ||
                  p.priority == PaymentPriority.important),
        )
        .length;
    final double billsPoints = (10.0 - overdueCriticalCount * 5.0).clamp(0.0, 10.0);

    return (goalPoints + offlinePoints + checklistPoints + billsPoints)
        .round()
        .clamp(0, 100);
  }
}
