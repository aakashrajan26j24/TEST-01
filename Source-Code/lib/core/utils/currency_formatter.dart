/// Offline currency formatting utilities supporting Indian & Western grouping.
class CurrencyFormatter {
  CurrencyFormatter._();

  /// Formats [amount] with [symbol] and thousands grouping.
  ///
  /// Uses Indian grouping (`1,25,000`) when [currencyCode] is `INR`, and
  /// standard 3-digit grouping (`125,000`) for other currencies.
  static String format(
    double amount, {
    required String symbol,
    String currencyCode = 'INR',
    int decimals = 0,
  }) {
    final bool isNegative = amount < 0;
    final double absAmount = amount.abs();
    final String fixed = absAmount.toStringAsFixed(decimals);
    final List<String> parts = fixed.split('.');
    final String intPart = parts[0];
    final String decPart = parts.length > 1 ? '.${parts[1]}' : '';

    final String grouped = currencyCode.toUpperCase() == 'INR'
        ? _groupIndian(intPart)
        : _groupWestern(intPart);

    final String sign = isNegative ? '-' : '';
    return '$sign$symbol$grouped$decPart';
  }

  /// Compact currency label for tight dashboard cards (e.g., `₹75k`, `₹1.5L`).
  static String formatCompact(
    double amount, {
    required String symbol,
    String currencyCode = 'INR',
  }) {
    final bool isNegative = amount < 0;
    final double abs = amount.abs();
    final String sign = isNegative ? '-' : '';

    if (currencyCode.toUpperCase() == 'INR') {
      if (abs >= 10000000) {
        return '$sign$symbol${_trimZero(abs / 10000000)}Cr';
      }
      if (abs >= 100000) {
        return '$sign$symbol${_trimZero(abs / 100000)}L';
      }
      if (abs >= 1000) {
        return '$sign$symbol${_trimZero(abs / 1000)}k';
      }
    } else {
      if (abs >= 1000000) {
        return '$sign$symbol${_trimZero(abs / 1000000)}M';
      }
      if (abs >= 1000) {
        return '$sign$symbol${_trimZero(abs / 1000)}k';
      }
    }
    return format(amount, symbol: symbol, currencyCode: currencyCode);
  }

  static String _trimZero(double value) {
    final String one = value.toStringAsFixed(1);
    return one.endsWith('.0') ? one.substring(0, one.length - 2) : one;
  }

  static String _groupWestern(String digits) {
    if (digits.length <= 3) return digits;
    final StringBuffer out = StringBuffer();
    final int first = digits.length % 3;
    if (first > 0) {
      out.write(digits.substring(0, first));
      if (digits.length > first) out.write(',');
    }
    for (int i = first; i < digits.length; i += 3) {
      out.write(digits.substring(i, i + 3));
      if (i + 3 < digits.length) out.write(',');
    }
    return out.toString();
  }

  static String _groupIndian(String digits) {
    if (digits.length <= 3) return digits;
    final String lastThree = digits.substring(digits.length - 3);
    String rest = digits.substring(0, digits.length - 3);
    final List<String> groups = [];
    while (rest.length > 2) {
      groups.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) {
      groups.insert(0, rest);
    }
    return '${groups.join(',')},$lastThree';
  }
}
