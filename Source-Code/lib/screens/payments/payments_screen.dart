import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_helpers.dart';
import '../../models/critical_payment.dart';
import '../../state/cash_kit_controller.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/payment_entry_sheet.dart';
import '../../widgets/priority_badge.dart';

/// Critical bills & recurring payment schedule with priority/status filters,
/// overdue/grace highlights, summary totals, and one-tap status cycling.
class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key, required this.controller});

  final CashKitController controller;

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  PaymentPriority? _priorityFilter;
  PaymentStatus? _statusFilter;

  List<CriticalPayment> _filtered(List<CriticalPayment> source) {
    final List<CriticalPayment> result = source.where((payment) {
      if (_priorityFilter != null && payment.priority != _priorityFilter) {
        return false;
      }
      if (_statusFilter != null && payment.status != _statusFilter) {
        return false;
      }
      return true;
    }).toList();

    result.sort((a, b) {
      if (a.status != b.status) {
        if (a.status == PaymentStatus.upcoming) return -1;
        if (b.status == PaymentStatus.upcoming) return 1;
      }
      final int dateCmp = a.dueDate.compareTo(b.dueDate);
      if (dateCmp != 0) return dateCmp;
      return a.priority.index.compareTo(b.priority.index);
    });
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final CashKitController controller = widget.controller;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final List<CriticalPayment> all = controller.payments;
        final List<CriticalPayment> visible = _filtered(all);
        final DateTime now = DateTime.now();

        final double upcomingTotal = all
            .where((p) => p.status == PaymentStatus.upcoming)
            .fold<double>(0.0, (sum, p) => sum + p.amount);
        final double overdueTotal = all
            .where((p) => p.isOverdue(now))
            .fold<double>(0.0, (sum, p) => sum + p.amount);
        final double paidTotal = all
            .where((p) => p.status == PaymentStatus.paid)
            .fold<double>(0.0, (sum, p) => sum + p.amount);

        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'fab_add_bill',
            onPressed: () => PaymentEntrySheet.show(
              context,
              controller: controller,
            ),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Bill'),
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
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppConstants.spaceMd,
                      AppConstants.spaceMd,
                      AppConstants.spaceMd,
                      96,
                    ),
                    children: [
                      _PaymentsSummaryCard(
                        controller: controller,
                        upcomingTotal: upcomingTotal,
                        overdueTotal: overdueTotal,
                        paidTotal: paidTotal,
                      ),
                      const SizedBox(height: AppConstants.spaceMd),
                      _FilterBar(
                        priorityFilter: _priorityFilter,
                        statusFilter: _statusFilter,
                        onPriorityChanged: (p) =>
                            setState(() => _priorityFilter = p),
                        onStatusChanged: (s) =>
                            setState(() => _statusFilter = s),
                      ),
                      const SizedBox(height: AppConstants.spaceMd),
                      if (visible.isEmpty)
                        Card(
                          child: EmptyState(
                            icon: Icons.receipt_long_outlined,
                            title: all.isEmpty
                                ? 'No critical bills added'
                                : 'No matching bills',
                            message: all.isEmpty
                                ? 'Track essential utilities, rent, medicine, and insurance due during an outage.'
                                : 'Try clearing the active priority or status filters.',
                            actionLabel:
                                all.isEmpty ? 'Add Bill' : 'Clear filters',
                            actionIcon: all.isEmpty
                                ? Icons.add_rounded
                                : Icons.filter_alt_off_outlined,
                            onAction: all.isEmpty
                                ? () => PaymentEntrySheet.show(
                                      context,
                                      controller: controller,
                                    )
                                : () => setState(() {
                                      _priorityFilter = null;
                                      _statusFilter = null;
                                    }),
                          ),
                        )
                      else
                        for (final CriticalPayment payment in visible) ...[
                          _PaymentCard(
                            payment: payment,
                            controller: controller,
                            now: now,
                          ),
                          const SizedBox(height: 10),
                        ],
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
}

class _PaymentsSummaryCard extends StatelessWidget {
  const _PaymentsSummaryCard({
    required this.controller,
    required this.upcomingTotal,
    required this.overdueTotal,
    required this.paidTotal,
  });

