import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/cash_kit_repository.dart';
import 'data/local_storage_service.dart';
import 'state/cash_kit_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final SharedPrefsStorageService storage =
      await SharedPrefsStorageService.create();
  final CashKitController controller =
      CashKitController(CashKitRepository(storage));
  await controller.load();
  runApp(CashKitApp(controller: controller));
}
