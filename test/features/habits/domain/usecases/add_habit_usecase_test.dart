import 'package:claude_code/core/base/base_response.dart';
import 'package:claude_code/core/errors/app_failure.dart';
import 'package:claude_code/features/habits/domain/entities/habit.dart';
import 'package:claude_code/features/habits/domain/repositories/habits_repository.dart';
import 'package:claude_code/features/habits/domain/usecases/add_habit_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

@GenerateNiceMocks([MockSpec<HabitsRepository>()])
import 'add_habit_usecase_test.mocks.dart';

void main() {
  late MockHabitsRepository repository;
  late AddHabitUseCase useCase;

  final habit = Habit(
    id: '1',
    name: 'Read',
    createdAt: DateTime(2026),
    completedDates: const [],
  );

  setUpAll(() {
    provideDummy<BaseResponse<Habit>>(SuccessResponse(habit));
  });

  setUp(() {
    repository = MockHabitsRepository();
    useCase = AddHabitUseCase(repository);
  });

  void expectValidationFailure(BaseResponse<Habit> result) {
    expect(
      result,
      isA<ErrorResponse<Habit>>().having(
        (r) => r.failure,
        'failure',
        isA<ValidationFailure>(),
      ),
    );
    verifyNever(repository.addHabit(any));
  }

  group('validation', () {
    test('rejects an empty name', () async {
      expectValidationFailure(await useCase(''));
    });

    test('rejects a whitespace-only name', () async {
      expectValidationFailure(await useCase('   '));
    });

    test('rejects a name longer than 50 characters', () async {
      expectValidationFailure(await useCase('a' * 51));
    });
  });

  group('valid name', () {
    setUp(() {
      when(
        repository.addHabit(any),
      ).thenAnswer((_) async => SuccessResponse(habit));
    });

    test('accepts a 50-character name', () async {
      final result = await useCase('a' * 50);

      expect(result, isA<SuccessResponse<Habit>>());
    });

    test('passes the trimmed name to the repository', () async {
      await useCase('  Read  ');

      verify(repository.addHabit('Read')).called(1);
      verifyNoMoreInteractions(repository);
    });

    test('returns the repository failure unchanged', () async {
      const failure = DuplicateNameFailure();
      when(
        repository.addHabit(any),
      ).thenAnswer((_) async => const ErrorResponse(failure));

      final result = await useCase('Read');

      expect((result as ErrorResponse<Habit>).failure, same(failure));
    });
  });
}
