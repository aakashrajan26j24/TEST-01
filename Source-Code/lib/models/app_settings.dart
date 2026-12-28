import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';

/// User-configurable settings for Cash Kit, persisted offline.
class AppSettings {
  const AppSettings({
    this.currencyCode = AppConstants.defaultCurrencyCode,
    this.currencySymbol = AppConstants.defaultCurrencySymbol,
    this.monthlyEssentialExpense = AppConstants.defaultMonthlyEssentialExpense,
    this.targetMonths = AppConstants.defaultTargetMonths,
    this.householdMembers = AppConstants.defaultHouseholdMembers,
    this.themeMode = ThemeMode.system,
  });

  final String currencyCode;
  final String currencySymbol;
  final double monthlyEssentialExpense;
  final int targetMonths;
  final int householdMembers;
  final ThemeMode themeMode;

  /// Total target emergency reserve based on monthly expenses and target months.
  double get targetReserveAmount =>
      monthlyEssentialExpense <= 0 || targetMonths <= 0
          ? 0.0
          : monthlyEssentialExpense * targetMonths;

  /// Estimated essential burn per day (using a standard 30-day month).
  double get dailyEssentialBurn =>
      monthlyEssentialExpense <= 0 ? 0.0 : monthlyEssentialExpense / 30.0;

  AppSettings copyWith({
    String? currencyCode,
    String? currencySymbol,
    double? monthlyEssentialExpense,
    int? targetMonths,
    int? householdMembers,
    ThemeMode? themeMode,
  }) {
    return AppSettings(
      currencyCode: currencyCode ?? this.currencyCode,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      monthlyEssentialExpense:
          monthlyEssentialExpense ?? this.monthlyEssentialExpense,
      targetMonths: targetMonths ?? this.targetMonths,
      householdMembers: householdMembers ?? this.householdMembers,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currencyCode': currencyCode,
      'currencySymbol': currencySymbol,
      'monthlyEssentialExpense': monthlyEssentialExpense,
      'targetMonths': targetMonths,
      'householdMembers': householdMembers,
      'themeMode': themeMode.name,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final String rawTheme =
        (json['themeMode'] as String?) ?? ThemeMode.system.name;
    final ThemeMode parsedTheme = ThemeMode.values.firstWhere(
      (mode) => mode.name == rawTheme,
      orElse: () => ThemeMode.system,
    );

    final num rawMonthly = (json['monthlyEssentialExpense'] as num?) ??
        AppConstants.defaultMonthlyEssentialExpense;
    final num rawMonths =
        (json['targetMonths'] as num?) ?? AppConstants.defaultTargetMonths;
    final num rawMembers = (json['householdMembers'] as num?) ??
        AppConstants.defaultHouseholdMembers;

    return AppSettings(
      currencyCode:
          (json['currencyCode'] as String?) ?? AppConstants.defaultCurrencyCode,
      currencySymbol: (json['currencySymbol'] as String?) ??
          AppConstants.defaultCurrencySymbol,
      monthlyEssentialExpense: rawMonthly.toDouble().clamp(0.0, 1e9),
      targetMonths: rawMonths.toInt().clamp(1, 24),
      householdMembers: rawMembers.toInt().clamp(1, 30),
      themeMode: parsedTheme,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppSettings &&
        other.currencyCode == currencyCode &&
        other.currencySymbol == currencySymbol &&
        other.monthlyEssentialExpense == monthlyEssentialExpense &&
        other.targetMonths == targetMonths &&
        other.householdMembers == householdMembers &&
        other.themeMode == themeMode;
  }

  @override
  int get hashCode => Object.hash(
        currencyCode,
        currencySymbol,
        monthlyEssentialExpense,
        targetMonths,
        householdMembers,
        themeMode,
      );
}
