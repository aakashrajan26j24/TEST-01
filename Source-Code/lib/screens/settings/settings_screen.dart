import 'package:material_ui/material_ui.dart';

import '../../state/cash_kit_controller.dart';

/// Placeholder settings screen — full UI implemented in Prompt 22.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final CashKitController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Center(
        child: Text(
          'Currency: ${controller.settings.currencyCode}',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }
}
