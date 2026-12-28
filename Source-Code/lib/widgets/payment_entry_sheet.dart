import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/date_helpers.dart';
import '../models/critical_payment.dart';
import '../state/cash_kit_controller.dart';

/// Modal bottom sheet to add, edit, or delete a critical payment obligation.
class PaymentEntrySheet extends StatefulWidget {
  const PaymentEntrySheet({
    super.key,
    required this.controller,
    this.existing,
  });

  final CashKitController controller;
  final CriticalPayment? existing;

  static Future<void> show(
    BuildContext context, {
    required CashKitController controller,
    CriticalPayment? existing,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => PaymentEntrySheet(
        controller: controller,
        existing: existing,
      ),
    );
  }

  @override
  State<PaymentEntrySheet> createState() => _PaymentEntrySheetState();
}

class _PaymentEntrySheetState extends State<PaymentEntrySheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _graceController;
  late final TextEditingController _noteController;

  late DateTime _dueDate;
  late PaymentPriority _priority;
  late PaymentStatus _status;
  late bool _autopay;
  late String _paymentChannel;
  late List<String> _channelOptions;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final CriticalPayment? p = widget.existing;
    _titleController = TextEditingController(text: p?.title ?? '');
    _amountController = TextEditingController(
      text: p == null
          ? ''
          : (p.amount % 1 == 0
              ? p.amount.toInt().toString()
              : p.amount.toStringAsFixed(2)),
    );
    _graceController = TextEditingController(
      text: (p?.gracePeriodDays ?? 0).toString(),
    );
    _noteController = TextEditingController(text: p?.note ?? '');
    _dueDate = p?.dueDate ?? DateTime.now().add(const Duration(days: 7));
    _priority = p?.priority ?? PaymentPriority.essential;
    _status = p?.status ?? PaymentStatus.upcoming;
    _autopay = p?.autopay ?? false;

    final Set<String> options = {
      'Cash',
      'Bank Transfer',
      'Backup Card',
      ...widget.controller.channels.map((c) => c.name),
      if (p != null && p.paymentChannel.trim().isNotEmpty) p.paymentChannel,
    };
    _channelOptions = options.toList();
    _paymentChannel = p?.paymentChannel ?? _channelOptions.first;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _graceController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null && mounted) {
      setState(() => _dueDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);

    final String title = _titleController.text.trim();
    final double amount = double.parse(
      _amountController.text.trim().replaceAll(',', ''),
    );
    final int graceDays =
        (int.tryParse(_graceController.text.trim()) ?? 0).clamp(0, 180);
    final String note = _noteController.text.trim();

    if (_isEditing) {
      final CriticalPayment updated = widget.existing!.copyWith(
        title: title,
        amount: amount,
        dueDate: _dueDate,
        priority: _priority,
        status: _status,
        autopay: _autopay,
        paymentChannel: _paymentChannel,
        gracePeriodDays: graceDays,
        note: note,
      );
      await widget.controller.updatePayment(updated);
    } else {
      final CriticalPayment created = CriticalPayment(
        id: widget.controller.generateId('pay'),
        title: title,
        amount: amount,
        dueDate: _dueDate,
        priority: _priority,
        status: _status,
        autopay: _autopay,
        paymentChannel: _paymentChannel,
        gracePeriodDays: graceDays,
        note: note,
      );
      await widget.controller.addPayment(created);
    }

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _confirmDelete() async {
    final CriticalPayment? existing = widget.existing;
    if (existing == null || _saving) return;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete critical bill?'),
        content: Text(
          'Remove "${existing.title}" (${widget.controller.formatMoney(existing.amount)}) from your payment schedule?',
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
      await widget.controller.deletePayment(existing.id);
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
                      _isEditing ? 'Edit Critical Bill' : 'Add Critical Bill',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  if (_isEditing)
                    IconButton(
                      tooltip: 'Delete bill',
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
                  labelText: 'Bill title',
                  hintText: 'e.g., Electricity Utility, Medicine Refill',
                  prefixIcon: Icon(Icons.receipt_long_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a title for this bill';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _amountController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText:
                            'Amount (${widget.controller.settings.currencySymbol})',
                        hintText: '0',
                      ),
                      validator: (value) {
                        final String cleaned =
                            (value ?? '').trim().replaceAll(',', '');
                        final double? parsed = double.tryParse(cleaned);
                        if (parsed == null || !parsed.isFinite || parsed < 0) {
                          return 'Invalid amount';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _graceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Grace days',
                        hintText: '0',
                      ),
                      validator: (value) {
                        final int? parsed =
                            int.tryParse((value ?? '').trim());
                        if (parsed == null || parsed < 0 || parsed > 180) {
                          return '0–180 days';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickDueDate,
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text(
                  'Due date: ${DateHelpers.shortDate(_dueDate)}',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<PaymentPriority>(
                      isExpanded: true,
                      initialValue: _priority,
                      decoration: const InputDecoration(labelText: 'Priority'),
                      items: PaymentPriority.values
                          .map(
                            (p) => DropdownMenuItem(
                              value: p,
                              child: Text(p.label),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) setState(() => _priority = value);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<PaymentStatus>(
                      isExpanded: true,
                      initialValue: _status,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: PaymentStatus.values
                          .map(
                            (s) => DropdownMenuItem(
                              value: s,
                              child: Text(s.label),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) setState(() => _status = value);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _paymentChannel,
                decoration: const InputDecoration(
                  labelText: 'Payment channel',
                  prefixIcon: Icon(Icons.account_balance_outlined),
                ),
                items: _channelOptions
                    .map(
                      (name) => DropdownMenuItem(
                        value: name,
                        child: Text(
                          name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _paymentChannel = value);
                },
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Autopay enabled'),
                subtitle: const Text(
                  'Ensure linked account holds buffer during outages',
                ),
                value: _autopay,
                onChanged: (value) => setState(() => _autopay = value),
              ),
              TextFormField(
                controller: _noteController,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'Provider hotline, hardship extension policy, etc.',
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
              ),
              const SizedBox(height: AppConstants.spaceLg),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.check_rounded),
                label: Text(_isEditing ? 'Save Changes' : 'Add Bill'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
