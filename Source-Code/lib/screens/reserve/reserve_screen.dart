import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_helpers.dart';
import '../../core/utils/readiness_calculator.dart';
import '../../models/cash_reserve_entry.dart';
import '../../state/cash_kit_controller.dart';
import '../../widgets/cash_entry_sheet.dart';
import '../../widgets/denomination_sheet.dart';
import '../../widgets/empty_state.dart';

/// Emergency cash reserve vault showing target progress, category totals, and
/// entries grouped by physical or liquid storage location.
class ReserveScreen extends StatelessWidget {
  const ReserveScreen({super.key, required this.controller});

  final CashKitController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final List<CashReserveEntry> entries = controller.reserveEntries;
        final double total = controller.totalReserve;
        final double offline = controller.offlineReadyReserve;
        final double target = controller.settings.targetReserveAmount;
        final double progress = controller.goalProgress;
        final Map<ReserveCategory, double> byCategory =
            ReadinessCalculator.reserveByCategory(entries);

        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'fab_add_cash',
            onPressed: () => CashEntrySheet.show(
              context,
              controller: controller,
            ),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Cash'),
          ),
          body: LayoutBuilder(
            builder: (context, constraints) {
              final bool isWide =
                  constraints.maxWidth >= AppConstants.wideBreakpoint;
              return Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isWide ? 1040 : double.infinity,
                  ),
                  child: entries.isEmpty
                      ? EmptyState(
                          icon: Icons.account_balance_wallet_outlined,
                          title: 'No cash reserves recorded',
                          message:
                              'Track physical cash, go-bag envelopes, prepaid cards, and liquid bank reserves for outages.',
                          actionLabel: 'Add Reserve',
                          onAction: () => CashEntrySheet.show(
                            context,
                            controller: controller,
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(
                            AppConstants.spaceMd,
                            AppConstants.spaceMd,
                            AppConstants.spaceMd,
                            96,
                          ),
                          children: [
                            _ReserveSummaryCard(
                              controller: controller,
                              total: total,
                              offline: offline,
                              target: target,
                              progress: progress,
                            ),
                            const SizedBox(height: AppConstants.spaceMd),
                            _CategoryBreakdownStrip(
                              controller: controller,
                              totals: byCategory,
                              grandTotal: total,
                            ),
                            const SizedBox(height: AppConstants.spaceLg),
                            ..._buildLocationGroups(context, entries),
                          ],
                        ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  List<Widget> _buildLocationGroups(
    BuildContext context,
    List<CashReserveEntry> entries,
  ) {
    final List<Widget> widgets = [];
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    for (final ReserveLocation location in ReserveLocation.values) {
      final List<CashReserveEntry> group =
          entries.where((e) => e.location == location).toList();
      if (group.isEmpty) continue;

      final double groupTotal =
          group.fold<double>(0.0, (sum, e) => sum + e.amount);

      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: AppConstants.spaceMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(
                  left: 2,
                  right: 2,
                  bottom: AppConstants.spaceSm,
                ),
                child: Row(
                  children: [
                    Icon(
                      _locationIcon(location),
                      size: 18,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        location.label,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    Text(
                      controller.formatMoney(groupTotal),
                      style: AppTheme.tabular(
                        (theme.textTheme.titleSmall ?? const TextStyle())
                            .copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (int i = 0; i < group.length; i++) ...[
                      if (i > 0) const Divider(height: 1),
                      _ReserveEntryTile(
                        entry: group[i],
                        controller: controller,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
    return widgets;
  }

  static IconData _locationIcon(ReserveLocation location) {
    return switch (location) {
      ReserveLocation.homeSafe => Icons.lock_outline_rounded,
      ReserveLocation.goBag => Icons.backpack_outlined,
      ReserveLocation.vehicle => Icons.directions_car_outlined,
      ReserveLocation.bankLiquid => Icons.account_balance_outlined,
      ReserveLocation.trustedFamily => Icons.family_restroom_outlined,
    };
  }
}

class _ReserveSummaryCard extends StatelessWidget {
  const _ReserveSummaryCard({
    required this.controller,
    required this.total,
    required this.offline,
    required this.target,
    required this.progress,
  });

  final CashKitController controller;
  final double total;
  final double offline;
  final double target;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    final int pct = (progress * 100).round();
    final double gap = (target - total).clamp(0.0, double.infinity);
    final Color barColor =
        AppColors.readinessColor(controller.readinessScore, dark: isDark);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spaceMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Emergency Reserve',
                        style: theme.textTheme.labelMedium,
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          controller.formatMoney(total),
                          style: AppTheme.tabular(
                            theme.textTheme.displaySmall ??
                                const TextStyle(fontSize: 32),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$pct% of goal',
                    style: AppTheme.tabular(
                      (theme.textTheme.labelMedium ?? const TextStyle())
                          .copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                minHeight: 8,
                color: barColor,
                backgroundColor: scheme.outlineVariant.withValues(alpha: 0.45),
                semanticsLabel: 'Emergency reserve target progress',
                semanticsValue: '$pct',
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _MiniStat(
                  label: 'Target',
                  value: target > 0 ? controller.formatMoney(target) : 'Not set',
                ),
                _MiniStat(
                  label: 'Offline Ready',
                  value: controller.formatMoney(offline),
                ),
                _MiniStat(
                  label: gap > 0 ? 'Remaining Gap' : 'Surplus',
                  value: gap > 0
                      ? controller.formatMoney(gap)
                      : controller.formatMoney(total - target),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelSmall),
        Text(
          value,
          style: AppTheme.tabular(
            (theme.textTheme.titleSmall ?? const TextStyle())
                .copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _CategoryBreakdownStrip extends StatelessWidget {
  const _CategoryBreakdownStrip({
    required this.controller,
    required this.totals,
    required this.grandTotal,
  });

  final CashKitController controller;
  final Map<ReserveCategory, double> totals;
  final double grandTotal;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final int cols = constraints.maxWidth >= 600 ? 4 : 2;
        const double gap = 10;
        final double width = (constraints.maxWidth - gap * (cols - 1)) / cols;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: ReserveCategory.values.map((category) {
            final double amount = totals[category] ?? 0.0;
            final int share =
                grandTotal > 0 ? ((amount / grandTotal) * 100).round() : 0;
            return SizedBox(
              width: width,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall,
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          controller.formatMoney(amount),
                          style: AppTheme.tabular(
                            (theme.textTheme.titleMedium ?? const TextStyle())
                                .copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$share% of total',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _ReserveEntryTile extends StatelessWidget {
  const _ReserveEntryTile({
    required this.entry,
    required this.controller,
  });

  final CashReserveEntry entry;
  final CashKitController controller;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    final int billCount =
        entry.denominations.values.fold<int>(0, (sum, c) => sum + c);

    return InkWell(
      onTap: () => CashEntrySheet.show(
        context,
        controller: controller,
        existing: entry,
      ),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text(
                          entry.category.label,
                          style: theme.textTheme.labelSmall,
                        ),
                        if (entry.isOfflineReady)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.emeraldReadyDarkBg
                                  : AppColors.emeraldReadySoft,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Offline',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: isDark
                                    ? const Color(0xFF86EFAC)
                                    : AppColors.emeraldReady,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        if (billCount > 0)
                          Text(
                            '$billCount bills logged',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.primary,
                            ),
                          ),
                      ],
                    ),
                    if (entry.note.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        entry.note,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                    const SizedBox(height: 2),
                    Text(
                      'Updated ${DateHelpers.dayMonth(entry.updatedAt)}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppConstants.spaceSm),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 132),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        controller.formatMoney(entry.amount),
                        style: AppTheme.tabular(
                          (theme.textTheme.titleMedium ?? const TextStyle())
                              .copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (entry.category == ReserveCategory.cash)
                          IconButton(
                            tooltip: 'Count small bills',
                            visualDensity: VisualDensity.compact,
                            onPressed: () => DenominationSheet.show(
                              context,
                              controller: controller,
                              entry: entry,
                            ),
                            icon: Icon(
                              Icons.calculate_outlined,
                              size: 20,
                              color: scheme.primary,
                            ),
                          ),
                        Icon(
                          Icons.edit_outlined,
                          size: 16,
                          color: scheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
