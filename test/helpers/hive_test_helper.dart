import 'dart:io';

import 'package:claude_code/core/database/hive_registrar.g.dart';
import 'package:hive_ce/hive_ce.dart';

/// Points Hive at a fresh temp dir. Call from `setUp`; pair with
/// [tearDownTestHive] in `tearDown`.
Future<Directory> setUpTestHive() async {
  final dir = await Directory.systemTemp.createTemp('hive_test_');
  Hive.init(dir.path);
  if (!Hive.isAdapterRegistered(0)) Hive.registerAdapters();
  return dir;
}

Future<void> tearDownTestHive(Directory dir) async {
  await Hive.deleteFromDisk();
  if (dir.existsSync()) await dir.delete(recursive: true);
}
