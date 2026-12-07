import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/base/base_response.dart';
import '../../../../core/base/safe_call_mixin.dart';
import '../../../../core/errors/error_handler.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/habit.dart';
import '../../domain/repositories/habits_repository.dart';
import '../datasources/habits_local_datasource.dart';
import '../models/habit_model.dart';

@Injectable(as: HabitsRepository)
class HabitsRepositoryImpl with SafeCallMixin implements HabitsRepository {
  HabitsRepositoryImpl(this._local, this._uuid, this.errorHandler);

  final HabitsLocalDataSource _local;
  final Uuid _uuid;

  @override
  final ErrorHandler errorHandler;

  @override
  Future<BaseResponse<Habit>> addHabit(String name) => safeCall(() async {
    if (await _local.existsByName(name)) {
      throw const DuplicateNameException();
    }
    final habit = HabitModel(
      id: _uuid.v4(),
      name: name,
      createdAt: DateTime.now(),
      completedDates: [],
    );
    await _local.put(habit);
    return habit.toEntity();
  });
}
