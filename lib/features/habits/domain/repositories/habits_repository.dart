import '../../../../core/base/base_response.dart';
import '../entities/habit.dart';

abstract interface class HabitsRepository {
  /// Fails with `DuplicateNameFailure` if the name is taken (spec.md §7 Rule 1).
  Future<BaseResponse<Habit>> addHabit(String name);

  Future<BaseResponse<List<Habit>>> getHabits();
}
