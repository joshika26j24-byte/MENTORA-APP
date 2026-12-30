/// Represents a tutor profile managed by Mentora.
class Tutor {
  /// Creates an immutable [Tutor] instance.
  const Tutor({
    required this.id,
    required this.name,
    required this.subject,
    required this.description,
    this.videoUrl = '',
    this.experienceYears = 0,
    this.hourlyRate = 0,
    this.isAvailable = true,
  });

  /// Unique identifier for the tutor.
  final String id;

  /// Full display name of the tutor.
  final String name;

  /// Primary subject taught by the tutor.
  final String subject;

  /// Detailed teaching focus and background description.
  final String description;

  /// Optional intro or lesson video URL for the tutor.
  final String videoUrl;

  /// Years of teaching or mentoring experience.
  final int experienceYears;

  /// Hourly mentoring rate.
  final double hourlyRate;

  /// Whether the tutor is currently accepting learners.
  final bool isAvailable;

  /// Computes up to two uppercase monogram initials from [name].
  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  /// Creates a [Tutor] from a serialized JSON map.
  factory Tutor.fromJson(Map<String, dynamic> json) {
    return Tutor(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      subject: json['subject'] as String? ?? '',
      description: json['description'] as String? ?? '',
      videoUrl: json['videoUrl'] as String? ?? '',
      experienceYears: (json['experienceYears'] as num?)?.toInt() ?? 0,
      hourlyRate: (json['hourlyRate'] as num?)?.toDouble() ?? 0,
      isAvailable: json['isAvailable'] as bool? ?? true,
    );
  }

  /// Serializes this tutor to a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'subject': subject,
      'description': description,
      'videoUrl': videoUrl,
      'experienceYears': experienceYears,
      'hourlyRate': hourlyRate,
      'isAvailable': isAvailable,
    };
  }

  /// Returns a copy of this tutor with the given fields updated.
  Tutor copyWith({
    String? id,
    String? name,
    String? subject,
    String? description,
    String? videoUrl,
    int? experienceYears,
    double? hourlyRate,
    bool? isAvailable,
  }) {
    return Tutor(
      id: id ?? this.id,
      name: name ?? this.name,
      subject: subject ?? this.subject,
      description: description ?? this.description,
      videoUrl: videoUrl ?? this.videoUrl,
      experienceYears: experienceYears ?? this.experienceYears,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }
}
