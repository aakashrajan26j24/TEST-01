import 'package:material_ui/material_ui.dart';

/// Semantic color palette for Cash Kit (Disaster Management).
class AppColors {
  AppColors._();

  // Brand & Emergency Readiness Core
  static const Color primaryTeal = Color(0xFF0F5C5C);
  static const Color primaryTealLight = Color(0xFF1E7E7E);
  static const Color primaryTealDark = Color(0xFF4FB3B3);

  // Semantic Accents
  static const Color amberWarning = Color(0xFFD97706);
  static const Color amberWarningSoft = Color(0xFFFEF3C7);
  static const Color amberWarningDarkBg = Color(0xFF3B2A0C);

  static const Color coralCritical = Color(0xFFDC2626);
  static const Color coralCriticalSoft = Color(0xFFFEE2E2);
  static const Color coralCriticalDarkBg = Color(0xFF3E1515);

  static const Color emeraldReady = Color(0xFF15803D);
  static const Color emeraldReadySoft = Color(0xFFDCFCE7);
  static const Color emeraldReadyDarkBg = Color(0xFF113521);

  static const Color slateInfo = Color(0xFF334155);
  static const Color slateInfoSoft = Color(0xFFE2E8F0);
  static const Color slateInfoDarkBg = Color(0xFF1E293B);

  // Light Surfaces
  static const Color lightBackground = Color(0xFFF4F7F7);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFE7EFEF);
  static const Color lightBorder = Color(0xFFD0DDDD);
  static const Color lightTextPrimary = Color(0xFF0F1E1E);
  static const Color lightTextSecondary = Color(0xFF496060);

  // Dark Surfaces
  static const Color darkBackground = Color(0xFF0B1414);
  static const Color darkSurface = Color(0xFF132020);
  static const Color darkSurfaceVariant = Color(0xFF1C2E2E);
  static const Color darkBorder = Color(0xFF284040);
  static const Color darkTextPrimary = Color(0xFFEAF3F3);
  static const Color darkTextSecondary = Color(0xFF9EB5B5);

  // High-Contrast Disaster Mode Card
  static const Color disasterBackground = Color(0xFF0A0A0A);
  static const Color disasterSurface = Color(0xFF161616);
  static const Color disasterAccent = Color(0xFFFBBF24);
  static const Color disasterText = Color(0xFFFFFFFF);
  static const Color disasterMuted = Color(0xFFD4D4D4);

  /// Returns an accessible ready/warning/critical accent for a 0..100 score.
  static Color readinessColor(int score, {bool dark = false}) {
    if (score >= 75) {
      return dark ? const Color(0xFF4ADE80) : emeraldReady;
    }
    if (score >= 45) {
      return dark ? const Color(0xFFFBBF24) : amberWarning;
    }
    return dark ? const Color(0xFFF87171) : coralCritical;
  }
}
