import '../models/habit_model.dart';

abstract interface class HabitsLocalDataSource {
  /// Trimmed, case-insensitive match.
  Future<bool> existsByName(String name);

  Future<void> put(HabitModel habit);
  List<HabitModel> getAll();
}
