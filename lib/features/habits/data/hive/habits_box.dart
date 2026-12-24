import 'package:hive_ce/hive_ce.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/constants/database_constants.dart';
import '../models/habit_model.dart';

@lazySingleton
class HabitsBox {
  Future<Box<HabitModel>> box() => _openOrGet();

  Future<Box<HabitModel>> _openOrGet() async {
    const name = DatabaseConstants.habitsBoxName;
    if (Hive.isBoxOpen(name)) return Hive.box<HabitModel>(name);
    return Hive.openBox<HabitModel>(name);
  }
}
