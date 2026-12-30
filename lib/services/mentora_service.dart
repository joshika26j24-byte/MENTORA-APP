import 'package:material_ui/material_ui.dart';

import '../models/learning_record.dart';
import '../models/tutor.dart';

/// Manages tutor profiles and learner records for the application.
class MentoraService extends ChangeNotifier {
  final List<Tutor> _tutors = [];
  final List<LearningRecord> _records = [];

  /// Unmodifiable list of registered tutors.
  List<Tutor> get tutors => List.unmodifiable(_tutors);

  /// Unmodifiable list of saved learning records.
  List<LearningRecord> get records => List.unmodifiable(_records);

  /// Adds a [tutor] and notifies active listeners.
  void addTutor(Tutor tutor) {
    _tutors.add(tutor);
    notifyListeners();
  }

  /// Adds a learning [record] and notifies active listeners.
  void addRecord(LearningRecord record) {
    _records.add(record);
    notifyListeners();
  }
}
