import 'package:url_launcher/url_launcher.dart';

import '../utils/form_validators.dart';

/// Function signature for opening a validated [Uri] in an external app.
typedef ExternalUriOpener = Future<bool> Function(Uri uri);

/// Validates and opens external lesson video URLs outside the application.
class ExternalUrlLauncher {
  /// Creates an [ExternalUrlLauncher] using [launchUrl] by default.
  const ExternalUrlLauncher({this.opener});

  /// Optional custom URL opener, primarily for testing.
  final ExternalUriOpener? opener;

  static Future<bool> _defaultOpen(Uri uri) {
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  /// Opens [rawUrl] externally if it is a valid HTTP/HTTPS URL.
  Future<bool> openExternalUrl(String rawUrl) async {
    final uri = FormValidators.parseValidHttpUri(rawUrl);
    if (uri == null) return false;

    try {
      final activeOpener = opener ?? _defaultOpen;
      return await activeOpener(uri);
    } catch (_) {
      return false;
    }
  }
}
