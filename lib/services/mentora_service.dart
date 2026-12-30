import 'package:material_ui/material_ui.dart';

import '../models/learning_record.dart';
import '../models/tutor.dart';

/// Manages tutor profiles and learner records for the application.
class MentoraService extends ChangeNotifier {
  /// Creates a [MentoraService], seeded with starter tutors unless [initialTutors] is provided.
  MentoraService({List<Tutor>? initialTutors})
      : _tutors = List<Tutor>.from(initialTutors ?? _defaultTutors);

  static const List<Tutor> _defaultTutors = [
    Tutor(
      id: 'tutor-1',
      name: 'Dr. Ananya Rao',
      subject: 'Mathematics',
      description:
          'Guides calculus, linear algebra, and exam problem-solving with step-by-step practice.',
      videoUrl: 'https://www.youtube.com/watch?v=mentora-math-intro',
      experienceYears: 8,
    ),
    Tutor(
      id: 'tutor-2',
      name: 'Prof. Vikram Menon',
      subject: 'Physics',
      description:
          'Focuses on mechanics, electromagnetism, and visual conceptual intuition for STEM learners.',
      videoUrl: 'https://www.youtube.com/watch?v=mentora-physics-intro',
      experienceYears: 6,
    ),
    Tutor(
      id: 'tutor-3',
      name: 'Meera Nair',
      subject: 'Computer Science',
      description:
          'Mentors students in data structures, algorithms, and Flutter mobile app fundamentals.',
      videoUrl: 'https://www.youtube.com/watch?v=mentora-cs-intro',
      experienceYears: 5,
    ),
    Tutor(
      id: 'tutor-4',
      name: 'Daniel Joseph',
      subject: 'English Literature',
      description:
          'Supports academic writing, critical reading, and clear structured essay composition.',
      videoUrl: '',
      experienceYears: 7,
    ),
  ];

  final List<Tutor> _tutors;
  final List<LearningRecord> _records = [];

  /// Unmodifiable list of registered tutors.
  List<Tutor> get tutors => List.unmodifiable(_tutors);

  /// Unmodifiable list of saved learning records.
  List<LearningRecord> get records => List.unmodifiable(_records);

  /// Total number of tutors currently on the board.
  int get totalTutors => _tutors.length;

  /// Distinct subjects covered across registered tutors.
  List<String> get distinctSubjects =>
      _tutors.map((tutor) => tutor.subject).toSet().toList();

  /// Number of tutors that have an intro or lesson video URL configured.
  int get tutorsWithVideoCount =>
      _tutors.where((tutor) => tutor.videoUrl.trim().isNotEmpty).length;

  /// Returns tutors whose name or subject matches [query] (case-insensitive).
  List<Tutor> searchTutors(String query) => filterTutors(query: query);

  /// Filters tutors by optional [subject] and search [query] (case-insensitive).
  List<Tutor> filterTutors({
    String query = '',
    String? subject,
  }) {
    final normalizedQuery = query.trim().toLowerCase();
    final normalizedSubject = subject?.trim().toLowerCase();
    final hasSubjectFilter =
        normalizedSubject != null && normalizedSubject.isNotEmpty;

    if (normalizedQuery.isEmpty && !hasSubjectFilter) {
      return tutors;
    }

    return List.unmodifiable(
      _tutors.where((tutor) {
        final matchesSubject =
            !hasSubjectFilter ||
            tutor.subject.trim().toLowerCase() == normalizedSubject;
        final matchesQuery =
            normalizedQuery.isEmpty ||
            tutor.name.toLowerCase().contains(normalizedQuery) ||
            tutor.subject.toLowerCase().contains(normalizedQuery);
        return matchesSubject && matchesQuery;
      }),
    );
  }

  /// Returns the tutor matching [id], or `null` if not found.
  Tutor? findTutorById(String id) {
    for (final tutor in _tutors) {
      if (tutor.id == id) return tutor;
    }
    return null;
  }

  /// Adds a [tutor] and notifies active listeners.
  void addTutor(Tutor tutor) {
    _tutors.add(tutor);
    notifyListeners();
  }

  /// Replaces an existing tutor matching [updatedTutor.id] and notifies listeners.
  void updateTutor(Tutor updatedTutor) {
    final index = _tutors.indexWhere((tutor) => tutor.id == updatedTutor.id);
    if (index == -1) return;
    _tutors[index] = updatedTutor;
    notifyListeners();
  }

  /// Updates the video URL for the tutor matching [tutorId] and notifies listeners.
  void updateTutorVideoUrl(String tutorId, String videoUrl) {
    final index = _tutors.indexWhere((tutor) => tutor.id == tutorId);
    if (index == -1) return;
    _tutors[index] = _tutors[index].copyWith(videoUrl: videoUrl.trim());
    notifyListeners();
  }

  /// Removes the tutor matching [tutorId] and returns `true` if removed.
  bool deleteTutor(String tutorId) {
    final initialLength = _tutors.length;
    _tutors.removeWhere((tutor) => tutor.id == tutorId);
    final removed = _tutors.length != initialLength;
    if (removed) {
      notifyListeners();
    }
    return removed;
  }

  /// Adds a learning [record] and notifies active listeners.
  void addRecord(LearningRecord record) {
    _records.add(record);
    notifyListeners();
  }
}
