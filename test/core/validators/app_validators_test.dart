import 'package:claude_code/core/validators/app_validators.dart';
import 'package:claude_code/core/validators/validation_error.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppValidators.required', () {
    test('rejects null, empty and whitespace-only input', () {
      for (final value in [null, '', '   ']) {
        expect(AppValidators.required(value), ValidationError.required);
      }
    });

    test('accepts non-blank input', () {
      expect(AppValidators.required(' Read '), isNull);
    });
  });
}
