sealed class AddHabitIntent {
  const AddHabitIntent();
}

final class SubmitHabit extends AddHabitIntent {
  const SubmitHabit(this.name);

  final String name;
}

/// Sent on every keystroke so a stale inline name error disappears.
final class HabitNameChanged extends AddHabitIntent {
  const HabitNameChanged();
}
