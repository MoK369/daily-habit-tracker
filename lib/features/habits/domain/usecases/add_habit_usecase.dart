import 'package:injectable/injectable.dart';

import '../../../../core/base/base_response.dart';
import '../entities/habit.dart';
import '../repositories/habits_repository.dart';

/// Input-format rules (required, max length) are checked by the form's
/// `AppValidators` before this runs; uniqueness is checked by the repository.
@injectable
class AddHabitUseCase {
  const AddHabitUseCase(this._repository);

  final HabitsRepository _repository;

  Future<BaseResponse<Habit>> call(String name) =>
      _repository.addHabit(name.trim());
}
