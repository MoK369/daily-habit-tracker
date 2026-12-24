import 'package:injectable/injectable.dart';

import '../hive/habits_box.dart';
import '../models/habit_model.dart';
import 'habits_local_datasource.dart';

@LazySingleton(as: HabitsLocalDataSource)
class HabitsLocalDataSourceImpl implements HabitsLocalDataSource {
  const HabitsLocalDataSourceImpl(this._habitsBox);

  final HabitsBox _habitsBox;

  @override
  Future<bool> existsByName(String name) async {
    final key = _normalizeName(name);
    return _habitsBox.box.values.any(
      (habit) => _normalizeName(habit.name) == key,
    );
  }

  @override
  Future<void> put(HabitModel habit) async {
    await _habitsBox.box.put(habit.id, habit);
  }

  String _normalizeName(String name) => name.trim().toLowerCase();

  @override
  List<HabitModel> getAll() {
    return _habitsBox.box.values.toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }
}