  final CashKitController controller;
  final double upcomingTotal;
  final double overdueTotal;
  final double paidTotal;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color overdueColor =
        isDark ? const Color(0xFFF87171) : AppColors.coralCritical;
    final Color readyColor =
        isDark ? const Color(0xFF4ADE80) : AppColors.emeraldReady;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spaceMd),
        child: Wrap(
          spacing: 24,
          runSpacing: 12,
          children: [
            _SummaryItem(
              label: 'Upcoming Due',
              value: controller.formatMoney(upcomingTotal),
              color: Theme.of(context).colorScheme.onSurface,
            ),
            _SummaryItem(
              label: 'Overdue',
              value: controller.formatMoney(overdueTotal),
              color: overdueTotal > 0
                  ? overdueColor
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            _SummaryItem(
              label: 'Paid',
              value: controller.formatMoney(paidTotal),
              color: paidTotal > 0
                  ? readyColor
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: theme.textTheme.labelSmall),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTheme.tabular(
            (theme.textTheme.titleLarge ?? const TextStyle(fontSize: 18))
                .copyWith(color: color, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.priorityFilter,
    required this.statusFilter,
    required this.onPriorityChanged,
    required this.onStatusChanged,
  });

  final PaymentPriority? priorityFilter;
  final PaymentStatus? statusFilter;
  final ValueChanged<PaymentPriority?> onPriorityChanged;
  final ValueChanged<PaymentStatus?> onStatusChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              FilterChip(
                label: const Text('All'),
                selected: priorityFilter == null,
                onSelected: (_) => onPriorityChanged(null),
              ),
              for (final PaymentPriority p in PaymentPriority.values) ...[
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(p.label),
                  selected: priorityFilter == p,
                  onSelected: (selected) =>
                      onPriorityChanged(selected ? p : null),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('Any status'),
                selected: statusFilter == null,
                onSelected: (_) => onStatusChanged(null),
              ),
              for (final PaymentStatus s in PaymentStatus.values) ...[
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(s.label),
                  selected: statusFilter == s,
                  onSelected: (selected) =>
                      onStatusChanged(selected ? s : null),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({
    required this.payment,
    required this.controller,
    required this.now,
  });

  final CriticalPayment payment;
  final CashKitController controller;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    final bool overdue = payment.isOverdue(now);
    final bool inGrace = payment.isWithinGrace(now);
    final String dueLabel =
        DateHelpers.relativeDueLabel(payment.dueDate, reference: now);
    final Color overdueAccent = inGrace
        ? (isDark ? const Color(0xFFFBBF24) : AppColors.amberWarning)
        : (isDark ? const Color(0xFFF87171) : AppColors.coralCritical);

    final IconData toggleIcon = switch (payment.status) {
      PaymentStatus.upcoming => Icons.check_circle_outline_rounded,
      PaymentStatus.paid => Icons.pause_circle_outline_rounded,
      PaymentStatus.deferred => Icons.replay_rounded,
    };
    final String toggleTooltip = switch (payment.status) {
      PaymentStatus.upcoming => 'Mark paid',
      PaymentStatus.paid => 'Mark deferred',
      PaymentStatus.deferred => 'Mark upcoming',
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: overdue ? overdueAccent.withValues(alpha: 0.7) : scheme.outlineVariant,
          width: overdue ? 1.4 : 1,
        ),
      ),
      child: InkWell(
        onTap: () => PaymentEntrySheet.show(
          context,
          controller: controller,
          existing: payment,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spaceMd),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      payment.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        decoration: payment.status == PaymentStatus.paid
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        PriorityBadge(priority: payment.priority, compact: true),
                        PaymentStatusBadge(status: payment.status, compact: true),
                        if (payment.autopay)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Autopay',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      children: [
                        Text(
                          '${DateHelpers.dayMonth(payment.dueDate)} • $dueLabel',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: overdue
                                ? overdueAccent
                                : scheme.onSurfaceVariant,
                            fontWeight:
                                overdue ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                        Text(
                          payment.paymentChannel,
                          style: theme.textTheme.labelSmall,
                        ),
                        if (payment.gracePeriodDays > 0)
                          Text(
                            inGrace
                                ? 'Inside ${payment.gracePeriodDays}d grace'
                                : '${payment.gracePeriodDays}d grace',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: inGrace ? overdueAccent : scheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                    if (payment.note.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        payment.note,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppConstants.spaceSm),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 112),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        controller.formatMoney(payment.amount),
                        style: AppTheme.tabular(
                          (theme.textTheme.titleMedium ?? const TextStyle())
                              .copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    IconButton(
                      tooltip: toggleTooltip,
                      onPressed: () =>
                          controller.cyclePaymentStatus(payment.id),
                      icon: Icon(toggleIcon, color: scheme.primary),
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
