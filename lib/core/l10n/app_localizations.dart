import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// The application title
  ///
  /// In en, this message translates to:
  /// **'Daily Habit Tracker'**
  String get appTitle;

  /// Validation error shown when the habit name field is empty
  ///
  /// In en, this message translates to:
  /// **'Habit name is required.'**
  String get habitNameRequired;

  /// Generic error shown when a local storage operation fails
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get storageFailureMessage;

  /// Validation error shown when the habit name entered already exists
  ///
  /// In en, this message translates to:
  /// **'A habit with this name already exists.'**
  String get duplicateHabitNameMessage;

  /// Fallback error shown when a failure doesn't match a known category
  ///
  /// In en, this message translates to:
  /// **'Something unexpected happened. Please try again.'**
  String get unexpectedErrorMessage;

  /// Snackbar shown after a new habit is saved
  ///
  /// In en, this message translates to:
  /// **'Habit added.'**
  String get habitAddedMessage;

  /// App bar title of the add habit screen
  ///
  /// In en, this message translates to:
  /// **'Add habit'**
  String get addHabitTitle;

  /// Intro text on the add habit screen
  ///
  /// In en, this message translates to:
  /// **'Name the habit you want to build.'**
  String get addHabitDescription;

  /// Label above the habit name field; * marks it required
  ///
  /// In en, this message translates to:
  /// **'Habit Name *'**
  String get habitNameLabel;

  /// Placeholder in the empty habit name field
  ///
  /// In en, this message translates to:
  /// **'Enter habit name'**
  String get habitNameHint;

  /// Helper text under the habit name field
  ///
  /// In en, this message translates to:
  /// **'Required · Must be unique'**
  String get habitNameHelper;

  /// Rules shown under the habit name field when it has an error
  ///
  /// In en, this message translates to:
  /// **'Use a unique name, up to 50 characters.'**
  String get habitNameRules;

  /// Label of the button that saves a habit
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveButton;

  /// Validation error shown when a required field is empty
  ///
  /// In en, this message translates to:
  /// **'{field} is required.'**
  String fieldRequired(String field);

  /// Name of the habit name field, used inside validation messages
  ///
  /// In en, this message translates to:
  /// **'Habit name'**
  String get habitNameField;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
