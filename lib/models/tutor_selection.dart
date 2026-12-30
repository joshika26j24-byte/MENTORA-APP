/// Represents a saved tutor selection stored for learner decision-making.
class TutorSelection {
  /// Creates an immutable [TutorSelection] record.
  const TutorSelection({
    required this.id,
    required this.tutorId,
    required this.tutorName,
    required this.subject,
    required this.description,
    this.videoUrl = '',
    this.decisionNote = '',
    required this.selectedAt,
  });

  /// Creates a [TutorSelection] from a serialized JSON map.
  factory TutorSelection.fromJson(Map<String, dynamic> json) {
    return TutorSelection(
      id: json['id'] as String? ?? '',
      tutorId: json['tutorId'] as String? ?? '',
      tutorName: json['tutorName'] as String? ?? '',
      subject: json['subject'] as String? ?? '',
      description: json['description'] as String? ?? '',
      videoUrl: json['videoUrl'] as String? ?? '',
      decisionNote: json['decisionNote'] as String? ?? '',
      selectedAt:
          DateTime.tryParse(json['selectedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  /// Unique selection identifier.
  final String id;

  /// Identifier of the selected tutor.
  final String tutorId;

  /// Tutor display name snapshot.
  final String tutorName;

  /// Primary subject snapshot.
  final String subject;

  /// Description snapshot for quick comparison.
  final String description;

  /// Lesson video URL snapshot.
  final String videoUrl;

  /// Learner note explaining why this tutor was shortlisted or chosen.
  final String decisionNote;

  /// Timestamp when the tutor was selected or last updated.
  final DateTime selectedAt;

  /// Serializes this selection to a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tutorId': tutorId,
      'tutorName': tutorName,
      'subject': subject,
      'description': description,
      'videoUrl': videoUrl,
      'decisionNote': decisionNote,
      'selectedAt': selectedAt.toIso8601String(),
    };
  }

  /// Returns a copy of this selection with updated fields.
  TutorSelection copyWith({
    String? id,
    String? tutorId,
    String? tutorName,
    String? subject,
    String? description,
    String? videoUrl,
    String? decisionNote,
    DateTime? selectedAt,
  }) {
    return TutorSelection(
      id: id ?? this.id,
      tutorId: tutorId ?? this.tutorId,
      tutorName: tutorName ?? this.tutorName,
      subject: subject ?? this.subject,
      description: description ?? this.description,
      videoUrl: videoUrl ?? this.videoUrl,
      decisionNote: decisionNote ?? this.decisionNote,
      selectedAt: selectedAt ?? this.selectedAt,
    );
  }
}
