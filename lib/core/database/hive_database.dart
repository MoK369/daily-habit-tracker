import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../../features/habits/data/hive/habits_box.dart';
import '../di/injection.dart';
import 'hive_registrar.g.dart';

Future<void> initHive() async {
  await Hive.initFlutter();
  Hive.registerAdapters();
}

Future<void> openInstantBoxes() async{
  await getIt.get<HabitsBox>().openBox();
}
