/// Represents a tutor profile managed by Mentora.
class Tutor {
  /// Creates an immutable [Tutor] instance.
  const Tutor({
    required this.id,
    required this.name,
    required this.subject,
    required this.experienceYears,
    required this.hourlyRate,
    this.bio = '',
    this.isAvailable = true,
  });

  /// Unique identifier for the tutor.
  final String id;

  /// Full display name of the tutor.
  final String name;

  /// Primary subject taught by the tutor.
  final String subject;

  /// Years of teaching or mentoring experience.
  final int experienceYears;

  /// Hourly mentoring rate.
  final double hourlyRate;

  /// Short biography or teaching focus.
  final String bio;

  /// Whether the tutor is currently accepting learners.
  final bool isAvailable;

  /// Returns a copy of this tutor with the given fields updated.
  Tutor copyWith({
    String? id,
    String? name,
    String? subject,
    int? experienceYears,
    double? hourlyRate,
    String? bio,
    bool? isAvailable,
  }) {
    return Tutor(
      id: id ?? this.id,
      name: name ?? this.name,
      subject: subject ?? this.subject,
      experienceYears: experienceYears ?? this.experienceYears,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      bio: bio ?? this.bio,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }
}
