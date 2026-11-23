import 'package:bloc_test/bloc_test.dart';
import 'package:claude_code/core/base/base_response.dart';
import 'package:claude_code/core/base/presentation/base_state.dart';
import 'package:claude_code/core/base/presentation/base_ui_event.dart';
import 'package:claude_code/core/errors/app_failure.dart';
import 'package:claude_code/features/habits/domain/entities/habit.dart';
import 'package:claude_code/features/habits/domain/usecases/add_habit_usecase.dart';
import 'package:claude_code/features/habits/presentation/add_habit/cubit/add_habit_cubit.dart';
import 'package:claude_code/features/habits/presentation/add_habit/cubit/add_habit_intent.dart';
import 'package:claude_code/features/habits/presentation/add_habit/cubit/add_habit_state.dart';
import 'package:claude_code/features/habits/presentation/habits_message.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

@GenerateNiceMocks([MockSpec<AddHabitUseCase>()])
import 'add_habit_cubit_test.mocks.dart';

void main() {
  late MockAddHabitUseCase addHabit;

  final habit = Habit(
    id: '1',
    name: 'Read',
    createdAt: DateTime(2026),
    completedDates: const [],
  );
  const loading = AddHabitState(save: BaseState(status: BaseStatus.loading));

  AddHabitState failed(AppFailure failure) => AddHabitState(
    save: BaseState(status: BaseStatus.failure, failure: failure),
  );

  setUpAll(() {
    provideDummy<BaseResponse<Habit>>(SuccessResponse(habit));
  });

  setUp(() => addHabit = MockAddHabitUseCase());

  AddHabitCubit build() => AddHabitCubit(addHabit);

  group('submit', () {
    blocTest<AddHabitCubit, AddHabitState>(
      'emits loading then success with the saved habit',
      setUp: () => when(
        addHabit('Read'),
      ).thenAnswer((_) async => SuccessResponse(habit)),
      build: build,
      act: (cubit) => cubit.onIntent(const SubmitHabit('Read')),
      expect: () => [
        loading,
        AddHabitState(
          save: BaseState(status: BaseStatus.success, data: habit),
        ),
      ],
      verify: (_) => verify(addHabit('Read')).called(1),
    );

    test('sends success message then navigates back with true', () async {
      when(addHabit(any)).thenAnswer((_) async => SuccessResponse(habit));
      final cubit = build();
      final events = expectLater(
        cubit.uiEvents,
        emitsInOrder(<Matcher>[
          isA<ShowSuccessMessage>().having(
            (e) => e.message,
            'message',
            HabitsMessage.habitAdded,
          ),
          isA<NavigateBack>().having((e) => e.result, 'result', true),
        ]),
      );
      await cubit.onIntent(const SubmitHabit('Read'));
      await events;
      await cubit.close();
    });

    for (final failure in [
      const ValidationFailure(),
      const DuplicateNameFailure(),
    ]) {
      test('keeps ${failure.runtimeType} inline without a UI event', () async {
        when(addHabit(any)).thenAnswer((_) async => ErrorResponse(failure));
        final cubit = build();
        final events = <BaseUiEvent>[];
        final sub = cubit.uiEvents.listen(events.add);
        await cubit.onIntent(const SubmitHabit(''));
        await pumpEventQueue();
        expect(cubit.state, failed(failure));
        expect(cubit.state.fieldFailure, failure);
        expect(events, isEmpty);
        await sub.cancel();
        await cubit.close();
      });
    }

    test('shows storage failure as an error event', () async {
      const failure = CacheFailure();
      when(addHabit(any)).thenAnswer((_) async => const ErrorResponse(failure));
      final cubit = build();
      final events = expectLater(
        cubit.uiEvents,
        emits(
          isA<ShowErrorMessage>().having((e) => e.failure, 'failure', failure),
        ),
      );
      await cubit.onIntent(const SubmitHabit('Read'));
      await events;
      expect(cubit.state, failed(failure));
      expect(cubit.state.fieldFailure, isNull);
      await cubit.close();
    });

    blocTest<AddHabitCubit, AddHabitState>(
      'ignores submit while a save is in progress',
      build: build,
      seed: () => loading,
      act: (cubit) => cubit.onIntent(const SubmitHabit('Read')),
      expect: () => <AddHabitState>[],
      verify: (_) => verifyNever(addHabit(any)),
    );

    blocTest<AddHabitCubit, AddHabitState>(
      'clears the previous failure when retrying',
      setUp: () =>
          when(addHabit(any)).thenAnswer((_) async => SuccessResponse(habit)),
      build: build,
      seed: () => failed(const ValidationFailure()),
      act: (cubit) => cubit.onIntent(const SubmitHabit('Read')),
      expect: () => [
        loading,
        AddHabitState(
          save: BaseState(status: BaseStatus.success, data: habit),
        ),
      ],
    );
  });

  group('HabitNameChanged', () {
    blocTest<AddHabitCubit, AddHabitState>(
      'resets a failed save to initial',
      build: build,
      seed: () => failed(const ValidationFailure()),
      act: (cubit) => cubit.onIntent(const HabitNameChanged()),
      expect: () => [const AddHabitState()],
    );

    blocTest<AddHabitCubit, AddHabitState>(
      'does nothing when there is no failure',
      build: build,
      act: (cubit) => cubit.onIntent(const HabitNameChanged()),
      expect: () => <AddHabitState>[],
    );
  });
}
