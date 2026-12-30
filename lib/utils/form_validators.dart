/// Validation helpers for Mentora tutor, URL, and record inputs.
abstract final class FormValidators {
  static final RegExp _hasLetterPattern = RegExp(r'[A-Za-z]');
  static final RegExp _hasWhitespacePattern = RegExp(r'\s');

  /// Validates a generic required text field with a configurable [minLength].
  static String? validateRequired(
    String? value, {
    required String fieldName,
    int minLength = 2,
    int? maxLength,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter $fieldName.';
    }
    final normalizedLabel = _formatFieldLabel(fieldName);
    if (trimmed.length < minLength) {
      return '$normalizedLabel must be at least $minLength characters.';
    }
    if (maxLength != null && trimmed.length > maxLength) {
      return '$normalizedLabel cannot exceed $maxLength characters.';
    }
    return null;
  }

  static String _formatFieldLabel(String fieldName) {
    var label = fieldName.trim();
    if (label.toLowerCase().startsWith('a ')) {
      label = label.substring(2).trim();
    } else if (label.toLowerCase().startsWith('an ')) {
      label = label.substring(3).trim();
    }
    if (label.isEmpty) return 'This field';
    return '${label[0].toUpperCase()}${label.substring(1)}';
  }

  /// Validates a tutor's full display name with user-friendly feedback.
  static String? validateTutorName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter the tutor’s name.';
    }
    if (trimmed.length < 2) {
      return 'Tutor name must be at least 2 characters.';
    }
    if (trimmed.length > 60) {
      return 'Tutor name cannot exceed 60 characters.';
    }
    if (!_hasLetterPattern.hasMatch(trimmed)) {
      return 'Please enter a valid name using letters.';
    }
    return null;
  }

  /// Validates a tutor's subject with clear guidance.
  static String? validateSubject(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter the subject taught.';
    }
    if (trimmed.length < 2) {
      return 'Subject must be at least 2 characters.';
    }
    if (trimmed.length > 50) {
      return 'Subject cannot exceed 50 characters.';
    }
    return null;
  }

  /// Validates a tutor description with helpful length guidance.
  static String? validateDescription(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please provide a brief tutor description.';
    }
    if (trimmed.length < 10) {
      return 'Description should be at least 10 characters long.';
    }
    if (trimmed.length > 400) {
      return 'Description cannot exceed 400 characters.';
    }
    return null;
  }

  /// Parses [value] as an HTTP/HTTPS [Uri] if valid, or returns `null`.
  static Uri? parseValidHttpUri(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty || _hasWhitespacePattern.hasMatch(trimmed)) {
      return null;
    }

    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasAuthority) return null;
    if (uri.scheme != 'http' && uri.scheme != 'https') return null;
    if (uri.host.isEmpty || !uri.host.contains('.')) return null;
    return uri;
  }

  /// Validates an optional or required HTTP/HTTPS video URL with clear errors.
  static String? validateVideoUrl(
    String? value, {
    bool allowEmpty = true,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return allowEmpty ? null : 'Please enter a video URL.';
    }
    if (_hasWhitespacePattern.hasMatch(trimmed)) {
      return 'Video URL cannot contain spaces.';
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
      return 'Video link must start with http:// or https://.';
    }
    if (!uri.hasAuthority || uri.host.isEmpty || !uri.host.contains('.')) {
      return 'Enter a complete web link, like https://youtube.com/...';
    }
    return null;
  }

  /// Validates an optional session duration in whole minutes (`0`–`600`).
  static String? validateOptionalMinutes(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;

    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed < 0 || parsed > 600) {
      return 'Enter minutes as a whole number between 0 and 600.';
    }
    return null;
  }
}
