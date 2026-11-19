import 'package:hive_ce/hive_ce.dart';

import '../../features/habits/data/models/habit_model.dart';

part 'hive_adapters.g.dart';

// hive_ce_generator allows only one @GenerateAdapters per package, so every
// feature's Hive model is listed here. Append new specs; never reorder.
@GenerateAdapters([AdapterSpec<HabitModel>()])
class HiveAdapters {}
