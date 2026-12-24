import 'package:claude_code/core/base/base_response.dart';
import 'package:claude_code/core/errors/app_failure.dart';
import 'package:claude_code/core/errors/error_handler.dart';
import 'package:claude_code/core/errors/mappers/app_exception_mapper.dart';
import 'package:claude_code/core/errors/mappers/hive_exception_mapper.dart';
import 'package:claude_code/features/habits/data/datasources/habits_local_datasource.dart';
import 'package:claude_code/features/habits/data/models/habit_model.dart';
import 'package:claude_code/features/habits/data/repositories/habits_repository_impl.dart';
import 'package:claude_code/features/habits/domain/entities/habit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:uuid/uuid.dart';

@GenerateNiceMocks([MockSpec<HabitsLocalDataSource>()])
import 'habits_repository_impl_test.mocks.dart';

void main() {
  late MockHabitsLocalDataSource local;
  late HabitsRepositoryImpl repository;

  setUp(() {
    local = MockHabitsLocalDataSource();
    when(local.existsByName(any)).thenAnswer((_) async => false);
    repository = HabitsRepositoryImpl(
      local,
      const Uuid(),
      ErrorHandler([HiveExceptionMapper(), AppExceptionMapper()]),
    );
  });

  AppFailure failureOf(BaseResponse<Habit> result) =>
      (result as ErrorResponse<Habit>).failure;

  group('addHabit', () {
    test('stores a new habit and returns it', () async {
      final result = await repository.addHabit('Read');

      final habit = (result as SuccessResponse<Habit>).data;
      expect(habit.name, 'Read');
      expect(habit.id, isNotEmpty);
      expect(habit.completedDates, isEmpty);
      final stored =
          verify(local.put(captureAny)).captured.single as HabitModel;
      expect(stored.id, habit.id);
    });

    test('returns DuplicateNameFailure when the name exists', () async {
      when(local.existsByName('Read')).thenAnswer((_) async => true);

      final result = await repository.addHabit('Read');

      expect(failureOf(result), isA<DuplicateNameFailure>());
      verifyNever(local.put(any));
    });

    test('returns CacheFailure when Hive fails', () async {
      when(local.put(any)).thenThrow(HiveError('box closed'));

      final result = await repository.addHabit('Read');

      expect(failureOf(result), isA<CacheFailure>());
    });
  });
}
