import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../state/cash_kit_controller.dart';
import '../dashboard/dashboard_screen.dart';
import '../disaster_mode/disaster_mode_screen.dart';
import '../payments/payments_screen.dart';
import '../playbook/playbook_screen.dart';
import '../reserve/reserve_screen.dart';
import '../settings/settings_screen.dart';

/// Persistent 4-tab Material 3 navigation shell for Cash Kit.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.controller});

  final CashKitController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  static const List<String> _titles = [
    AppConstants.appName,
    'Cash Reserve',
    'Critical Bills',
    'Disaster Playbook',
  ];

  void _openDisasterMode() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DisasterModeScreen(controller: widget.controller),
      ),
    );
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(controller: widget.controller),
      ),
    );
  }

  void _selectTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final List<Widget> pages = [
          DashboardScreen(
            controller: widget.controller,
            onOpenDisasterMode: _openDisasterMode,
            onNavigateTab: _selectTab,
          ),
          ReserveScreen(controller: widget.controller),
          PaymentsScreen(controller: widget.controller),
          PlaybookScreen(controller: widget.controller),
        ];

        return Scaffold(
          appBar: AppBar(
            title: Text(_titles[_selectedIndex]),
            actions: [
              IconButton(
                tooltip: 'Disaster Mode',
                onPressed: _openDisasterMode,
                icon: const Icon(Icons.emergency_outlined),
              ),
              IconButton(
                tooltip: 'Settings',
                onPressed: _openSettings,
                icon: const Icon(Icons.settings_outlined),
              ),
            ],
          ),
          body: SafeArea(
            child: IndexedStack(
              index: _selectedIndex,
              children: pages,
            ),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _selectTab,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.shield_outlined),
                selectedIcon: Icon(Icons.shield),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.account_balance_wallet_outlined),
                selectedIcon: Icon(Icons.account_balance_wallet),
                label: 'Cash',
              ),
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long),
                label: 'Bills',
              ),
              NavigationDestination(
                icon: Icon(Icons.checklist_outlined),
                selectedIcon: Icon(Icons.checklist),
                label: 'Playbook',
              ),
            ],
          ),
        );
      },
    );
  }
}
