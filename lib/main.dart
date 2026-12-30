import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/mentora_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final service = await MentoraService.create();
  runApp(MentoraApp(service: service));
}
