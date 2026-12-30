import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/learning_record.dart';
import '../models/tutor.dart';
import '../models/tutor_selection.dart';

/// Persists Mentora application data locally using [SharedPreferences].
class MentoraStorage {
  /// Creates a [MentoraStorage] backed by [prefs].
  const MentoraStorage(this._prefs);

  /// Preference key storing serialized tutor profiles.
  static const String tutorsKey = 'mentora_tutors_v1';

  /// Preference key storing serialized saved tutor selections.
  static const String selectionsKey = 'mentora_selections_v1';

  /// Preference key storing serialized learning and decision records.
  static const String recordsKey = 'mentora_records_v1';

  final SharedPreferences _prefs;

  /// Creates and initializes a [MentoraStorage] instance.
  static Future<MentoraStorage> create() async {
    final prefs = await SharedPreferences.getInstance();
    return MentoraStorage(prefs);
  }

  /// Whether any tutor list has been saved previously.
  bool get hasSavedTutors => _prefs.containsKey(tutorsKey);

  /// Loads persisted tutors, returning an empty list if missing or malformed.
  List<Tutor> loadTutors() {
    return readJsonList(tutorsKey).map(Tutor.fromJson).toList();
  }

  /// Persists the provided [tutors] list locally.
  Future<void> saveTutors(List<Tutor> tutors) {
    return writeJsonList(
      tutorsKey,
      tutors.map((tutor) => tutor.toJson()).toList(),
    );
  }

  /// Loads persisted tutor selections.
  List<TutorSelection> loadSelections() {
    return readJsonList(selectionsKey).map(TutorSelection.fromJson).toList();
  }

  /// Persists the provided [selections] list locally.
  Future<void> saveSelections(List<TutorSelection> selections) {
    return writeJsonList(
      selectionsKey,
      selections.map((selection) => selection.toJson()).toList(),
    );
  }

  /// Loads persisted learning and decision records.
  List<LearningRecord> loadRecords() {
    return readJsonList(recordsKey).map(LearningRecord.fromJson).toList();
  }

  /// Persists the provided [records] list locally.
  Future<void> saveRecords(List<LearningRecord> records) {
    return writeJsonList(
      recordsKey,
      records.map((record) => record.toJson()).toList(),
    );
  }

  /// Decodes a stored JSON array under [key], safely returning empty on error.
  List<Map<String, dynamic>> readJsonList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.trim().isEmpty) return const [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  /// Encodes and stores [items] as a JSON array under [key].
  Future<void> writeJsonList(String key, List<Map<String, dynamic>> items) {
    return _prefs.setString(key, jsonEncode(items));
  }
}
