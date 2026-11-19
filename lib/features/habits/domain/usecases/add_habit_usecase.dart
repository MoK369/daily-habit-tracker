import 'package:injectable/injectable.dart';

import '../../../../core/base/base_response.dart';
import '../../../../core/constants/database_constants.dart';
import '../../../../core/errors/app_failure.dart';
import '../entities/habit.dart';
import '../repositories/habits_repository.dart';

@injectable
class AddHabitUseCase {
  const AddHabitUseCase(this._repository);

  final HabitsRepository _repository;

  Future<BaseResponse<Habit>> call(String name) async {
    final trimmed = name.trim();
    if (!_isValidName(trimmed)) {
      return const ErrorResponse(ValidationFailure());
    }
    return _repository.addHabit(trimmed);
  }

  bool _isValidName(String name) =>
      name.isNotEmpty && name.length <= DatabaseConstants.habitNameMaxLength;
}
