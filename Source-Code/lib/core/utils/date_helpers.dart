/// Calendar and due-date helpers for Cash Kit payment schedules.
class DateHelpers {
  DateHelpers._();

  static const List<String> _monthShort = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// Strips the time component, returning midnight in local time.
  static DateTime dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  /// Signed calendar days from [reference] to [target].
  ///
  /// Negative values indicate [target] is in the past (overdue).
  static int daysUntil(DateTime target, {DateTime? reference}) {
    final DateTime from = dateOnly(reference ?? DateTime.now());
    final DateTime to = dateOnly(target);
    return to.difference(from).inDays;
  }

  /// True if [dueDate] is strictly before [reference]'s calendar day.
  static bool isOverdue(DateTime dueDate, {DateTime? reference}) {
    return daysUntil(dueDate, reference: reference) < 0;
  }

  /// True if [dueDate] is due today or within the next [windowDays] days.
  static bool isDueSoon(
    DateTime dueDate, {
    int windowDays = 7,
    DateTime? reference,
  }) {
    final int days = daysUntil(dueDate, reference: reference);
    return days >= 0 && days <= windowDays;
  }

  /// Human-readable relative due label (`Due today`, `In 3 days`, `2d overdue`).
  static String relativeDueLabel(DateTime dueDate, {DateTime? reference}) {
    final int days = daysUntil(dueDate, reference: reference);
    if (days == 0) return 'Due today';
    if (days == 1) return 'Due tomorrow';
    if (days == -1) return '1d overdue';
    if (days < -1) return '${days.abs()}d overdue';
    return 'In $days days';
  }

  /// Compact date string such as `28 Dec 2026`.
  static String shortDate(DateTime dt) {
    final String month = _monthShort[dt.month - 1];
    return '${dt.day} $month ${dt.year}';
  }

  /// Short day + month label such as `28 Dec`.
  static String dayMonth(DateTime dt) {
    final String month = _monthShort[dt.month - 1];
    return '${dt.day} $month';
  }
}
