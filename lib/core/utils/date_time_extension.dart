extension DateTimeExtension on DateTime {
  DateTime get normalizedToYearMonthDay {
    return DateTime(year, month, day);
  }
}
