import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../models/cash_reserve_entry.dart';
import '../state/cash_kit_controller.dart';

/// Modal bottom sheet to add, edit, or delete an emergency cash reserve entry.
class CashEntrySheet extends StatefulWidget {
  const CashEntrySheet({
    super.key,
    required this.controller,
    this.existing,
  });

  final CashKitController controller;
  final CashReserveEntry? existing;

  static Future<void> show(
    BuildContext context, {
    required CashKitController controller,
    CashReserveEntry? existing,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => CashEntrySheet(
        controller: controller,
        existing: existing,
      ),
    );
  }

  @override
  State<CashEntrySheet> createState() => _CashEntrySheetState();
}

class _CashEntrySheetState extends State<CashEntrySheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late ReserveLocation _location;
  late ReserveCategory _category;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final CashReserveEntry? e = widget.existing;
    _titleController = TextEditingController(text: e?.title ?? '');
    _amountController = TextEditingController(
      text: e == null
          ? ''
          : (e.amount % 1 == 0
              ? e.amount.toInt().toString()
              : e.amount.toStringAsFixed(2)),
    );
    _noteController = TextEditingController(text: e?.note ?? '');
    _location = e?.location ?? ReserveLocation.homeSafe;
    _category = e?.category ?? ReserveCategory.cash;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);

    final String title = _titleController.text.trim();
    final double amount = double.parse(
      _amountController.text.trim().replaceAll(',', ''),
    );
    final String note = _noteController.text.trim();

    if (_isEditing) {
      final CashReserveEntry updated = widget.existing!.copyWith(
        title: title,
        location: _location,
        category: _category,
        amount: amount,
        note: note,
        updatedAt: DateTime.now(),
      );
      await widget.controller.updateReserveEntry(updated);
    } else {
      final CashReserveEntry created = CashReserveEntry(
        id: widget.controller.generateId('res'),
        title: title,
        location: _location,
        category: _category,
        amount: amount,
        note: note,
        updatedAt: DateTime.now(),
      );
      await widget.controller.addReserveEntry(created);
    }

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _confirmDelete() async {
    final CashReserveEntry? existing = widget.existing;
    if (existing == null || _saving) return;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete reserve entry?'),
        content: Text(
          'Remove "${existing.title}" (${widget.controller.formatMoney(existing.amount)}) from your emergency reserve?',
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
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _saving = true);
      await widget.controller.deleteReserveEntry(existing.id);
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final EdgeInsets viewInsets = MediaQuery.viewInsetsOf(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppConstants.spaceMd,
        0,
        AppConstants.spaceMd,
        viewInsets.bottom + AppConstants.spaceMd,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _isEditing ? 'Edit Cash Reserve' : 'Add Cash Reserve',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  if (_isEditing)
                    IconButton(
                      tooltip: 'Delete entry',
                      onPressed: _saving ? null : _confirmDelete,
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: theme.colorScheme.error,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppConstants.spaceMd),
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Reserve label',
                  hintText: 'e.g., Go-Bag Cash Envelope',
                  prefixIcon: Icon(Icons.label_outline_rounded),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a label for this reserve';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText:
                      'Amount (${widget.controller.settings.currencySymbol})',
                  hintText: '0',
                  prefixIcon: const Icon(Icons.payments_outlined),
                ),
                validator: (value) {
                  final String cleaned =
                      (value ?? '').trim().replaceAll(',', '');
                  final double? parsed = double.tryParse(cleaned);
                  if (parsed == null || !parsed.isFinite || parsed < 0) {
                    return 'Enter a valid non-negative amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<ReserveCategory>(
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: ReserveCategory.values
                    .map(
                      (c) => DropdownMenuItem(
                        value: c,
                        child: Text(c.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<ReserveLocation>(
                initialValue: _location,
                decoration: const InputDecoration(
                  labelText: 'Storage location',
                  prefixIcon: Icon(Icons.place_outlined),
                ),
                items: ReserveLocation.values
                    .map(
                      (loc) => DropdownMenuItem(
                        value: loc,
                        child: Text(loc.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _location = value);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteController,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'Sealed envelope date, access instructions, etc.',
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
              ),
              const SizedBox(height: AppConstants.spaceLg),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.check_rounded),
                label: Text(_isEditing ? 'Save Changes' : 'Add Reserve'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
