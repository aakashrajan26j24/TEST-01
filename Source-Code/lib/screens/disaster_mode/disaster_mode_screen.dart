import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_helpers.dart';
import '../../models/checklist_item.dart';
import '../../models/critical_payment.dart';
import '../../models/payment_channel.dart';
import '../../state/cash_kit_controller.dart';
import '../../widgets/readiness_ring.dart';

/// High-contrast, low-battery offline emergency card designed for power
/// outages and high-stress use.
class DisasterModeScreen extends StatelessWidget {
  const DisasterModeScreen({super.key, required this.controller});

  final CashKitController controller;

  Future<void> _copyText(
    BuildContext context,
    String label,
    String text,
  ) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied $label')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final double offlineCash = controller.offlineReadyReserve;
        final double totalReserve = controller.totalReserve;
        final int coverageDays = controller.estimatedCoverageDays;
        final int score = controller.readinessScore;
        final List<CriticalPayment> urgentBills =
            controller.topUrgentPayments(limit: 3);
        final List<PaymentChannel> criticalChannels = controller.channels
            .where(
              (c) =>
                  c.worksOffline ||
                  c.isPrimary ||
                  c.type == ChannelType.trustedContact,
            )
            .toList()
          ..sort((a, b) {
            if (a.isPrimary != b.isPrimary) return a.isPrimary ? -1 : 1;
            if (a.worksOffline != b.worksOffline) {
              return a.worksOffline ? -1 : 1;
            }
            return a.name.compareTo(b.name);
          });
        final int totalDone = controller.checklist.where((i) => i.isDone).length;
        final int totalSteps = controller.checklist.length;
        final double checklistPct = controller.checklistCompletion();
        final DateTime now = DateTime.now();

