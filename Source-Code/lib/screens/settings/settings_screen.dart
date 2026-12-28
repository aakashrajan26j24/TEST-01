import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../models/app_settings.dart';
import '../../state/cash_kit_controller.dart';

/// Offline settings, household goal configuration, theme switcher, and local
/// JSON snapshot export/import/reset screen.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.controller});

  final CashKitController controller;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _expenseController;
  String? _expenseError;

  @override
  void initState() {
    super.initState();
    final double monthly = widget.controller.settings.monthlyEssentialExpense;
    _expenseController = TextEditingController(
      text: monthly % 1 == 0
          ? monthly.toInt().toString()
          : monthly.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _expenseController.dispose();
    super.dispose();
  }

  Future<void> _saveExpense() async {
    final String cleaned = _expenseController.text.trim().replaceAll(',', '');
    final double? parsed = double.tryParse(cleaned);
    if (parsed == null || !parsed.isFinite || parsed < 0) {
      setState(() => _expenseError = 'Enter a valid non-negative number');
      return;
    }
    setState(() => _expenseError = null);
    await widget.controller.updateSettings(
      widget.controller.settings.copyWith(monthlyEssentialExpense: parsed),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Monthly essential expense updated')),
    );
  }

  Future<void> _showExportDialog() async {
    final String snapshot = widget.controller.exportSnapshotJson();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Export JSON Backup'),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Copy this offline backup snapshot and store it safely on your device.',
              ),
              const SizedBox(height: 12),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Theme.of(dialogContext)
                        .colorScheme
                        .surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: SingleChildScrollView(
                    child: SelectableText(
                      snapshot,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: snapshot));
              if (!dialogContext.mounted) return;
              Navigator.of(dialogContext).pop();
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Backup JSON copied to clipboard'),
                ),
              );
            },
            icon: const Icon(Icons.copy_rounded, size: 18),
            label: const Text('Copy JSON'),
          ),
        ],
      ),
    );
  }

  Future<void> _showImportDialog() async {
    final TextEditingController jsonCtrl = TextEditingController();
    String? errorText;
    bool importing = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Import JSON Backup'),
          content: SizedBox(
            width: 480,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Paste a previously exported Cash Kit snapshot JSON to restore all data.',
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: jsonCtrl,
                  maxLines: 8,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  decoration: InputDecoration(
                    hintText: '{"schemaVersion": 1, ...}',
                    errorText: errorText,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: importing
                  ? null
                  : () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton.icon(
              onPressed: importing
                  ? null
                  : () async {
                      setDialogState(() {
                        importing = true;
                        errorText = null;
                      });
                      try {
                        await widget.controller
                            .importSnapshotJson(jsonCtrl.text.trim());
                        final double monthly =
                            widget.controller.settings.monthlyEssentialExpense;
                        _expenseController.text = monthly % 1 == 0
                            ? monthly.toInt().toString()
                            : monthly.toStringAsFixed(2);
                        if (!dialogContext.mounted) return;
                        Navigator.of(dialogContext).pop();
                        if (!mounted) return;
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          const SnackBar(
                            content: Text('Backup snapshot restored'),
                          ),
                        );
                      } on FormatException catch (e) {
                        setDialogState(() {
                          importing = false;
                          errorText = e.message;
                        });
                      } catch (_) {
                        setDialogState(() {
                          importing = false;
                          errorText = 'Could not parse snapshot JSON';
                        });
                      }
                    },
              icon: const Icon(Icons.upload_file_rounded, size: 18),
              label: const Text('Import'),
            ),
          ],
        ),
      ),
    );

    jsonCtrl.dispose();
  }

  Future<void> _confirmReset() async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset sample data?'),
        content: const Text(
          'This replaces your current reserves, bills, channels, checklist, and settings with the starter dataset.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reset Data'),
          ),
        ],
      ),
    );

    if (ok == true) {
      await widget.controller.resetToDefaults();
      final double monthly = widget.controller.settings.monthlyEssentialExpense;
      _expenseController.text = monthly % 1 == 0
          ? monthly.toInt().toString()
          : monthly.toStringAsFixed(2);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sample data restored')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final CashKitController controller = widget.controller;
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final AppSettings settings = controller.settings;
        final CurrencyOption selectedCurrency = AppConstants.supportedCurrencies
            .firstWhere(
          (c) => c.code == settings.currencyCode,
          orElse: () => AppConstants.supportedCurrencies.first,
        );

        return Scaffold(
          appBar: AppBar(title: const Text('Settings & Backup')),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final bool isWide =
                    constraints.maxWidth >= AppConstants.wideBreakpoint;
                return Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isWide ? 760 : double.infinity,
                    ),
                    child: ListView(
                      padding: const EdgeInsets.all(AppConstants.spaceMd),
                      children: [
                        Text('Appearance', style: theme.textTheme.titleMedium),
                        const SizedBox(height: AppConstants.spaceSm),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(AppConstants.spaceMd),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Theme Mode',
                                  style: theme.textTheme.labelMedium,
                                ),
                                const SizedBox(height: 10),
                                SegmentedButton<ThemeMode>(
                                  segments: const [
                                    ButtonSegment(
                                      value: ThemeMode.system,
                                      icon: Icon(Icons.brightness_auto_outlined),
                                      label: Text('System'),
                                    ),
                                    ButtonSegment(
                                      value: ThemeMode.light,
                                      icon: Icon(Icons.light_mode_outlined),
                                      label: Text('Light'),
                                    ),
                                    ButtonSegment(
                                      value: ThemeMode.dark,
                                      icon: Icon(Icons.dark_mode_outlined),
                                      label: Text('Dark'),
                                    ),
                                  ],
                                  selected: {settings.themeMode},
                                  onSelectionChanged: (selection) {
                                    controller.setThemeMode(selection.first);
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppConstants.spaceLg),
                        Text(
                          'Household & Readiness Goal',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppConstants.spaceSm),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(AppConstants.spaceMd),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                DropdownButtonFormField<String>(
                                  initialValue: selectedCurrency.code,
                                  decoration: const InputDecoration(
                                    labelText: 'Currency',
                                    prefixIcon:
                                        Icon(Icons.currency_exchange_rounded),
                                  ),
                                  items: AppConstants.supportedCurrencies
                                      .map(
                                        (option) => DropdownMenuItem(
                                          value: option.code,
                                          child: Text(
                                            '${option.symbol} ${option.code} — ${option.name}',
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (code) {
                                    if (code == null) return;
                                    final CurrencyOption match = AppConstants
                                        .supportedCurrencies
                                        .firstWhere((c) => c.code == code);
                                    controller.updateSettings(
                                      settings.copyWith(
                                        currencyCode: match.code,
                                        currencySymbol: match.symbol,
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _expenseController,
                                        keyboardType: const TextInputType
                                            .numberWithOptions(decimal: true),
                                        decoration: InputDecoration(
                                          labelText:
                                              'Monthly essentials (${settings.currencySymbol})',
                                          errorText: _expenseError,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    FilledButton(
                                      onPressed: _saveExpense,
                                      child: const Text('Save'),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                _StepperRow(
                                  label: 'Target reserve months',
                                  valueText: '${settings.targetMonths} mo',
                                  onDecrement: settings.targetMonths > 1
                                      ? () => controller.updateSettings(
                                            settings.copyWith(
                                              targetMonths:
                                                  settings.targetMonths - 1,
                                            ),
                                          )
                                      : null,
                                  onIncrement: settings.targetMonths < 24
                                      ? () => controller.updateSettings(
                                            settings.copyWith(
                                              targetMonths:
                                                  settings.targetMonths + 1,
                                            ),
                                          )
                                      : null,
                                ),
                                const Divider(height: 20),
                                _StepperRow(
                                  label: 'Household members',
                                  valueText: '${settings.householdMembers}',
                                  onDecrement: settings.householdMembers > 1
                                      ? () => controller.updateSettings(
                                            settings.copyWith(
                                              householdMembers:
                                                  settings.householdMembers - 1,
                                            ),
                                          )
                                      : null,
                                  onIncrement: settings.householdMembers < 30
                                      ? () => controller.updateSettings(
                                            settings.copyWith(
                                              householdMembers:
                                                  settings.householdMembers + 1,
                                            ),
                                          )
                                      : null,
                                ),
                                const SizedBox(height: 14),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: scheme.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Computed target goal',
                                        style: theme.textTheme.labelMedium,
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: Alignment.centerRight,
                                          child: Text(
                                            controller.formatMoney(
                                              settings.targetReserveAmount,
                                            ),
                                            style: AppTheme.tabular(
                                              (theme.textTheme.titleMedium ??
                                                      const TextStyle())
                                                  .copyWith(
                                                color: scheme.primary,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppConstants.spaceLg),
                        Text(
                          'Offline Backup & Data',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppConstants.spaceSm),
                        Card(
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              ListTile(
                                leading: const Icon(Icons.download_outlined),
                                title: const Text('Export JSON snapshot'),
                                subtitle: const Text(
                                  'Copy all reserves, bills, channels, and checklist locally',
                                ),
                                trailing:
                                    const Icon(Icons.chevron_right_rounded),
                                onTap: _showExportDialog,
                              ),
                              const Divider(height: 1),
                              ListTile(
                                leading: const Icon(Icons.upload_outlined),
                                title: const Text('Import JSON snapshot'),
                                subtitle: const Text(
                                  'Restore from a previously saved backup',
                                ),
                                trailing:
                                    const Icon(Icons.chevron_right_rounded),
                                onTap: _showImportDialog,
                              ),
                              const Divider(height: 1),
                              ListTile(
                                leading: Icon(
                                  Icons.restore_rounded,
                                  color: scheme.error,
                                ),
                                title: Text(
                                  'Reset sample data',
                                  style: TextStyle(color: scheme.error),
                                ),
                                subtitle: const Text(
                                  'Restore starter disaster-readiness records',
                                ),
                                onTap: _confirmReset,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppConstants.spaceLg),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(AppConstants.spaceMd),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${AppConstants.appName} v${AppConstants.appVersion}',
                                  style: theme.textTheme.titleSmall,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${AppConstants.appTagline}. All data stays stored offline on this device with zero network calls or accounts required.',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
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

class _StepperRow extends StatelessWidget {
  const _StepperRow({
    required this.label,
    required this.valueText,
    required this.onDecrement,
    required this.onIncrement,
  });

  final String label;
  final String valueText;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(label, style: theme.textTheme.bodyLarge),
        ),
        IconButton(
          tooltip: 'Decrease $label',
          onPressed: onDecrement,
          icon: const Icon(Icons.remove_circle_outline),
        ),
        SizedBox(
          width: 56,
          child: Text(
            valueText,
            textAlign: TextAlign.center,
            style: AppTheme.tabular(
              (theme.textTheme.titleSmall ?? const TextStyle())
                  .copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Increase $label',
          onPressed: onIncrement,
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
  }
}
