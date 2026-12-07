import 'validation_error.dart';

/// Pure input-format checks used by `Form` fields. Rules that need stored
/// data (such as unique names) belong in the repository instead.
class AppValidators {
  const AppValidators._();

  static ValidationError? required(String? value) =>
      (value == null || value.trim().isEmpty) ? ValidationError.required : null;
}
