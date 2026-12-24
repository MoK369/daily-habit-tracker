import 'dart:async';

import 'package:hive_ce/hive_ce.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/constants/database_constants.dart';
import '../models/habit_model.dart';

@lazySingleton
class HabitsBox {
  Future<Box<HabitModel>> openBox() => _open();

  Box<HabitModel> get box => _get();

  Future<Box<HabitModel>> _open() async {
    const name = DatabaseConstants.habitsBoxName;
    return Hive.openBox<HabitModel>(name);
  }

  Box<HabitModel> _get() {
    const name = DatabaseConstants.habitsBoxName;
    if (Hive.isBoxOpen(name)) {
      return Hive.box<HabitModel>(name);
    }
    throw StateError("HabitModel Box isn't opened yet");
  }
}
