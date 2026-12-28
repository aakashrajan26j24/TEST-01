import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_helpers.dart';
import '../../models/checklist_item.dart';
import '../../models/critical_payment.dart';
import '../../state/cash_kit_controller.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/metric_card.dart';
import '../../widgets/priority_badge.dart';
import '../../widgets/readiness_ring.dart';

/// Home readiness dashboard showing score, cash coverage, urgent bills, and
/// quick access to the high-contrast Disaster Mode card.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    required this.onOpenDisasterMode,
    required this.onNavigateTab,
  });

  final CashKitController controller;
  final VoidCallback onOpenDisasterMode;
  final ValueChanged<int> onNavigateTab;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final double total = controller.totalReserve;
        final double target = controller.settings.targetReserveAmount;
        final double offline = controller.offlineReadyReserve;
        final double progress = controller.goalProgress;
        final int score = controller.readinessScore;
        final int coverageDays = controller.estimatedCoverageDays;
        final double urgentTotal = controller.urgentPaymentsTotal;
        final double overdueTotal = controller.overduePaymentsTotal;
        final List<CriticalPayment> urgentBills =
            controller.topUrgentPayments(limit: 3);
        final double checklistPct = controller.checklistCompletion();

        return LayoutBuilder(
          builder: (context, constraints) {
            final bool isWide =
                constraints.maxWidth >= AppConstants.wideBreakpoint;
            final double maxContentWidth = isWide ? 1040 : double.infinity;

            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxContentWidth),
                child: ListView(
                  padding: const EdgeInsets.all(AppConstants.spaceMd),
                  children: [
                    _HeroReadinessCard(
                      score: score,
                      total: total,
                      target: target,
                      progress: progress,
                      checklistPct: checklistPct,
                      controller: controller,
                      onOpenReserve: () => onNavigateTab(1),
                    ),
                    const SizedBox(height: AppConstants.spaceMd),
                    _DisasterModeBanner(onTap: onOpenDisasterMode),
                    const SizedBox(height: AppConstants.spaceMd),
                    _MetricsGrid(
                      isWide: isWide,
                      controller: controller,
                      total: total,
                      target: target,
                      offline: offline,
                      coverageDays: coverageDays,
                      urgentTotal: urgentTotal,
                      overdueTotal: overdueTotal,
                      onNavigateTab: onNavigateTab,
                    ),
                    const SizedBox(height: AppConstants.spaceLg),
                    _UrgentBillsSection(
                      bills: urgentBills,
                      controller: controller,
                      onViewAll: () => onNavigateTab(2),
                    ),
                    const SizedBox(height: AppConstants.spaceLg),
                    _PlaybookSnapshotCard(
                      controller: controller,
                      onOpenPlaybook: () => onNavigateTab(3),
                    ),
                    const SizedBox(height: AppConstants.spaceLg),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _HeroReadinessCard extends StatelessWidget {
  const _HeroReadinessCard({
    required this.score,
    required this.total,
    required this.target,
    required this.progress,
    required this.checklistPct,
    required this.controller,
    required this.onOpenReserve,
  });

  final int score;
  final double total;
  final double target;
  final double progress;
  final double checklistPct;
  final CashKitController controller;
  final VoidCallback onOpenReserve;

  String _headline(int score) {
    if (score >= 75) return 'Household ready for short outages';
    if (score >= 45) return 'Building emergency cash buffer';
    return 'Critical readiness gap detected';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    final Color barColor = AppColors.readinessColor(score, dark: isDark);
    final int pctInt = (progress * 100).round();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpenReserve,
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spaceMd),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final bool stack = constraints.maxWidth < 340;
              final Widget ring = ReadinessRing(
                score: score,
                size: stack ? 116 : 124,
                strokeWidth: 11,
              );
              final Widget details = Column(
                crossAxisAlignment: stack
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                children: [
                  Text(
                    _headline(score),
                    textAlign: stack ? TextAlign.center : TextAlign.start,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    target > 0
                        ? '${controller.formatMoney(total)} of ${controller.formatMoney(target)} goal ($pctInt%)'
                        : '${controller.formatMoney(total)} saved • Set a monthly goal in Settings',
                    textAlign: stack ? TextAlign.center : TextAlign.start,
                    style: AppTheme.tabular(
                      (theme.textTheme.bodyMedium ?? const TextStyle())
                          .copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: progress.clamp(0.0, 1.0),
                      minHeight: 8,
                      color: barColor,
                      backgroundColor:
                          scheme.outlineVariant.withValues(alpha: 0.45),
                      semanticsLabel: 'Cash reserve goal progress',
                      semanticsValue: '$pctInt',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    alignment:
                        stack ? WrapAlignment.center : WrapAlignment.start,
                    children: [
                      _InlinePill(
                        icon: Icons.wifi_off_rounded,
                        text:
                            '${controller.formatCompactMoney(controller.offlineReadyReserve)} offline',
                      ),
                      _InlinePill(
                        icon: Icons.checklist_rounded,
                        text: '${(checklistPct * 100).round()}% playbook',
                      ),
                    ],
                  ),
                ],
              );

              if (stack) {
                return Column(
                  children: [
                    ring,
                    const SizedBox(height: AppConstants.spaceMd),
                    details,
                  ],
                );
              }
              return Row(
                children: [
                  ring,
                  const SizedBox(width: AppConstants.spaceMd),
                  Expanded(child: details),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _InlinePill extends StatelessWidget {
  const _InlinePill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: scheme.primary),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DisasterModeBanner extends StatelessWidget {
  const _DisasterModeBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Open high-contrast Disaster Mode quick card',
      child: Material(
        color: AppColors.disasterSurface,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppConstants.minTouchTarget + 16,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.spaceMd,
                vertical: 14,
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.disasterAccent.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.disasterAccent.withValues(alpha: 0.55),
                      ),
                    ),
                    child: const Icon(
                      Icons.emergency_rounded,
                      color: AppColors.disasterAccent,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: AppConstants.spaceMd),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Disaster Mode Quick-Card',
                          style: TextStyle(
                            color: AppColors.disasterText,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'High-contrast offline card for outages & low battery',
                          style: TextStyle(
                            color: AppColors.disasterMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: AppColors.disasterAccent,
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricsGrid extends StatelessWidget {
  const _MetricsGrid({
    required this.isWide,
    required this.controller,
    required this.total,
    required this.target,
    required this.offline,
    required this.coverageDays,
    required this.urgentTotal,
    required this.overdueTotal,
    required this.onNavigateTab,
  });

  final bool isWide;
  final CashKitController controller;
  final double total;
  final double target;
  final double offline;
  final int coverageDays;
  final double urgentTotal;
  final double overdueTotal;
  final ValueChanged<int> onNavigateTab;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color primary = Theme.of(context).colorScheme.primary;
    final Color warning =
        isDark ? const Color(0xFFFBBF24) : AppColors.amberWarning;
    final Color critical =
        isDark ? const Color(0xFFF87171) : AppColors.coralCritical;
    final Color ready =
        isDark ? const Color(0xFF4ADE80) : AppColors.emeraldReady;

    final double dailyBurn = controller.settings.dailyEssentialBurn;
    final String coverageSub = dailyBurn > 0
        ? 'At ${controller.formatCompactMoney(dailyBurn)}/day'
        : 'Set expense in Settings';
    final String billsSub = overdueTotal > 0
        ? '${controller.formatMoney(overdueTotal)} overdue'
        : 'Due within 7 days';

    final List<Widget> cards = [
      MetricCard(
        title: 'Cash Reserve',
        value: controller.formatMoney(total),
        subtitle: target > 0
            ? 'Goal: ${controller.formatMoney(target)}'
            : '${controller.reserveEntries.length} locations',
        icon: Icons.account_balance_wallet_outlined,
        accentColor: primary,
        onTap: () => onNavigateTab(1),
      ),
      MetricCard(
        title: 'Offline Ready',
        value: controller.formatMoney(offline),
        subtitle: total > 0
            ? '${((offline / total) * 100).round()}% spendable now'
            : 'Add cash or prepaid',
        icon: Icons.payments_outlined,
        accentColor: ready,
        onTap: () => onNavigateTab(1),
      ),
      MetricCard(
        title: 'Coverage',
        value: '$coverageDays days',
        subtitle: coverageSub,
        icon: Icons.calendar_today_outlined,
        accentColor: coverageDays >= 60 ? ready : warning,
        onTap: () => onNavigateTab(1),
      ),
      MetricCard(
        title: 'Urgent Bills',
        value: controller.formatMoney(urgentTotal),
        subtitle: billsSub,
        icon: Icons.receipt_long_outlined,
        accentColor: overdueTotal > 0 ? critical : warning,
        onTap: () => onNavigateTab(2),
      ),
    ];

    final int columns = isWide ? 4 : 2;
    return LayoutBuilder(
      builder: (context, constraints) {
        const double gap = 12;
        final double itemWidth =
            (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: cards
              .map((card) => SizedBox(width: itemWidth, child: card))
              .toList(),
        );
      },
    );
  }
}

class _UrgentBillsSection extends StatelessWidget {
  const _UrgentBillsSection({
    required this.bills,
    required this.controller,
    required this.onViewAll,
  });

  final List<CriticalPayment> bills;
  final CashKitController controller;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    final DateTime now = DateTime.now();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Urgent Bills Preview',
                style: theme.textTheme.titleLarge,
              ),
            ),
            TextButton(
              onPressed: onViewAll,
              child: const Text('View all'),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.spaceSm),
        if (bills.isEmpty)
          Card(
            child: EmptyState(
              icon: Icons.verified_outlined,
              title: 'No urgent bills',
              message:
                  'All upcoming critical payments are cleared or deferred.',
              actionLabel: 'Open Bills',
              actionIcon: Icons.receipt_long_outlined,
              onAction: onViewAll,
            ),
          )
        else
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (int i = 0; i < bills.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  _UrgentBillRow(
                    bill: bills[i],
                    now: now,
                    isDark: isDark,
                    scheme: scheme,
                    amountText: controller.formatMoney(bills[i].amount),
                    onTap: onViewAll,
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _UrgentBillRow extends StatelessWidget {
  const _UrgentBillRow({
    required this.bill,
    required this.now,
    required this.isDark,
    required this.scheme,
    required this.amountText,
    required this.onTap,
  });

  final CriticalPayment bill;
  final DateTime now;
  final bool isDark;
  final ColorScheme scheme;
  final String amountText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool overdue = bill.isOverdue(now);
    final bool grace = bill.isWithinGrace(now);
    final Color dueColor = overdue
        ? (isDark ? const Color(0xFFF87171) : AppColors.coralCritical)
        : scheme.onSurfaceVariant;
    final String dueLabel = DateHelpers.relativeDueLabel(
      bill.dueDate,
      reference: now,
    );

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppConstants.minTouchTarget + 16,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spaceMd,
            vertical: 12,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bill.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        PriorityBadge(priority: bill.priority, compact: true),
                        Text(
                          grace ? '$dueLabel • in grace' : dueLabel,
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: dueColor,
                                    fontWeight: overdue
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppConstants.spaceSm),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 132),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    amountText,
                    style: AppTheme.tabular(
                      (Theme.of(context).textTheme.titleMedium ??
                              const TextStyle())
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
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

class _PlaybookSnapshotCard extends StatelessWidget {
  const _PlaybookSnapshotCard({
    required this.controller,
    required this.onOpenPlaybook,
  });

  final CashKitController controller;
  final VoidCallback onOpenPlaybook;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int channelCount = controller.channels.length;
    final int offlineChannels =
        controller.channels.where((c) => c.worksOffline).length;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpenPlaybook,
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spaceMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.menu_book_outlined, color: scheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Disaster Playbook',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  Text(
                    '$offlineChannels/$channelCount offline',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final DisasterPhase phase in DisasterPhase.values) ...[
                    if (phase != DisasterPhase.values.first)
                      const SizedBox(width: 10),
                    Expanded(
                      child: _PhaseMiniBar(
                        label: phase.label,
                        value: controller.checklistCompletion(phase: phase),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhaseMiniBar extends StatelessWidget {
  const _PhaseMiniBar({required this.label, required this.value});

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int pct = (value * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: theme.textTheme.labelSmall),
            Text(
              '$pct%',
              style: AppTheme.tabular(
                (theme.textTheme.labelSmall ?? const TextStyle())
                    .copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: value.clamp(0.0, 1.0),
            minHeight: 6,
            backgroundColor: scheme.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
      ],
    );
  }
}
