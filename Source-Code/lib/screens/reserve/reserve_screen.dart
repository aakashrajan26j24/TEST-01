import 'package:material_ui/material_ui.dart';

import '../../state/cash_kit_controller.dart';

/// Placeholder reserve screen — full UI implemented in Prompts 13-15.
class ReserveScreen extends StatelessWidget {
  const ReserveScreen({super.key, required this.controller});

  final CashKitController controller;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'Cash Reserves (${controller.reserveEntries.length})',
        style: Theme.of(context).textTheme.titleLarge,
      ),
    );
  }
}
