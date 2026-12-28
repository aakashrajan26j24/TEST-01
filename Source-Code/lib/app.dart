import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'screens/shell/home_shell.dart';
import 'state/cash_kit_controller.dart';

/// Root widget wiring Material 3 light/dark themes and [CashKitController].
class CashKitApp extends StatelessWidget {
  const CashKitApp({super.key, required this.controller});

  final CashKitController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: controller.settings.themeMode,
          home: HomeShell(controller: controller),
        );
      },
    );
  }
}
