import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/learning_record.dart';
import '../models/tutor.dart';
import '../models/tutor_selection.dart';
import '../utils/error_handler.dart';
import 'mentora_storage.dart';

/// Manages tutor profiles and learner records for the application.
class MentoraService extends ChangeNotifier {
  /// Creates a [MentoraService], seeded with starter tutors unless [initialTutors] is provided.
  MentoraService({
    List<Tutor>? initialTutors,
    this.storage,
    bool initialLoading = false,
    String? initialError,
  }) : _tutors = List<Tutor>.from(initialTutors ?? _defaultTutors),
       _isLoading = initialLoading,
       _errorMessage = initialError;

  /// Creates a [MentoraService] loaded safely from local [MentoraStorage].
  static Future<MentoraService> create({MentoraStorage? storage}) async {
    try {
      final activeStorage = storage ?? await MentoraStorage.create();
      final service = MentoraService(storage: activeStorage);
      await service.loadFromStorage();
      return service;
    } catch (error) {
      return MentoraService(
        initialError: AppErrorHandler.friendlyMessage(
          error,
          fallback:
              'Local storage could not be initialized. Running in temporary session mode.',
        ),
      );
    }
  }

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

  /// Optional persistent storage backend.
  final MentoraStorage? storage;
  final List<Tutor> _tutors;
  final List<TutorSelection> _selections = [];
  final List<LearningRecord> _records = [];
  bool _isLoading;
  String? _errorMessage;

  /// Whether the service is currently loading persisted data.
  bool get isLoading => _isLoading;

  /// Latest user-friendly error message from a storage or service failure, if any.
  String? get errorMessage => _errorMessage;

