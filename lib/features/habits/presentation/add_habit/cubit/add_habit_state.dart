import 'package:equatable/equatable.dart';

import '../../../../../core/base/presentation/base_state.dart';
import '../../../../../core/errors/app_failure.dart';
import '../../../domain/entities/habit.dart';

final class AddHabitState extends Equatable {
  const AddHabitState({this.save = const BaseState()});

  final BaseState<Habit> save;

  /// Failures shown inline under the name field instead of a snackbar.
  AppFailure? get fieldFailure => switch (save.failure) {
    final ValidationFailure f => f,
    final DuplicateNameFailure f => f,
    _ => null,
  };

  AddHabitState copyWith({BaseState<Habit>? save}) =>
      AddHabitState(save: save ?? this.save);

  @override
  List<Object?> get props => [save];
}
