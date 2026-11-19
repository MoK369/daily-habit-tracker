import '../../domain/entities/habit.dart';

class HabitModel {
  HabitModel({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.completedDates,
  });

  factory HabitModel.fromEntity(Habit habit) => HabitModel(
    id: habit.id,
    name: habit.name,
    createdAt: habit.createdAt,
    completedDates: List.of(habit.completedDates),
  );

  final String id;
  final String name;
  final DateTime createdAt;
  final List<DateTime> completedDates;

  Habit toEntity() => Habit(
    id: id,
    name: name,
    createdAt: createdAt,
    completedDates: List.unmodifiable(completedDates),
  );
}
