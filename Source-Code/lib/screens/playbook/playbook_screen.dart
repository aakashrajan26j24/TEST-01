import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../models/payment_channel.dart';
import '../../state/cash_kit_controller.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/payment_channel_sheet.dart';

/// Disaster playbook housing offline backup payment channels and emergency
/// phase checklists.
class PlaybookScreen extends StatefulWidget {
  const PlaybookScreen({super.key, required this.controller});

  final CashKitController controller;

  @override
  State<PlaybookScreen> createState() => _PlaybookScreenState();
}

enum _PlaybookSection { channels, checklist }

class _PlaybookScreenState extends State<PlaybookScreen> {
  _PlaybookSection _section = _PlaybookSection.channels;

  @override
  Widget build(BuildContext context) {
    final CashKitController controller = widget.controller;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final List<PaymentChannel> channels = [...controller.channels]
          ..sort((a, b) {
            if (a.isPrimary != b.isPrimary) return a.isPrimary ? -1 : 1;
            if (a.worksOffline != b.worksOffline) {
              return a.worksOffline ? -1 : 1;
            }
            return a.name.compareTo(b.name);
          });

        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: _section == _PlaybookSection.channels
              ? FloatingActionButton.extended(
                  onPressed: () => PaymentChannelSheet.show(
                    context,
                    controller: controller,
                  ),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add Channel'),
                )
              : null,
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
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppConstants.spaceMd,
                          AppConstants.spaceMd,
                          AppConstants.spaceMd,
                          AppConstants.spaceSm,
                        ),
                        child: SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<_PlaybookSection>(
                            segments: const [
                              ButtonSegment(
                                value: _PlaybookSection.channels,
                                icon: Icon(Icons.credit_card_outlined),
                                label: Text('Backup Channels'),
                              ),
                              ButtonSegment(
                                value: _PlaybookSection.checklist,
                                icon: Icon(Icons.checklist_rounded),
                                label: Text('Checklist'),
                              ),
                            ],
                            selected: {_section},
                            onSelectionChanged: (selection) {
                              setState(() => _section = selection.first);
                            },
                          ),
                        ),
                      ),
                      Expanded(
                        child: _section == _PlaybookSection.channels
                            ? _ChannelsListView(
                                channels: channels,
                                controller: controller,
                              )
                            : const EmptyState(
                                icon: Icons.checklist_rounded,
                                title: 'Disaster Checklist',
                                message:
                                    'Before / During / After checklist view is added in Prompt 20.',
                              ),
                      ),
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

class _ChannelsListView extends StatelessWidget {
  const _ChannelsListView({
    required this.channels,
    required this.controller,
  });

  final List<PaymentChannel> channels;
  final CashKitController controller;

  Future<void> _copyInfo(BuildContext context, PaymentChannel channel) async {
    await Clipboard.setData(ClipboardData(text: channel.providerOrPhone));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied "${channel.name}" details to clipboard'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (channels.isEmpty) {
      return EmptyState(
        icon: Icons.wifi_off_rounded,
        title: 'No backup channels saved',
        message:
            'Add physical cash, prepaid cards, secondary banks, or trusted contacts for network outages.',
        actionLabel: 'Add Channel',
        onAction: () => PaymentChannelSheet.show(
          context,
          controller: controller,
        ),
      );
    }

    final int offlineCount = channels.where((c) => c.worksOffline).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppConstants.spaceMd,
        AppConstants.spaceSm,
        AppConstants.spaceMd,
        96,
      ),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.spaceMd),
            child: Row(
              children: [
                Icon(
                  Icons.wifi_off_rounded,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$offlineCount of ${channels.length} channels work offline',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Text(
                        'Keep at least two offline methods and one trusted contact ready.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (final PaymentChannel channel in channels) ...[
          _ChannelCard(
            channel: channel,
            onCopy: () => _copyInfo(context, channel),
            onTap: () => PaymentChannelSheet.show(
              context,
              controller: controller,
              existing: channel,
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _ChannelCard extends StatelessWidget {
  const _ChannelCard({
    required this.channel,
    required this.onCopy,
    required this.onTap,
  });

  final PaymentChannel channel;
  final VoidCallback onCopy;
  final VoidCallback onTap;

  static IconData _iconFor(ChannelType type) {
    return switch (type) {
      ChannelType.cash => Icons.payments_outlined,
      ChannelType.card => Icons.credit_card_outlined,
      ChannelType.bank => Icons.account_balance_outlined,
      ChannelType.mobileWallet => Icons.phone_android_outlined,
      ChannelType.trustedContact => Icons.contact_phone_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spaceMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(_iconFor(channel.type), color: scheme.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          channel.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            Text(
                              channel.type.label,
                              style: theme.textTheme.labelSmall,
                            ),
                            if (channel.isPrimary)
                              _TagChip(
                                label: 'Primary',
                                icon: Icons.star_rounded,
                                foreground: isDark
                                    ? AppColors.primaryTealDark
                                    : AppColors.primaryTeal,
                                background: (isDark
                                        ? AppColors.primaryTealDark
                                        : AppColors.primaryTeal)
                                    .withValues(alpha: isDark ? 0.22 : 0.12),
                              ),
                            _TagChip(
                              label: channel.worksOffline
                                  ? 'Works offline'
                                  : 'Needs network',
                              icon: channel.worksOffline
                                  ? Icons.wifi_off_rounded
                                  : Icons.wifi_rounded,
                              foreground: channel.worksOffline
                                  ? (isDark
                                      ? const Color(0xFF86EFAC)
                                      : AppColors.emeraldReady)
                                  : (isDark
                                      ? const Color(0xFFFCD34D)
                                      : AppColors.amberWarning),
                              background: channel.worksOffline
                                  ? (isDark
                                      ? AppColors.emeraldReadyDarkBg
                                      : AppColors.emeraldReadySoft)
                                  : (isDark
                                      ? AppColors.amberWarningDarkBg
                                      : AppColors.amberWarningSoft),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (channel.providerOrPhone.trim().isNotEmpty)
                    IconButton(
                      tooltip: 'Copy contact or account info',
                      onPressed: onCopy,
                      icon: const Icon(Icons.copy_rounded, size: 20),
                    ),
                ],
              ),
              if (channel.providerOrPhone.trim().isNotEmpty) ...[
                const SizedBox(height: 10),
                SelectableText(
                  channel.providerOrPhone,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (channel.backupNote.trim().isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  channel.backupNote,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({
    required this.label,
    required this.icon,
    required this.foreground,
    required this.background,
  });

  final String label;
  final IconData icon;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: foreground),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}
