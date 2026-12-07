import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/database_constants.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/validators/app_validators.dart';
import '../../../../core/validators/presentation/validation_error_localizer.dart';

/// The labelled habit name input shared by the add and edit habit screens.
/// It must sit inside a [Form], which runs its validation.
class HabitNameField extends StatelessWidget {
  const HabitNameField({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
    this.forceErrorText,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;

  /// An error from outside the form, such as a duplicate name.
  final String? forceErrorText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return FormField<String>(
      initialValue: controller.text,
      forceErrorText: forceErrorText,
      validator: (value) => AppValidators.required(
        value,
      )?.localized(l10n, field: l10n.habitNameField),
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.habitNameLabel,
            style: theme.textTheme.titleSmall?.copyWith(
              color: field.hasError ? scheme.error : scheme.onSurface,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            onTapOutside: (event) {
              FocusManager.instance.primaryFocus?.unfocus();
            },
            controller: controller,
            onChanged: (value) {
              field.didChange(value);
              onChanged(value);
            },
            onSubmitted: onSubmitted,
            maxLength: DatabaseConstants.habitNameMaxLength,
            maxLengthEnforcement: MaxLengthEnforcement.enforced,
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.sentences,
            style: theme.textTheme.bodyLarge,
            decoration: InputDecoration(
              hintText: l10n.habitNameHint,
              helperText: l10n.habitNameHelper,
              errorText: field.errorText,
              suffixIcon: field.hasError
                  ? Icon(Icons.error_outline, color: scheme.error, size: 20)
                  : null,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 20,
              ),
            ),
          ),
          if (field.hasError) ...[
            const SizedBox(height: 10),
            Text(
              l10n.habitNameRules,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
