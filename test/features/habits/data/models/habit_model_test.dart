import 'package:claude_code/features/habits/data/models/habit_model.dart';
import 'package:claude_code/features/habits/domain/entities/habit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('entity -> model -> entity keeps every field', () {
    final habit = Habit(
      id: 'id-1',
      name: 'Read',
      createdAt: DateTime(2026, 7, 29, 9),
      completedDates: [DateTime(2026, 7, 28), DateTime(2026, 7, 29)],
    );

    expect(HabitModel.fromEntity(habit).toEntity(), habit);
  });
}
