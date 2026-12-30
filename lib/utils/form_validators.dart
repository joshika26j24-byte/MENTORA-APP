/// Validation helpers for Mentora tutor inputs.
abstract final class FormValidators {
  /// Validates an optional or editable HTTP/HTTPS video URL.
  static String? validateVideoUrl(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;

    final uri = Uri.tryParse(trimmed);
    final isValidHttp =
        uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
    if (!isValidHttp) {
      return 'Enter a valid http:// or https:// video URL';
    }
    return null;
  }
}
