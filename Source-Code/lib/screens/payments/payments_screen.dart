import 'package:material_ui/material_ui.dart';

import '../../state/cash_kit_controller.dart';

/// Placeholder payments screen — full UI implemented in Prompts 16-17.
class PaymentsScreen extends StatelessWidget {
  const PaymentsScreen({super.key, required this.controller});

  final CashKitController controller;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'Critical Bills (${controller.payments.length})',
        style: Theme.of(context).textTheme.titleLarge,
      ),
    );
  }
}
