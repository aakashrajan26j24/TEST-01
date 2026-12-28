import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/checklist_item.dart';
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
  DisasterPhase _selectedPhase = DisasterPhase.before;

  Future<void> _showAddChecklistDialog(BuildContext context) async {
    final TextEditingController titleCtrl = TextEditingController();
    final TextEditingController detailCtrl = TextEditingController();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    DisasterPhase phase = _selectedPhase;

    final ChecklistItem? created = await showDialog<ChecklistItem>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Checklist Step'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<DisasterPhase>(
                    initialValue: phase,
                    decoration: const InputDecoration(labelText: 'Phase'),
                    items: DisasterPhase.values
                        .map(
                          (p) => DropdownMenuItem(
                            value: p,
                            child: Text(p.label),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => phase = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: titleCtrl,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Step title',
                      hintText: 'e.g., Withdraw small bills before storm',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter a title for this step';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: detailCtrl,
                    maxLines: 2,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Details (optional)',
                      hintText: 'Any reminder or threshold',
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                Navigator.of(dialogContext).pop(
                  ChecklistItem(
                    id: widget.controller.generateId('chk'),
                    phase: phase,
                    title: titleCtrl.text.trim(),
                    detail: detailCtrl.text.trim(),
                  ),
                );
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );

    titleCtrl.dispose();
    detailCtrl.dispose();

    if (created != null) {
      await widget.controller.addChecklistItem(created);
    }
  }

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
                  heroTag: 'fab_add_channel',
                  onPressed: () => PaymentChannelSheet.show(
                    context,
                    controller: controller,
                  ),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add Channel'),
                )
              : FloatingActionButton.extended(
                  heroTag: 'fab_add_step',
                  onPressed: () => _showAddChecklistDialog(context),
                  icon: const Icon(Icons.add_task_rounded),
                  label: const Text('Add Step'),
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
                            : _ChecklistPhaseView(
                                controller: controller,
                                selectedPhase: _selectedPhase,
                                onPhaseChanged: (phase) =>
                                    setState(() => _selectedPhase = phase),
                                onAddStep: () =>
                                    _showAddChecklistDialog(context),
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

class _ChecklistPhaseView extends StatelessWidget {
  const _ChecklistPhaseView({
    required this.controller,
    required this.selectedPhase,
    required this.onPhaseChanged,
    required this.onAddStep,
  });

  final CashKitController controller;
  final DisasterPhase selectedPhase;
  final ValueChanged<DisasterPhase> onPhaseChanged;
  final VoidCallback onAddStep;

  Future<void> _confirmResetPhase(BuildContext context) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Reset ${selectedPhase.label} checklist?'),
        content: const Text(
          'Uncheck all items in this phase so you can run through them again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reset phase'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await controller.resetChecklistPhase(selectedPhase);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<ChecklistItem> phaseItems = controller.checklist
        .where((item) => item.phase == selectedPhase)
        .toList();
    final double phaseProgress =
        controller.checklistCompletion(phase: selectedPhase);
    final int pct = (phaseProgress * 100).round();
    final int doneCount = phaseItems.where((i) => i.isDone).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppConstants.spaceMd,
        AppConstants.spaceSm,
        AppConstants.spaceMd,
        96,
      ),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final DisasterPhase phase in DisasterPhase.values) ...[
                if (phase != DisasterPhase.values.first)
                  const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(
                    '${phase.label} (${(controller.checklistCompletion(phase: phase) * 100).round()}%)',
                  ),
                  selected: selectedPhase == phase,
                  onSelected: (_) => onPhaseChanged(phase),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.spaceMd),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${selectedPhase.label} Disaster Progress',
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$doneCount of ${phaseItems.length} steps complete ($pct%)',
                            style: AppTheme.tabular(
                              theme.textTheme.bodySmall ?? const TextStyle(),
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: doneCount > 0
                          ? () => _confirmResetPhase(context)
                          : null,
                      icon: const Icon(Icons.restart_alt_rounded, size: 18),
                      label: const Text('Reset'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: phaseProgress.clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor:
                        scheme.outlineVariant.withValues(alpha: 0.45),
                    semanticsLabel: '${selectedPhase.label} checklist progress',
                    semanticsValue: '$pct',
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (phaseItems.isEmpty)
          Card(
            child: EmptyState(
              icon: Icons.playlist_add_check_rounded,
              title: 'No ${selectedPhase.label.toLowerCase()} steps yet',
              message:
                  'Add custom cash-handling steps tailored to your household plan.',
              actionLabel: 'Add Step',
              onAction: onAddStep,
            ),
          )
        else
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (int i = 0; i < phaseItems.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  _ChecklistRow(
                    item: phaseItems[i],
                    onToggle: () =>
                        controller.toggleChecklistItem(phaseItems[i].id),
                    onDelete: () =>
                        controller.deleteChecklistItem(phaseItems[i].id),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _ChecklistRow extends StatelessWidget {
  const _ChecklistRow({
    required this.item,
    required this.onToggle,
    required this.onDelete,
  });

  final ChecklistItem item;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return CheckboxListTile(
      value: item.isDone,
      onChanged: (_) => onToggle(),
      controlAffinity: ListTileControlAffinity.leading,
      title: Text(
        item.title,
        style: theme.textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w600,
          decoration: item.isDone ? TextDecoration.lineThrough : null,
        ),
      ),
      subtitle: item.detail.trim().isNotEmpty
          ? Text(
              item.detail,
              style: theme.textTheme.bodySmall,
            )
          : null,
      secondary: IconButton(
        tooltip: 'Delete step',
        onPressed: onDelete,
        icon: Icon(
          Icons.delete_outline_rounded,
          size: 20,
          color: theme.colorScheme.onSurfaceVariant,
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
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
