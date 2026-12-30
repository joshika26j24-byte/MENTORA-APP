/// Categorizes entries stored in My Records.
enum RecordType {
  /// A completed tutoring or self-study session log.
  learning('Learning'),

  /// A recorded tutor comparison or decision note.
  decision('Decision');

  const RecordType(this.label);

  /// Human-readable badge label for this record type.
  final String label;

  /// Resolves a [RecordType] from its serialized name, defaulting to [learning].
  static RecordType fromName(String? raw) {
    for (final value in RecordType.values) {
      if (value.name == raw) return value;
    }
    return RecordType.learning;
  }
}

/// Formats a [DateTime] concisely as `YYYY-MM-DD`.
String formatShortDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

/// Represents a mentoring session log or tutor decision record.
class LearningRecord {
  /// Creates an immutable [LearningRecord] instance.
  const LearningRecord({
    required this.id,
    this.type = RecordType.learning,
    this.title = '',
    required this.tutorName,
    required this.subject,
    required this.sessionDate,
    this.durationMinutes = 0,
    this.notes = '',
  });

  /// Creates a [LearningRecord] from a serialized JSON map safely.
  factory LearningRecord.fromJson(Map<String, dynamic> json) {
    final rawMinutes = json['durationMinutes'];
    final parsedMinutes = rawMinutes is num
        ? rawMinutes.toInt()
        : int.tryParse(rawMinutes?.toString() ?? '') ?? 0;

    return LearningRecord(
      id: (json['id']?.toString() ?? '').trim(),
      type: RecordType.fromName(json['type']?.toString()),
      title: (json['title']?.toString() ?? '').trim(),
      tutorName: (json['tutorName']?.toString() ?? '').trim(),
      subject: (json['subject']?.toString() ?? '').trim(),
      sessionDate:
          DateTime.tryParse(json['sessionDate']?.toString() ?? '') ??
          DateTime.now(),
      durationMinutes: parsedMinutes < 0 ? 0 : parsedMinutes,
      notes: (json['notes']?.toString() ?? '').trim(),
    );
  }

  /// Unique identifier for the record.
  final String id;

  /// Category distinguishing learning sessions from decision notes.
  final RecordType type;

  /// Short summary headline for the record.
  final String title;

  /// Name of the tutor associated with this record.
  final String tutorName;

  /// Subject covered by this record.
  final String subject;

  /// Date associated with the session or decision.
  final DateTime sessionDate;

  /// Optional session length in minutes.
  final int durationMinutes;

  /// Detailed study takeaways or decision reasoning.
  final String notes;

  /// Display title falling back to [subject] when [title] is empty.
  String get displayTitle =>
      title.trim().isNotEmpty ? title.trim() : '$subject (${type.label})';

  /// Serializes this record to a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'title': title,
      'tutorName': tutorName,
      'subject': subject,
      'sessionDate': sessionDate.toIso8601String(),
      'durationMinutes': durationMinutes,
      'notes': notes,
    };
  }

  /// Returns a copy of this record with the given fields updated.
  LearningRecord copyWith({
    String? id,
    RecordType? type,
    String? title,
    String? tutorName,
    String? subject,
    DateTime? sessionDate,
    int? durationMinutes,
    String? notes,
  }) {
    return LearningRecord(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      tutorName: tutorName ?? this.tutorName,
      subject: subject ?? this.subject,
      sessionDate: sessionDate ?? this.sessionDate,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      notes: notes ?? this.notes,
    );
  }
}
