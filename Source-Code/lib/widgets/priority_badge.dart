import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../models/critical_payment.dart';

/// Semantic badge conveying payment priority with icon + text (never color alone).
class PriorityBadge extends StatelessWidget {
  const PriorityBadge({
    super.key,
    required this.priority,
    this.compact = false,
  });

  final PaymentPriority priority;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final _BadgeVisual visual = switch (priority) {
      PaymentPriority.essential => _BadgeVisual(
          label: priority.label,
          icon: Icons.priority_high_rounded,
          foreground: isDark ? const Color(0xFFFCA5A5) : AppColors.coralCritical,
          background:
              isDark ? AppColors.coralCriticalDarkBg : AppColors.coralCriticalSoft,
        ),
      PaymentPriority.important => _BadgeVisual(
          label: priority.label,
          icon: Icons.bolt_rounded,
          foreground: isDark ? const Color(0xFFFCD34D) : AppColors.amberWarning,
          background:
              isDark ? AppColors.amberWarningDarkBg : AppColors.amberWarningSoft,
        ),
      PaymentPriority.deferrable => _BadgeVisual(
          label: priority.label,
          icon: Icons.schedule_rounded,
          foreground: isDark ? const Color(0xFFCBD5E1) : AppColors.slateInfo,
          background:
              isDark ? AppColors.slateInfoDarkBg : AppColors.slateInfoSoft,
        ),
    };

    return _PillBadge(visual: visual, compact: compact, semanticsPrefix: 'Priority');
  }
}

/// Semantic badge conveying payment status with icon + text.
class PaymentStatusBadge extends StatelessWidget {
  const PaymentStatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  final PaymentStatus status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final _BadgeVisual visual = switch (status) {
      PaymentStatus.paid => _BadgeVisual(
          label: status.label,
          icon: Icons.check_circle_outline_rounded,
          foreground: isDark ? const Color(0xFF86EFAC) : AppColors.emeraldReady,
          background:
              isDark ? AppColors.emeraldReadyDarkBg : AppColors.emeraldReadySoft,
        ),
      PaymentStatus.deferred => _BadgeVisual(
          label: status.label,
          icon: Icons.pause_circle_outline_rounded,
          foreground: isDark ? const Color(0xFFFCD34D) : AppColors.amberWarning,
          background:
              isDark ? AppColors.amberWarningDarkBg : AppColors.amberWarningSoft,
        ),
      PaymentStatus.upcoming => _BadgeVisual(
          label: status.label,
          icon: Icons.hourglass_bottom_rounded,
          foreground: isDark ? AppColors.primaryTealDark : AppColors.primaryTeal,
          background: (isDark ? AppColors.primaryTealDark : AppColors.primaryTeal)
              .withValues(alpha: isDark ? 0.2 : 0.12),
        ),
    };

    return _PillBadge(visual: visual, compact: compact, semanticsPrefix: 'Status');
  }
}

class _BadgeVisual {
  const _BadgeVisual({
    required this.label,
    required this.icon,
    required this.foreground,
    required this.background,
  });

  final String label;
  final IconData icon;
  final Color foreground;
  final Color background;
}

class _PillBadge extends StatelessWidget {
  const _PillBadge({
    required this.visual,
    required this.compact,
    required this.semanticsPrefix,
  });

  final _BadgeVisual visual;
  final bool compact;
  final String semanticsPrefix;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$semanticsPrefix: ${visual.label}',
      child: ExcludeSemantics(
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 8 : 10,
            vertical: compact ? 3 : 5,
          ),
          decoration: BoxDecoration(
            color: visual.background,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                visual.icon,
                size: compact ? 13 : 14,
                color: visual.foreground,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  visual.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: visual.foreground,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
