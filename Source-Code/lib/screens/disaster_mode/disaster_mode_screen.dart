import 'package:material_ui/material_ui.dart';

import '../../state/cash_kit_controller.dart';

/// Placeholder disaster mode quick-card — full UI implemented in Prompt 21.
class DisasterModeScreen extends StatelessWidget {
  const DisasterModeScreen({super.key, required this.controller});

  final CashKitController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Disaster Mode')),
      body: Center(
        child: Text(
          'Offline Cash: ${controller.formatMoney(controller.offlineReadyReserve)}',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
    );
  }
}
