import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/services/services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await Services.local();
  runApp(HubApp(services: services));
}
