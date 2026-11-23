import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/base/presentation/base_cubit.dart';
import '../../../../../core/base/presentation/base_ui_event.dart';
import '../../../../../core/base/presentation/ui_event_handler_mixin.dart';
import '../../../../../core/l10n/app_localizations.dart';
import '../../habits_message.dart';
import '../../habits_message_localizer.dart';
import '../cubit/add_habit_cubit.dart';
import 'widgets/add_habit_form.dart';

class AddHabitScreen extends StatefulWidget {
  const AddHabitScreen({super.key});

  @override
  State<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends State<AddHabitScreen>
    with UiEventHandlerMixin<AddHabitScreen, NoCustomUiEvent> {
  final _nameController = TextEditingController();

  @override
  BaseCubit<Object?, Object?, NoCustomUiEvent> get uiEventCubit =>
      context.read<AddHabitCubit>();

  @override
  String localizeMessage(UiMessage message, AppLocalizations l10n) =>
      (message as HabitsMessage).localized(l10n);

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Text(AppLocalizations.of(context)!.addHabitTitle),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: AddHabitForm(controller: _nameController),
        ),
      ),
    );
  }
}
