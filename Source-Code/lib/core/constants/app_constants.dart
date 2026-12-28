/// Application-wide constants for Cash Kit.
class AppConstants {
  AppConstants._();

  static const String appName = 'Cash Kit';
  static const String appTagline = 'Emergency Cash & Payment Plan';
  static const String appVersion = '1.0.0';

  /// Default financial readiness parameters.
  static const String defaultCurrencyCode = 'INR';
  static const String defaultCurrencySymbol = '₹';
  static const double defaultMonthlyEssentialExpense = 25000.0;
  static const int defaultTargetMonths = 3;
  static const int defaultHouseholdMembers = 3;

  /// Supported currency options for offline switching in Settings.
  static const List<CurrencyOption> supportedCurrencies = [
    CurrencyOption(code: 'INR', symbol: '₹', name: 'Indian Rupee'),
    CurrencyOption(code: 'USD', symbol: r'$', name: 'US Dollar'),
    CurrencyOption(code: 'EUR', symbol: '€', name: 'Euro'),
    CurrencyOption(code: 'GBP', symbol: '£', name: 'British Pound'),
    CurrencyOption(code: 'AUD', symbol: r'A$', name: 'Australian Dollar'),
    CurrencyOption(code: 'CAD', symbol: r'C$', name: 'Canadian Dollar'),
  ];

  /// Default small-bill denominations for offline cash readiness planning.
  static const Map<String, List<int>> denominationsByCurrency = {
    'INR': [500, 200, 100, 50, 20, 10],
    'USD': [100, 50, 20, 10, 5, 1],
    'EUR': [100, 50, 20, 10, 5],
    'GBP': [50, 20, 10, 5],
    'AUD': [100, 50, 20, 10, 5],
    'CAD': [100, 50, 20, 10, 5],
  };

  /// Local persistence keys for SharedPreferences.
  static const String storageKeySettings = 'cash_kit_settings_v1';
  static const String storageKeyReserve = 'cash_kit_reserve_v1';
  static const String storageKeyPayments = 'cash_kit_payments_v1';
  static const String storageKeyChannels = 'cash_kit_channels_v1';
  static const String storageKeyChecklist = 'cash_kit_checklist_v1';
  static const String storageKeySeeded = 'cash_kit_seeded_v1';

  /// Minimum interactive touch target size (dp) for emergency accessibility.
  static const double minTouchTarget = 48.0;

  /// Standard layout spacing tokens.
  static const double spaceXs = 4.0;
  static const double spaceSm = 8.0;
  static const double spaceMd = 16.0;
  static const double spaceLg = 24.0;
  static const double spaceXl = 32.0;

  /// Breakpoint for switching to wider web/tablet layouts.
  static const double wideBreakpoint = 720.0;
}

/// Immutable currency descriptor.
class CurrencyOption {
  const CurrencyOption({
    required this.code,
    required this.symbol,
    required this.name,
  });

  final String code;
  final String symbol;
  final String name;
}
