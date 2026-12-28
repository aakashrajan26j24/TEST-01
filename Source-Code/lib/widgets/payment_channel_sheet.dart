import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../models/payment_channel.dart';
import '../state/cash_kit_controller.dart';

/// Modal bottom sheet to add, edit, or delete an offline backup payment channel
/// or trusted financial contact.
class PaymentChannelSheet extends StatefulWidget {
  const PaymentChannelSheet({
    super.key,
    required this.controller,
    this.existing,
  });

  final CashKitController controller;
  final PaymentChannel? existing;

  static Future<void> show(
    BuildContext context, {
    required CashKitController controller,
    PaymentChannel? existing,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => PaymentChannelSheet(
        controller: controller,
        existing: existing,
      ),
    );
  }

  @override
  State<PaymentChannelSheet> createState() => _PaymentChannelSheetState();
}

class _PaymentChannelSheetState extends State<PaymentChannelSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _providerController;
  late final TextEditingController _noteController;

  late ChannelType _type;
  late bool _worksOffline;
  late bool _isPrimary;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final PaymentChannel? c = widget.existing;
    _nameController = TextEditingController(text: c?.name ?? '');
    _providerController =
        TextEditingController(text: c?.providerOrPhone ?? '');
    _noteController = TextEditingController(text: c?.backupNote ?? '');
    _type = c?.type ?? ChannelType.card;
    _worksOffline = c?.worksOffline ?? true;
    _isPrimary = c?.isPrimary ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _providerController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);

    final String name = _nameController.text.trim();
    final String provider = _providerController.text.trim();
    final String note = _noteController.text.trim();

    if (_isEditing) {
      final PaymentChannel updated = widget.existing!.copyWith(
        name: name,
        type: _type,
        providerOrPhone: provider,
        worksOffline: _worksOffline,
        backupNote: note,
        isPrimary: _isPrimary,
      );
      await widget.controller.updateChannel(updated);
    } else {
      final PaymentChannel created = PaymentChannel(
        id: widget.controller.generateId('chn'),
        name: name,
        type: _type,
        providerOrPhone: provider,
        worksOffline: _worksOffline,
        backupNote: note,
        isPrimary: _isPrimary,
      );
      await widget.controller.addChannel(created);
    }

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _confirmDelete() async {
    final PaymentChannel? existing = widget.existing;
    if (existing == null || _saving) return;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete backup channel?'),
        content: Text(
          'Remove "${existing.name}" from your offline emergency playbook?',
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
      await widget.controller.deleteChannel(existing.id);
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
                      _isEditing
                          ? 'Edit Backup Channel'
                          : 'Add Backup Channel',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  if (_isEditing)
                    IconButton(
                      tooltip: 'Delete channel',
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
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Channel name',
                  hintText: 'e.g., Backup Debit Card, Sister Emergency Line',
                  prefixIcon: Icon(Icons.credit_card_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a name for this channel';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<ChannelType>(
                initialValue: _type,
                decoration: const InputDecoration(
                  labelText: 'Channel type',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: ChannelType.values
                    .map(
                      (type) => DropdownMenuItem(
                        value: type,
                        child: Text(type.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _type = value);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _providerController,
                decoration: const InputDecoration(
                  labelText: 'Phone, hotline, or last 4 digits',
                  hintText: 'e.g., 1800-XXX-XXXX or ending 4821 (no full PINs)',
                  prefixIcon: Icon(Icons.contact_phone_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter provider name, phone, or safe identifier';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Works offline'),
                subtitle: const Text('Usable during power or mobile outages'),
                value: _worksOffline,
                onChanged: (value) => setState(() => _worksOffline = value),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Primary backup channel'),
                subtitle: const Text('Highlighted first during an emergency'),
                value: _isPrimary,
                onChanged: (value) => setState(() => _isPrimary = value),
              ),
              TextFormField(
                controller: _noteController,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Backup instructions (optional)',
                  hintText: 'Daily limit, fallback branch, pickup rules, etc.',
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
              ),
              const SizedBox(height: AppConstants.spaceLg),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.check_rounded),
                label: Text(_isEditing ? 'Save Changes' : 'Add Channel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
