import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../core/errors/app_failure.dart';
import '../../../../../../core/errors/presentation/app_failure_localizer.dart';
import '../../../../../../core/l10n/app_localizations.dart';
import '../../../widgets/habit_name_field.dart';
import '../../cubit/add_habit_cubit.dart';
import '../../cubit/add_habit_intent.dart';
import '../../cubit/add_habit_state.dart';

class AddHabitForm extends StatefulWidget {
  const AddHabitForm({super.key, required this.controller});

  final TextEditingController controller;

  @override
  State<AddHabitForm> createState() => _AddHabitFormState();
}

class _AddHabitFormState extends State<AddHabitForm> {
  final _formKey = GlobalKey<FormState>();

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AddHabitCubit>().onIntent(SubmitHabit(widget.controller.text));
  }

  void _onNameChanged(String _) =>
      context.read<AddHabitCubit>().onIntent(const HabitNameChanged());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteractionIfError,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.addHabitDescription,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 32),
          BlocSelector<AddHabitCubit, AddHabitState, AppFailure?>(
            selector: (state) => state.fieldFailure,
            builder: (context, failure) => HabitNameField(
              controller: widget.controller,
              forceErrorText: failure?.localized(l10n),
              onChanged: _onNameChanged,
              onSubmitted: (_) => _submit(),
            ),
          ),
          const SizedBox(height: 32),
          _SaveButton(label: l10n.saveButton, onPressed: _submit),
        ],
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AddHabitCubit, AddHabitState, bool>(
      selector: (state) => state.save.isLoading,
      builder: (context, isSaving) => FilledButton(
        onPressed: isSaving ? null : onPressed,
        child: isSaving
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(label),
      ),
    );
  }
}