        return Scaffold(
          backgroundColor: AppColors.disasterBackground,
          appBar: AppBar(
            backgroundColor: AppColors.disasterBackground,
            foregroundColor: AppColors.disasterText,
            title: const Row(
              children: [
                Icon(
                  Icons.emergency_rounded,
                  color: AppColors.disasterAccent,
                  size: 22,
                ),
                SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'DISASTER MODE',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.disasterText,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.disasterAccent,
                ),
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
                label: const Text('Exit'),
              ),
            ],
          ),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final bool isWide =
                    constraints.maxWidth >= AppConstants.wideBreakpoint;
                return Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isWide ? 820 : double.infinity,
                    ),
                    child: ListView(
                      padding: const EdgeInsets.all(AppConstants.spaceMd),
                      children: [
                        // Offline status banner
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.disasterAccent
                                .withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.disasterAccent
                                  .withValues(alpha: 0.6),
                            ),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.wifi_off_rounded,
                                color: AppColors.disasterAccent,
                                size: 18,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Offline Quick-Card • Stored locally on device',
                                  style: TextStyle(
                                    color: AppColors.disasterAccent,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppConstants.spaceMd),

                        // Available cash hero card
                        _DisasterCard(
                          borderColor: AppColors.disasterAccent
                              .withValues(alpha: 0.55),
                          child: Row(
                            children: [
                              ReadinessRing(
                                score: score,
                                size: 108,
                                strokeWidth: 10,
                                onDarkBackground: true,
                              ),
                              const SizedBox(width: AppConstants.spaceMd),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'CASH AVAILABLE OFFLINE',
                                      style: TextStyle(
                                        color: AppColors.disasterMuted,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        controller.formatMoney(offlineCash),
                                        style: AppTheme.tabular(
                                          const TextStyle(
                                            color: AppColors.disasterText,
                                            fontSize: 32,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Total reserve: ${controller.formatMoney(totalReserve)}',
                                      style: AppTheme.tabular(
                                        const TextStyle(
                                          color: AppColors.disasterMuted,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Est. coverage: $coverageDays days',
                                      style: AppTheme.tabular(
                                        const TextStyle(
                                          color: AppColors.disasterAccent,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppConstants.spaceMd),

                        // Top 3 Urgent Bills
                        _SectionHeader(
                          icon: Icons.priority_high_rounded,
                          title: 'TOP 3 URGENT BILLS',
                        ),
                        const SizedBox(height: 8),
                        _DisasterCard(
                          child: urgentBills.isEmpty
                              ? const Text(
                                  'No urgent unpaid bills recorded.',
                                  style: TextStyle(
                                    color: AppColors.disasterMuted,
                                    fontSize: 14,
                                  ),
                                )
                              : Column(
                                  children: [
                                    for (int i = 0;
                                        i < urgentBills.length;
                                        i++) ...[
                                      if (i > 0)
                                        const Divider(
                                          color: Colors.white24,
                                          height: 20,
                                        ),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  urgentBills[i].title,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    color:
                                                        AppColors.disasterText,
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  '${DateHelpers.relativeDueLabel(urgentBills[i].dueDate, reference: now)} • ${urgentBills[i].priority.label} • ${urgentBills[i].paymentChannel}',
                                                  style: TextStyle(
                                                    color: urgentBills[i]
                                                            .isOverdue(now)
                                                        ? const Color(
                                                            0xFFF87171,
                                                          )
                                                        : AppColors
                                                            .disasterMuted,
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          ConstrainedBox(
                                            constraints: const BoxConstraints(
                                              maxWidth: 132,
                                            ),
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              alignment: Alignment.centerRight,
                                              child: Text(
                                                controller.formatMoney(
                                                  urgentBills[i].amount,
                                                ),
                                                style: AppTheme.tabular(
                                                  const TextStyle(
                                                    color: AppColors
                                                        .disasterAccent,
                                                    fontSize: 17,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                        ),
                        const SizedBox(height: AppConstants.spaceMd),

                        // Critical Offline Contacts & Channels
                        _SectionHeader(
                          icon: Icons.contact_phone_outlined,
                          title: 'CRITICAL CHANNELS & CONTACTS',
                        ),
                        const SizedBox(height: 8),
                        _DisasterCard(
                          child: criticalChannels.isEmpty
                              ? const Text(
                                  'Add offline payment channels or trusted contacts in Playbook.',
                                  style: TextStyle(
                                    color: AppColors.disasterMuted,
                                    fontSize: 14,
                                  ),
                                )
                              : Column(
                                  children: [
                                    for (int i = 0;
                                        i < criticalChannels.length;
                                        i++) ...[
                                      if (i > 0)
                                        const Divider(
                                          color: Colors.white24,
                                          height: 20,
                                        ),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  criticalChannels[i].name,
                                                  style: const TextStyle(
                                                    color:
                                                        AppColors.disasterText,
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                SelectableText(
                                                  criticalChannels[i]
                                                      .providerOrPhone,
                                                  style: const TextStyle(
                                                    color: AppColors
                                                        .disasterAccent,
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                if (criticalChannels[i]
                                                    .backupNote
                                                    .isNotEmpty) ...[
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    criticalChannels[i]
                                                        .backupNote,
                                                    style: const TextStyle(
                                                      color: AppColors
                                                          .disasterMuted,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                          IconButton(
                                            tooltip: 'Copy contact details',
                                            color: AppColors.disasterAccent,
                                            onPressed: () => _copyText(
                                              context,
                                              criticalChannels[i].name,
                                              criticalChannels[i]
                                                  .providerOrPhone,
                                            ),
                                            icon:
                                                const Icon(Icons.copy_rounded),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                        ),
                        const SizedBox(height: AppConstants.spaceMd),

                        // Checklist Progress
                        _SectionHeader(
                          icon: Icons.checklist_rounded,
                          title: 'PLAYBOOK CHECKLIST',
                        ),
                        const SizedBox(height: 8),
                        _DisasterCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '$totalDone / $totalSteps steps done',
                                    style: AppTheme.tabular(
                                      const TextStyle(
                                        color: AppColors.disasterText,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${(checklistPct * 100).round()}%',
                                    style: AppTheme.tabular(
                                      const TextStyle(
                                        color: AppColors.disasterAccent,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: LinearProgressIndicator(
                                  value: checklistPct.clamp(0.0, 1.0),
                                  minHeight: 8,
                                  color: AppColors.disasterAccent,
                                  backgroundColor: Colors.white24,
                                  semanticsLabel:
                                      'Overall disaster checklist progress',
                                  semanticsValue:
                                      '${(checklistPct * 100).round()}',
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  for (final DisasterPhase phase
                                      in DisasterPhase.values) ...[
                                    if (phase != DisasterPhase.values.first)
                                      const SizedBox(width: 10),
                                    Expanded(
                                      child: _PhaseStat(
                                        label: phase.label,
                                        pct: (controller.checklistCompletion(
                                                  phase: phase,
                                                ) *
                                                100)
                                            .round(),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppConstants.spaceLg),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _DisasterCard extends StatelessWidget {
  const _DisasterCard({required this.child, this.borderColor});

  final Widget child;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spaceMd),
      decoration: BoxDecoration(
        color: AppColors.disasterSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor ?? Colors.white24),
      ),
      child: child,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.disasterAccent),
        const SizedBox(width: 6),
        Text(
          title,
          style: const TextStyle(
            color: AppColors.disasterMuted,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.9,
          ),
        ),
      ],
    );
  }
}

class _PhaseStat extends StatelessWidget {
  const _PhaseStat({required this.label, required this.pct});

  final String label;
  final int pct;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.disasterMuted,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$pct%',
            style: AppTheme.tabular(
              const TextStyle(
                color: AppColors.disasterText,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
