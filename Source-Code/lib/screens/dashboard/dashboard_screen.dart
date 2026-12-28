import 'package:material_ui/material_ui.dart';

import '../../state/cash_kit_controller.dart';

/// Placeholder home dashboard — full UI implemented in Prompt 12.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    required this.onOpenDisasterMode,
    required this.onNavigateTab,
  });

  final CashKitController controller;
  final VoidCallback onOpenDisasterMode;
  final ValueChanged<int> onNavigateTab;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Readiness Score: ${controller.readinessScore}',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Emergency Reserve: ${controller.formatMoney(controller.totalReserve)}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
