/// Represents a mentoring or study record for a learner.
class LearningRecord {
  /// Creates an immutable [LearningRecord] instance.
  const LearningRecord({
    required this.id,
    required this.tutorName,
    required this.subject,
    required this.sessionDate,
    required this.durationMinutes,
    this.notes = '',
  });

  /// Unique identifier for the learning record.
  final String id;

  /// Name of the tutor associated with this record.
  final String tutorName;

  /// Subject covered during the session.
  final String subject;

  /// Date and time of the recorded session.
  final DateTime sessionDate;

  /// Session length in minutes.
  final int durationMinutes;

  /// Optional study notes or takeaways.
  final String notes;

  /// Returns a copy of this record with the given fields updated.
  LearningRecord copyWith({
    String? id,
    String? tutorName,
    String? subject,
    DateTime? sessionDate,
    int? durationMinutes,
    String? notes,
  }) {
    return LearningRecord(
      id: id ?? this.id,
      tutorName: tutorName ?? this.tutorName,
      subject: subject ?? this.subject,
      sessionDate: sessionDate ?? this.sessionDate,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      notes: notes ?? this.notes,
    );
  }
}
