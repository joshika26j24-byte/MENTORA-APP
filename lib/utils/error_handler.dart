import 'package:flutter/foundation.dart';

/// Centralized error handling and safe exception formatting for Mentora.
abstract final class AppErrorHandler {
  static bool _installed = false;

  /// Installs global Flutter framework and platform async error handlers.
  static void installGlobalHandlers() {
    if (_installed) return;
    _installed = true;

    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details);
      debugPrint('Mentora FlutterError: ${details.exceptionAsString()}');
    };

    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      debugPrint('Mentora unhandled platform error: $error');
      return true;
    };
  }

  /// Converts an arbitrary [error] into a concise, user-friendly message.
  static String friendlyMessage(
    Object error, {
    String fallback = 'Something went wrong. Please try again.',
  }) {
    if (error is FormatException) {
      return 'Some saved data could not be read cleanly.';
    }
    final text = error.toString().trim();
    if (text.isEmpty || text == 'Exception') {
      return fallback;
    }
    return fallback;
  }
}
