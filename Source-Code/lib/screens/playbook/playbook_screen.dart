import 'package:material_ui/material_ui.dart';

import '../../state/cash_kit_controller.dart';

/// Placeholder playbook screen — full UI implemented in Prompts 18-20.
class PlaybookScreen extends StatelessWidget {
  const PlaybookScreen({super.key, required this.controller});

  final CashKitController controller;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'Playbook Channels (${controller.channels.length})',
        style: Theme.of(context).textTheme.titleLarge,
      ),
    );
  }
}
