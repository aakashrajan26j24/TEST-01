import 'package:cash_kit/core/utils/currency_formatter.dart';
import 'package:cash_kit/core/utils/date_helpers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CurrencyFormatter', () {
    test('formats INR with Indian grouping', () {
      expect(
        CurrencyFormatter.format(125000, symbol: '₹', currencyCode: 'INR'),
        '₹1,25,000',
      );
      expect(
        CurrencyFormatter.format(750, symbol: '₹', currencyCode: 'INR'),
        '₹750',
      );
      expect(
        CurrencyFormatter.format(12345678, symbol: '₹', currencyCode: 'INR'),
        '₹1,23,45,678',
      );
    });

    test('formats Western currencies with 3-digit grouping', () {
      expect(
        CurrencyFormatter.format(125000, symbol: r'$', currencyCode: 'USD'),
        r'$125,000',
      );
      expect(
        CurrencyFormatter.format(1250.5, symbol: '€', currencyCode: 'EUR', decimals: 2),
        '€1,250.50',
      );
      expect(
        CurrencyFormatter.format(-4500, symbol: '£', currencyCode: 'GBP'),
        '-£4,500',
      );
    });

    test('formats compact labels for INR and USD', () {
      expect(
        CurrencyFormatter.formatCompact(150000, symbol: '₹', currencyCode: 'INR'),
        '₹1.5L',
      );
      expect(
        CurrencyFormatter.formatCompact(25000, symbol: '₹', currencyCode: 'INR'),
        '₹25k',
      );
      expect(
        CurrencyFormatter.formatCompact(1200000, symbol: r'$', currencyCode: 'USD'),
        r'$1.2M',
      );
      expect(
        CurrencyFormatter.formatCompact(500, symbol: r'$', currencyCode: 'USD'),
        r'$500',
      );
    });
  });

  group('DateHelpers', () {
    final DateTime ref = DateTime(2026, 12, 28, 18, 0);

    test('computes daysUntil ignoring time of day', () {
      expect(DateHelpers.daysUntil(DateTime(2026, 12, 28, 1, 0), reference: ref), 0);
      expect(DateHelpers.daysUntil(DateTime(2026, 12, 31, 9, 0), reference: ref), 3);
      expect(DateHelpers.daysUntil(DateTime(2026, 12, 26, 23, 59), reference: ref), -2);
    });

    test('detects overdue and due soon correctly', () {
      expect(DateHelpers.isOverdue(DateTime(2026, 12, 27), reference: ref), isTrue);
      expect(DateHelpers.isOverdue(DateTime(2026, 12, 28), reference: ref), isFalse);
      expect(DateHelpers.isDueSoon(DateTime(2027, 1, 4), reference: ref), isTrue);
      expect(DateHelpers.isDueSoon(DateTime(2027, 1, 5), reference: ref), isFalse);
      expect(DateHelpers.isDueSoon(DateTime(2026, 12, 27), reference: ref), isFalse);
    });

    test('formats relative and short date labels', () {
      expect(DateHelpers.relativeDueLabel(DateTime(2026, 12, 28), reference: ref), 'Due today');
      expect(DateHelpers.relativeDueLabel(DateTime(2026, 12, 29), reference: ref), 'Due tomorrow');
      expect(DateHelpers.relativeDueLabel(DateTime(2027, 1, 2), reference: ref), 'In 5 days');
      expect(DateHelpers.relativeDueLabel(DateTime(2026, 12, 27), reference: ref), '1d overdue');
      expect(DateHelpers.relativeDueLabel(DateTime(2026, 12, 25), reference: ref), '3d overdue');
      expect(DateHelpers.shortDate(ref), '28 Dec 2026');
      expect(DateHelpers.dayMonth(ref), '28 Dec');
    });
  });
}
