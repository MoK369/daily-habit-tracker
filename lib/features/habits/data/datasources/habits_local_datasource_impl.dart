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
    final box = await _habitsBox.box();
    return box.values.any((habit) => _normalizeName(habit.name) == key);
  }

  @override
  Future<void> put(HabitModel habit) async {
    final box = await _habitsBox.box();
    await box.put(habit.id, habit);
  }

  String _normalizeName(String name) => name.trim().toLowerCase();
}
