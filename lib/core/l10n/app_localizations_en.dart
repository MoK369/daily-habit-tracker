// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Daily Habit Tracker';

  @override
  String get habitNameRequired => 'Habit name is required.';

  @override
  String get storageFailureMessage => 'Something went wrong. Please try again.';

  @override
  String get duplicateHabitNameMessage =>
      'A habit with this name already exists.';

  @override
  String get unexpectedErrorMessage =>
      'Something unexpected happened. Please try again.';

  @override
  String get habitAddedMessage => 'Habit added.';

  @override
  String get addHabitTitle => 'Add habit';

  @override
  String get addHabitDescription => 'Name the habit you want to build.';

  @override
  String get habitNameLabel => 'Habit Name *';

  @override
  String get habitNameHint => 'Enter habit name';

  @override
  String get habitNameHelper => 'Required · Must be unique';

  @override
  String get habitNameRules => 'Use a unique name, up to 50 characters.';

  @override
  String get saveButton => 'Save';

  @override
  String fieldRequired(String field) {
    return '$field is required.';
  }

  @override
  String get habitNameField => 'Habit name';
}
