import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/readiness_calculator.dart';
import '../models/cash_reserve_entry.dart';
import '../state/cash_kit_controller.dart';

/// Small-bill denomination breakdown sheet that syncs calculated totals back
/// to a [CashReserveEntry].
class DenominationSheet extends StatefulWidget {
  const DenominationSheet({
    super.key,
    required this.controller,
    required this.entry,
  });

  final CashKitController controller;
  final CashReserveEntry entry;

  static Future<void> show(
    BuildContext context, {
    required CashKitController controller,
    required CashReserveEntry entry,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => DenominationSheet(
        controller: controller,
        entry: entry,
      ),
    );
  }

  @override
  State<DenominationSheet> createState() => _DenominationSheetState();
}

class _DenominationSheetState extends State<DenominationSheet> {
  late final List<int> _bills;
  late final Map<int, TextEditingController> _countControllers;
  late final Map<int, int> _counts;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final String code = widget.controller.settings.currencyCode.toUpperCase();
    final Set<int> billSet = {
      ...(AppConstants.denominationsByCurrency[code] ??
          const [500, 200, 100, 50, 20, 10]),
      ...widget.entry.denominations.keys.where((k) => k > 0),
    };
    _bills = billSet.toList()..sort((a, b) => b.compareTo(a));
    _counts = {
      for (final int bill in _bills)
        bill: widget.entry.denominations[bill] ?? 0,
    };
    _countControllers = {
      for (final int bill in _bills)
        bill: TextEditingController(
          text: (_counts[bill] ?? 0) > 0 ? '${_counts[bill]}' : '',
        ),
    };
  }

  @override
  void dispose() {
    for (final TextEditingController ctrl in _countControllers.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  double get _total => ReadinessCalculator.denominationSum(_counts);

  int get _totalNotes => _counts.values.fold<int>(0, (sum, c) => sum + c);

  double get _smallBillRatio {
    final double total = _total;
    if (total <= 0 || _bills.isEmpty) return 0.0;
    final int cutoff = _bills.first >= 200 ? 100 : 20;
    double smallSum = 0.0;
    _counts.forEach((bill, count) {
      if (bill <= cutoff && count > 0) {
        smallSum += bill * count;
      }
    });
    return (smallSum / total).clamp(0.0, 1.0);
  }

  void _setCount(int bill, int next) {
    final int clamped = next.clamp(0, 99999);
    setState(() {
      _counts[bill] = clamped;
      final String text = clamped > 0 ? '$clamped' : '';
      final TextEditingController ctrl = _countControllers[bill]!;
      if (ctrl.text != text) {
        ctrl.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
      }
    });
  }

  void _clearAll() {
    setState(() {
      for (final int bill in _bills) {
        _counts[bill] = 0;
        _countControllers[bill]!.clear();
      }
    });
  }

  Future<void> _syncToEntry() async {
    if (_saving) return;
    setState(() => _saving = true);

    final Map<int, int> nonZero = {
      for (final MapEntry<int, int> item in _counts.entries)
        if (item.value > 0) item.key: item.value,
    };

    await widget.controller.updateReserveDenominations(
      widget.entry.id,
      nonZero,
    );
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    final EdgeInsets viewInsets = MediaQuery.viewInsetsOf(context);
    final String symbol = widget.controller.settings.currencySymbol;
    final int smallPct = (_smallBillRatio * 100).round();
    final Color smallColor = smallPct >= 30
        ? (isDark ? const Color(0xFF4ADE80) : AppColors.emeraldReady)
        : (isDark ? const Color(0xFFFBBF24) : AppColors.amberWarning);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      builder: (context, scrollController) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            AppConstants.spaceMd,
            0,
            AppConstants.spaceMd,
            viewInsets.bottom + AppConstants.spaceMd,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Small-Bill Counter',
                          style: theme.textTheme.titleLarge,
                        ),
                        Text(
                          widget.entry.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: _totalNotes > 0 ? _clearAll : null,
                    child: const Text('Clear'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Counted Total',
                            style: theme.textTheme.labelSmall,
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              widget.controller.formatMoney(_total),
                              style: AppTheme.tabular(
                                (theme.textTheme.headlineMedium ??
                                        const TextStyle(fontSize: 24))
                                    .copyWith(fontWeight: FontWeight.w800),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '$_totalNotes notes',
                          style: theme.textTheme.labelMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$smallPct% small bills',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: smallColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  controller: scrollController,
                  itemCount: _bills.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final int bill = _bills[index];
                    final int count = _counts[bill] ?? 0;
                    final double rowTotal = (bill * count).toDouble();
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: scheme.outlineVariant),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 64,
                            child: Text(
                              '$symbol$bill',
                              style: AppTheme.tabular(
                                (theme.textTheme.titleMedium ??
                                        const TextStyle())
                                    .copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Decrease $symbol$bill count',
                            onPressed: count > 0
                                ? () => _setCount(bill, count - 1)
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          SizedBox(
                            width: 56,
                            child: TextField(
                              controller: _countControllers[bill],
                              textAlign: TextAlign.center,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                hintText: '0',
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 10,
                                ),
                              ),
                              onChanged: (raw) {
                                final int parsed =
                                    int.tryParse(raw.trim()) ?? 0;
                                setState(() {
                                  _counts[bill] = parsed.clamp(0, 99999);
                                });
                              },
                            ),
                          ),
                          IconButton(
                            tooltip: 'Increase $symbol$bill count',
                            onPressed: () => _setCount(bill, count + 1),
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                          Expanded(
                            child: Text(
                              widget.controller.formatMoney(rowTotal),
                              textAlign: TextAlign.end,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.tabular(
                                (theme.textTheme.labelLarge ??
                                        const TextStyle())
                                    .copyWith(color: scheme.onSurfaceVariant),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _saving ? null : _syncToEntry,
                icon: const Icon(Icons.sync_rounded),
                label: Text(
                  'Sync ${widget.controller.formatMoney(_total)} to Entry',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
