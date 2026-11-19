import 'package:equatable/equatable.dart';

class Habit extends Equatable {
  const Habit({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.completedDates,
  });

  final String id;
  final String name;
  final DateTime createdAt;

  /// Date-only values (spec.md §7 Rule 3).
  final List<DateTime> completedDates;

  @override
  List<Object?> get props => [id, name, createdAt, completedDates];
}
