import 'package:injectable/injectable.dart';

import '../../../../../core/base/base_response.dart';
import '../../../../../core/base/presentation/base_cubit.dart';
import '../../../../../core/base/presentation/base_state.dart';
import '../../../../../core/base/presentation/base_ui_event.dart';
import '../../../domain/entities/habit.dart';
import '../../../domain/usecases/add_habit_usecase.dart';
import '../../habits_message.dart';
import 'add_habit_intent.dart';
import 'add_habit_state.dart';

@injectable
class AddHabitCubit
    extends BaseCubit<AddHabitState, AddHabitIntent, NoCustomUiEvent> {
  AddHabitCubit(this._addHabit) : super(const AddHabitState());

  final AddHabitUseCase _addHabit;

  @override
  Future<void> onIntent(AddHabitIntent intent) async => switch (intent) {
    SubmitHabit(:final name) => await _submit(name),
    HabitNameChanged() => _clearFieldError(),
  };

  Future<void> _submit(String name) async {
    if (state.save.isLoading) return;
    emit(const AddHabitState(save: BaseState(status: BaseStatus.loading)));
    final response = await _addHabit(name);
    if (isClosed) return;
    _onSubmitResult(response);
  }

  void _onSubmitResult(BaseResponse<Habit> response) {
    switch (response) {
      case SuccessResponse(:final data):
        emit(
          AddHabitState(
            save: BaseState(status: BaseStatus.success, data: data),
          ),
        );
        showSuccess(HabitsMessage.habitAdded);
        navigateBack(result: true);
      case ErrorResponse(:final failure):
        emit(
          AddHabitState(
            save: BaseState(status: BaseStatus.failure, failure: failure),
          ),
        );
        if (state.fieldFailure == null) showError(failure);
    }
  }

  void _clearFieldError() {
    if (state.save.isFailure) emit(const AddHabitState());
  }
}
