import 'package:claude_code/core/l10n/app_localizations_en.dart';
import 'package:claude_code/core/validators/presentation/validation_error_localizer.dart';
import 'package:claude_code/core/validators/validation_error.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final l10n = AppLocalizationsEn();

  test('required names the field', () {
    expect(
      ValidationError.required.localized(l10n, field: l10n.habitNameField),
      'Habit name is required.',
    );
  });
}
