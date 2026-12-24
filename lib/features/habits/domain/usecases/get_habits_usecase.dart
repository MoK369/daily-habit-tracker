import 'package:injectable/injectable.dart';

import '../../../../core/base/base_response.dart';
import '../entities/habit.dart';
import '../repositories/habits_repository.dart';

@injectable
class GetHabitsUseCase {
  final HabitsRepository _habitsRepository;
  const GetHabitsUseCase(this._habitsRepository);

  Future<BaseResponse<List<Habit>>> call() {
    return _habitsRepository.getHabits();
  }
}
