import 'dart:io';

import 'package:claude_code/core/constants/database_constants.dart';
import 'package:claude_code/features/habits/data/hive/habits_box.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';

import '../../../../helpers/hive_test_helper.dart';

void main() {
  late Directory dir;
  late HabitsBox habitsBox;

  setUp(() async {
    dir = await setUpTestHive();
    habitsBox = HabitsBox();
  });

  tearDown(() => tearDownTestHive(dir));

  test('opens the habits box', () async {
    expect(Hive.isBoxOpen(DatabaseConstants.habitsBoxName), isFalse);

    final box = await habitsBox.openBox();

    expect(box.isOpen, isTrue);
    expect(box.name, DatabaseConstants.habitsBoxName);
  });

  test('returns the already open box if opened on app start', () async {
    final first = await habitsBox.openBox();
    final second = habitsBox.box;

    expect(identical(first, second), isTrue);
  });

  test('throws StateError if the box wasn\'t opened on app start', () async {
    expect(() => habitsBox.box, throwsStateError);
  });
}
