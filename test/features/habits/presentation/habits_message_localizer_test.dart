import 'package:claude_code/core/l10n/app_localizations_en.dart';
import 'package:claude_code/features/habits/presentation/habits_message.dart';
import 'package:claude_code/features/habits/presentation/habits_message_localizer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final l10n = AppLocalizationsEn();

  test('localizes every HabitsMessage', () {
    expect(HabitsMessage.habitAdded.localized(l10n), l10n.habitAddedMessage);
  });
}
