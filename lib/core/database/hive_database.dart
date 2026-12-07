import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import 'hive_registrar.g.dart';

Future<void> initHive() async {
  await Hive.initFlutter();
  Hive.registerAdapters();
}