  /// Clears any active service error message and notifies listeners.
  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  /// Loads persisted tutors and selections from storage safely.
  Future<void> loadFromStorage() async {
    final activeStorage = storage;
    if (activeStorage == null) {
      _errorMessage = null;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      if (activeStorage.hasSavedTutors) {
        _tutors
          ..clear()
          ..addAll(activeStorage.loadTutors());
      } else {
        await activeStorage.saveTutors(_tutors);
      }

      _selections
        ..clear()
        ..addAll(activeStorage.loadSelections());
      _records
        ..clear()
        ..addAll(activeStorage.loadRecords());
    } catch (error) {
      _errorMessage = AppErrorHandler.friendlyMessage(
        error,
        fallback: 'Could not load saved data. Showing available defaults.',
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _runSafePersist(Future<void> Function() action) async {
    try {
      await action();
      if (_errorMessage != null) {
        _errorMessage = null;
        notifyListeners();
      }
    } catch (error) {
      _errorMessage = AppErrorHandler.friendlyMessage(
        error,
        fallback: 'Changes could not be saved to local storage.',
      );
      notifyListeners();
    }
  }

  void _persistTutors() {
    final activeStorage = storage;
    if (activeStorage == null) return;
    unawaited(_runSafePersist(() => activeStorage.saveTutors(_tutors)));
  }

  void _persistSelections() {
    final activeStorage = storage;
    if (activeStorage == null) return;
    unawaited(_runSafePersist(() => activeStorage.saveSelections(_selections)));
  }

  void _persistRecords() {
    final activeStorage = storage;
    if (activeStorage == null) return;
    unawaited(_runSafePersist(() => activeStorage.saveRecords(_records)));
  }

  /// Unmodifiable list of registered tutors.
  List<Tutor> get tutors => List.unmodifiable(_tutors);

  /// Unmodifiable list of saved tutor selections.
  List<TutorSelection> get savedSelections => List.unmodifiable(_selections);

  /// Unmodifiable list of saved learning records.
  List<LearningRecord> get records => List.unmodifiable(_records);

  /// Total number of tutors currently on the board.
  int get totalTutors => _tutors.length;

  /// Distinct non-empty subjects covered across registered tutors (case-insensitive).
  List<String> get distinctSubjects {
    final seen = <String>{};
    final result = <String>[];
    for (final tutor in _tutors) {
      final trimmed = tutor.subject.trim();
      if (trimmed.isEmpty) continue;
      if (seen.add(trimmed.toLowerCase())) {
        result.add(trimmed);
      }
    }
    return result;
  }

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

  /// Adds a [tutor], persists locally, and notifies active listeners.
  void addTutor(Tutor tutor) {
    _tutors.add(tutor);
    _persistTutors();
    notifyListeners();
  }

  /// Replaces an existing tutor matching [updatedTutor.id], persists, and notifies listeners.
  void updateTutor(Tutor updatedTutor) {
    final index = _tutors.indexWhere((tutor) => tutor.id == updatedTutor.id);
    if (index == -1) return;
    _tutors[index] = updatedTutor;
    _syncSelectionSnapshot(updatedTutor);
    _persistTutors();
    notifyListeners();
  }

  /// Updates the video URL for the tutor matching [tutorId], persists, and notifies listeners.
  void updateTutorVideoUrl(String tutorId, String videoUrl) {
    final index = _tutors.indexWhere((tutor) => tutor.id == tutorId);
    if (index == -1) return;
    final updated = _tutors[index].copyWith(videoUrl: videoUrl.trim());
    _tutors[index] = updated;
    _syncSelectionSnapshot(updated);
    _persistTutors();
    notifyListeners();
  }

  void _syncSelectionSnapshot(Tutor tutor) {
    final selectionIndex = _selections.indexWhere(
      (selection) => selection.tutorId == tutor.id,
    );
    if (selectionIndex == -1) return;
    _selections[selectionIndex] = _selections[selectionIndex].copyWith(
      tutorName: tutor.name,
      subject: tutor.subject,
      description: tutor.description,
      videoUrl: tutor.videoUrl,
    );
    _persistSelections();
  }

  /// Returns whether [tutorId] is currently saved in [savedSelections].
  bool isTutorSelected(String tutorId) =>
      _selections.any((selection) => selection.tutorId == tutorId);

  /// Returns the saved selection for [tutorId], or `null` if not saved.
  TutorSelection? selectionForTutor(String tutorId) {
    for (final selection in _selections) {
      if (selection.tutorId == tutorId) return selection;
    }
    return null;
  }

  /// Saves or updates a [TutorSelection] for [tutor] with an optional [decisionNote].
  void saveTutorSelection(Tutor tutor, {String decisionNote = ''}) {
    final trimmedNote = decisionNote.trim();
    final existingIndex = _selections.indexWhere(
      (selection) => selection.tutorId == tutor.id,
    );

    if (existingIndex != -1) {
      _selections[existingIndex] = _selections[existingIndex].copyWith(
        tutorName: tutor.name,
        subject: tutor.subject,
        description: tutor.description,
        videoUrl: tutor.videoUrl,
        decisionNote: trimmedNote,
        selectedAt: DateTime.now(),
      );
    } else {
      _selections.insert(
        0,
        TutorSelection(
          id: 'sel-${DateTime.now().microsecondsSinceEpoch}',
          tutorId: tutor.id,
          tutorName: tutor.name,
          subject: tutor.subject,
          description: tutor.description,
          videoUrl: tutor.videoUrl,
          decisionNote: trimmedNote,
          selectedAt: DateTime.now(),
        ),
      );
    }
    _persistSelections();
    notifyListeners();
  }

  /// Removes a saved selection matching [tutorId] and returns `true` if removed.
  bool removeTutorSelection(String tutorId) {
    final initialLength = _selections.length;
    _selections.removeWhere((selection) => selection.tutorId == tutorId);
    final removed = _selections.length != initialLength;
    if (removed) {
      _persistSelections();
      notifyListeners();
    }
    return removed;
  }

  /// Removes the tutor matching [tutorId], persists, and returns `true` if removed.
  bool deleteTutor(String tutorId) {
    final initialLength = _tutors.length;
    _tutors.removeWhere((tutor) => tutor.id == tutorId);
    final removed = _tutors.length != initialLength;
    if (removed) {
      _persistTutors();
      notifyListeners();
    }
    return removed;
  }

  /// Returns the record matching [recordId], or `null` if not found.
  LearningRecord? findRecordById(String recordId) {
    for (final record in _records) {
      if (record.id == recordId) return record;
    }
    return null;
  }

  /// Adds a learning or decision [record], persists locally, and notifies listeners.
  void addRecord(LearningRecord record) {
    _records.insert(0, record);
    _persistRecords();
    notifyListeners();
  }

  /// Replaces an existing record matching [updatedRecord.id], persists, and notifies listeners.
  void updateRecord(LearningRecord updatedRecord) {
    final index = _records.indexWhere((record) => record.id == updatedRecord.id);
    if (index == -1) return;
    _records[index] = updatedRecord;
    _persistRecords();
    notifyListeners();
  }

  /// Removes the record matching [recordId], persists, and returns `true` if removed.
  bool deleteRecord(String recordId) {
    final initialLength = _records.length;
    _records.removeWhere((record) => record.id == recordId);
    final removed = _records.length != initialLength;
    if (removed) {
      _persistRecords();
      notifyListeners();
    }
    return removed;
  }
}
