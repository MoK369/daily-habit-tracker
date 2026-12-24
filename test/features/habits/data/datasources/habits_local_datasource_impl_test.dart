import 'dart:io';

import 'package:claude_code/features/habits/data/datasources/habits_local_datasource_impl.dart';
import 'package:claude_code/features/habits/data/hive/habits_box.dart';
import 'package:claude_code/features/habits/data/models/habit_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/hive_test_helper.dart';

HabitModel _habit(String id, String name) => HabitModel(
  id: id,
  name: name,
  createdAt: DateTime(2026, 7, 29),
  completedDates: [DateTime(2026, 7, 29)],
);

void main() {
  late Directory dir;
  late HabitsBox habitsBox;
  late HabitsLocalDataSourceImpl dataSource;

  setUp(() async {
    dir = await setUpTestHive();
    habitsBox = HabitsBox();
    await habitsBox.openBox();
    dataSource = HabitsLocalDataSourceImpl(habitsBox);
  });

  tearDown(() => tearDownTestHive(dir));

  test('put stores the habit under its id', () async {
    await dataSource.put(_habit('id-1', 'Read'));

    final stored = habitsBox.box.get('id-1');
    expect(stored?.name, 'Read');
    expect(stored?.completedDates, [DateTime(2026, 7, 29)]);
  });

  test('existsByName is false for an empty box', () async {
    expect(await dataSource.existsByName('Read'), isFalse);
  });

  test('existsByName ignores case and surrounding whitespace', () async {
    await dataSource.put(_habit('id-1', 'Read'));

    expect(await dataSource.existsByName('  rEAD '), isTrue);
    expect(await dataSource.existsByName('Run'), isFalse);
  });
}
