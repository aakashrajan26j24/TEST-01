import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';

/// Circular readiness score ring (0–100) with semantic status label.
class ReadinessRing extends StatelessWidget {
  const ReadinessRing({
    super.key,
    required this.score,
    this.size = 136,
    this.strokeWidth = 12,
    this.label = 'Readiness',
    this.onDarkBackground = false,
  });

  final int score;
  final double size;
  final double strokeWidth;
  final String label;
  final bool onDarkBackground;

  /// Human-readable status matching the score band.
  static String statusLabel(int score) {
    if (score >= 75) return 'Ready';
    if (score >= 45) return 'Building';
    return 'At Risk';
  }

  @override
  Widget build(BuildContext context) {
    final int clamped = score.clamp(0, 100);
    final ThemeData theme = Theme.of(context);
    final bool isDark = onDarkBackground || theme.brightness == Brightness.dark;
    final Color accent = AppColors.readinessColor(clamped, dark: isDark);
    final Color track = onDarkBackground
        ? Colors.white.withValues(alpha: 0.16)
        : theme.colorScheme.outlineVariant.withValues(alpha: 0.65);
    final Color valueColor =
        onDarkBackground ? AppColors.disasterText : theme.colorScheme.onSurface;
    final Color mutedColor = onDarkBackground
        ? AppColors.disasterMuted
        : theme.colorScheme.onSurfaceVariant;
    final String status = statusLabel(clamped);

    return Semantics(
      label: '$label score $clamped out of 100, $status',
      readOnly: true,
      child: ExcludeSemantics(
        child: SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _ReadinessRingPainter(
              progress: clamped / 100.0,
              accentColor: accent,
              trackColor: track,
              strokeWidth: strokeWidth,
            ),
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(strokeWidth + 8),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$clamped',
                        style: AppTheme.tabular(
                          (theme.textTheme.displaySmall ??
                                  const TextStyle(fontSize: 32))
                              .copyWith(
                            color: valueColor,
                            fontWeight: FontWeight.w800,
                            height: 1.0,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        status.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                      if (label.isNotEmpty) ...[
                        const SizedBox(height: 1),
                        Text(
                          label,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: mutedColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReadinessRingPainter extends CustomPainter {
  const _ReadinessRingPainter({
    required this.progress,
    required this.accentColor,
    required this.trackColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color accentColor;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    if (radius <= 0) return;

    final Paint trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;

    final Paint progressPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    final Rect arcRect = Rect.fromCircle(center: center, radius: radius);
    final double sweep = 2 * math.pi * progress.clamp(0.0, 1.0);
    canvas.drawArc(arcRect, -math.pi / 2, sweep, false, progressPaint);
  }

  @override
  bool shouldRepaint(covariant _ReadinessRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
