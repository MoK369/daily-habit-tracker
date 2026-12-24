import 'package:equatable/equatable.dart';

import '../../../../core/utils/date_time_extension.dart';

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

  int get streak {
    int count = 0;
    final int length = completedDates.length;
    DateTime? lastCheckedDate;
    for (int i = length - 1; i >= 0; i--) {
      // If no date is checked yet, first iteration
      // last date in the list should be today or yesterday
      if (lastCheckedDate == null) {
        final difference = DateTime.now().normalizedToYearMonthDay.difference(
          completedDates[i],
        );
        if (difference != Duration.zero &&
            difference != const Duration(hours: 24)) {
          break;
        }
        count++;
        lastCheckedDate = completedDates[i];
      } else {
        // going a day back before lastCheckedDate should be the current date in the iteration
        if (lastCheckedDate.subtract(const Duration(hours: 24)) !=
            completedDates[i]) {
          break;
        }
        count++;
        lastCheckedDate = completedDates[i];
      }
    }
    return count;
  }

  @override
  List<Object?> get props => [id, name, createdAt, completedDates];
}
