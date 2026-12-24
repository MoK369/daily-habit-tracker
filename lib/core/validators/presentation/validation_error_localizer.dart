import '../../l10n/app_localizations.dart';
import '../validation_error.dart';

extension ValidationErrorLocalizer on ValidationError {
  String localized(AppLocalizations l10n, {required String field}) =>
      switch (this) {
        ValidationError.required => l10n.fieldRequired(field),
      };
}
