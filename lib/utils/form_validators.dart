/// Validation helpers for Mentora tutor inputs.
abstract final class FormValidators {
  /// Validates a required text input with an optional minimum trimmed length.
  static String? validateRequired(
    String? value, {
    required String fieldName,
    int minLength = 2,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return '$fieldName is required';
    }
    if (trimmed.length < minLength) {
      return '$fieldName must be at least $minLength characters';
    }
    return null;
  }

  /// Parses [value] as an HTTP/HTTPS [Uri] if valid, or returns `null`.
  static Uri? parseValidHttpUri(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;

    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasAuthority) return null;
    if (uri.scheme != 'http' && uri.scheme != 'https') return null;
    if (uri.host.isEmpty) return null;
    return uri;
  }

  /// Validates an optional or editable HTTP/HTTPS video URL.
  static String? validateVideoUrl(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;

    if (parseValidHttpUri(trimmed) == null) {
      return 'Enter a valid http:// or https:// video URL';
    }
    return null;
  }
}
