import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/mentora_service.dart';
import 'utils/error_handler.dart';
import 'widgets/error_state_view.dart';

Future<void> main() async {
  await runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      AppErrorHandler.installGlobalHandlers();
      ErrorWidget.builder = buildSafeErrorWidget;

      final service = await MentoraService.create();
      runApp(MentoraApp(service: service));
    },
    (Object error, StackTrace stack) {
      debugPrint('Mentora zoned error: $error');
    },
  );
}
