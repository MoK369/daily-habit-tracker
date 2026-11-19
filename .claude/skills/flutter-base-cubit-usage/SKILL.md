---
name: flutter-base-cubit-usage
description: Shows how to write and review cubits and screens in a Flutter project that uses BaseCubit, UI events (CommonUiEvent, custom sealed XUiEvent), UiMessage enums and UiEventHandlerMixin. It covers choosing between state and a UI event, handling BaseResponse in a cubit, showing snackbars and navigating after an action, adding messages and custom UI events, wiring a screen to the mixin, and testing a cubit's UI events. Use this skill whenever the user writes, changes or reviews a cubit, a cubit state class (Equatable, copyWith, BaseState fields, derived getters), or a screen that shows a snackbar, dialog or navigates after an action, asks whether something belongs in state or in an event, adds a message or a custom UI event, sees a snackbar or navigation firing twice, or tests a cubit. Use it even when the user only says "add a cubit" or "show a message after saving" and doesn't name BaseCubit.
model: claude-sonnet-5
---

# Using BaseCubit and UI Events

Every cubit extends `BaseCubit<State, UiEvent>`. State tells the screen **what to draw**. A UI event tells it **to do something once**: show a snackbar, navigate, open a dialog. The screen draws state with `BlocBuilder` / `BlocSelector`, and handles events through `UiEventHandlerMixin`. To set the architecture up in a new project, use `flutter-base-cubit-ui-events`.

## 1. State or UI event?

| It is...                                                 | Put it in                                                           |
|----------------------------------------------------------|---------------------------------------------------------------------|
| Data to render, loading, empty                           | State                                                               |
| A failure while **loading** the screen's data            | State (`BaseState.failure`), because the screen draws an error view |
| The result of a user **action** (saved, deleted, failed) | UI event: `showSuccess` / `showError`                               |
| Navigation after an action                               | UI event: `navigateTo` / `replaceWith` / `navigateBack`             |
| A dialog, bottom sheet or undo snackbar                  | Custom UI event                                                     |

The test: if a rebuild, rotation or theme change showed it again, would that be wrong? If yes, it's an event. Never store "show snackbar" flags or `navigateTo` fields in state.

## 2. Writing a cubit

```dart
final class AddHabitState extends Equatable {
  const AddHabitState({this.save = const BaseState()});

  final BaseState<void> save;

  AddHabitState copyWith({BaseState<void>? save}) =>
      AddHabitState(save: save ?? this.save);

  @override
  List<Object?> get props => [save];
}

@injectable
class AddHabitCubit extends BaseCubit<AddHabitState, NoCustomUiEvent> {
  AddHabitCubit(this._addHabit) : super(const AddHabitState());

  final AddHabitUseCase _addHabit;

  Future<void> submit(String name) async {
    emit(state.copyWith(save: state.save.copyWith(status: BaseStatus.loading)));
    final response = await _addHabit(name);
    if (isClosed) return;
    switch (response) {
      case SuccessResponse():
        emit(state.copyWith(save: const BaseState(status: BaseStatus.success)));
        showSuccess(HabitsMessage.habitAdded);
        navigateBack(result: true);
      case ErrorResponse(:final failure):
        emit(state.copyWith(save: BaseState(status: BaseStatus.failure, failure: failure)));
        showError(failure);
    }
  }
}
```

Rules:

- **Call usecases only,** never repositories or datasources. Switch on the `BaseResponse` (`SuccessResponse` / `ErrorResponse`). Don't add `try/catch`, because repositories already map exceptions.
- **After every `await`, check `if (isClosed) return;`** before calling `emit`. Calling `emit` after close throws. UI event helpers already ignore a closed cubit.
- **No user text in a cubit:** no `BuildContext`, no `AppLocalizations`, no string literals or lambdas that build text. Send a `UiMessage` enum value or an `AppFailure`.
- **Use `NoCustomUiEvent`** as the second type argument until the screen needs its own events.
- **State holds `BaseState<T>` fields.** Use one field per action (`load`, `save`, `delete`) so their statuses don't overwrite each other and each UI section can `BlocSelector` its own field. Share one field between actions only when the UI treats them as one, for example a single busy spinner. The state class itself is an immutable `Equatable` with its own `copyWith`.
- **`BaseState.copyWith` keeps omitted arguments.** Pass `null` to clear `data` or `failure`, for example `copyWith(status: BaseStatus.loading, failure: null)` keeps the old data visible during a reload.
- **Keep methods at 20 lines or fewer.** Split a long flow into private helpers (`_onSaved`, `_onFailed`).

### Writing the state class

- **Immutable `Equatable`.** The state is one `final class XState extends Equatable` with `final` fields, a `const` constructor with defaults, and `props` listing every field.
- **`BaseState<T>` fields.** Add one per action whose status the UI shows separately (`load`, `save`, `delete`). Share one field when the UI treats several actions as one.
- **Other fields** (filter, selected id) and cheap derived getters (`habits`, `isBusy`) are fine. Business rules stay in the domain.
- **`copyWith`:** use a plain `??` version while every field is non-nullable. Once a nullable field must be clearable, switch to the typed getter + interface + sentinel pattern. Never use `Object?` in the public signature.
- **Never mutate lists held in state.** Always replace them.

Full guide and examples: `references/cubit_state.md`.

## 3. Common helpers

All are `@protected`, so only the cubit calls them.

| Helper                          | Effect on screen                              |
|---------------------------------|-----------------------------------------------|
| `showSuccess(UiMessage)`        | Success-colored snackbar                      |
| `showInfo(UiMessage)`           | Default snackbar                              |
| `showError(AppFailure)`         | Error snackbar with `failure.localized(l10n)` |
| `navigateTo(location, extra:)`  | `context.push`                                |
| `replaceWith(location, extra:)` | `context.go` (replaces the stack)             |
| `navigateBack(result:)`         | `context.pop(result)`, only if it can pop     |
| `emitUiEvent(E)`                | Screen's `onCustomUiEvent`                    |

Build locations with `RoutePaths` (e.g. `RoutePaths.editHabit(id)`). Never hardcode path strings.

## 4. Messages

A message is a key, not text.

1. Add the value to the feature enum in `features/<f>/presentation/<f>_message.dart`:
   `enum HabitsMessage implements UiMessage { habitAdded, habitUpdated, habitDeleted }`
2. Add its case to the UI-only extension in `<f>_message_localizer.dart`. The switch is exhaustive, so the compiler flags a missing case:
   ```dart
   extension HabitsMessageLocalizer on HabitsMessage {
     String localized(AppLocalizations l10n) => switch (this) {
       HabitsMessage.habitAdded => l10n.habitAddedMessage,
       // ...
     };
   }
   ```
3. Add the ARB key with a `@description`, then run `flutter gen-l10n`.
4. The screen overrides `localizeMessage` and calls the extension. If it handles several features' enums, switch on the enum type.

Only `presentation/` widgets import the localizer extension. Never import it in the cubit.

## 5. Custom UI events

Use them when no common event fits, for example an undo snackbar, a confirm dialog or a bottom sheet.

```dart
// features/habits/presentation/cubit/habits_ui_event.dart
sealed class HabitsUiEvent extends BaseUiEvent {
  const HabitsUiEvent();
}

final class ShowUndoDelete extends HabitsUiEvent {
  const ShowUndoDelete(this.habitId);
  final String habitId;
}
```

- **Events carry data only,** such as ids, enums or entities. They never carry widgets, callbacks, `BuildContext` or text.
- **Answers go back through a cubit method.** For a dialog or undo action, the screen calls something like `cubit.undoDelete(event.habitId)`. The event has no completer or callback.
- **Generic effects become common events.** If most screens would need an effect, add it to `CommonUiEvent` instead: a `final class` subclass, a `BaseCubit` helper and a mixin case.

## 6. Writing the screen

```dart
class _HomeScreenState extends State<HomeScreen>
    with UiEventHandlerMixin<HomeScreen, HabitsUiEvent> {
  @override
  BaseCubit<Object?, HabitsUiEvent> get uiEventCubit =>
      context.read<HabitsCubit>();

  @override
  void onCustomUiEvent(HabitsUiEvent event) => switch (event) {
    ShowUndoDelete(:final habitId) => _showUndo(habitId),
  };

  @override
  String localizeMessage(UiMessage message, AppLocalizations l10n) =>
      (message as HabitsMessage).localized(l10n);

  @override
  Widget build(BuildContext context) => BlocBuilder<HabitsCubit, HabitsState>(...);
}
```

- **The screen is a `StatefulWidget`,** since the mixin needs `initState` and `dispose`.
- **Provide the cubit above the screen,** for example with a `BlocProvider` in the route builder, so `context.read` in `initState` finds it.
- **Use `BlocBuilder` / `BlocSelector` for state only.** Don't use `BlocListener` or `BlocConsumer` for effects.
- **Override the mixin hooks only for a one-off.** That covers `showSuccessMessage`, `showErrorMessage`, `showInfoMessage` and `navigateBack`, for example a screen that shows errors in a dialog. Keep colors from the theme.
- **Skip the overrides a screen doesn't need.** With `NoCustomUiEvent` and no messages, override neither `onCustomUiEvent` nor `localizeMessage`.

## 7. Testing

**Cubit:** mock the usecases with Mockito-generated mocks and check states with `blocTest` (see `dart-unit-testing-mockito`). Start listening **before** the action, because the stream is broadcast and drops events sent while nothing listens.

```dart
final events = expectLater(
  cubit.uiEvents,
  emitsInOrder([
    isA<ShowSuccessMessage>().having((e) => e.message, 'message', HabitsMessage.habitAdded),
    isA<NavigateBack>(),
  ]),
);
await cubit.submit('Read');
await events;
expect(cubit.state.save.status, BaseStatus.success); // assert state separately
```

**Screen:** write a widget test with `MaterialApp.router`, the l10n delegates and the app theme. Call the cubit, run `pumpAndSettle`, then look for the snackbar text or the new route. `test/core/base/presentation/` has working examples of both kinds.

## Mistakes to avoid

- Building text in the cubit (string literals, `l10n` lambdas). Send a `UiMessage` or an `AppFailure`.
- A public `copyWith` with `Object?` parameters, or `??` on a nullable field that must be clearable.
- Mutating a list held in state, or leaving a field out of `props`.
- Putting effects in state, such as `isSaved`, `errorMessage` for a snackbar, or `navigateTo`.
- Wrapping a screen in `BlocListener` or `BlocConsumer` for effects the mixin already handles.
- Calling `emit` after an `await` without an `isClosed` check.
- Listening to `uiEvents` in `build`, or subscribing by hand next to the mixin.
- Sending a common effect through a custom event. Use the helper.
- Forgetting the `localizeMessage` or `onCustomUiEvent` override when the cubit sends messages or custom events. They assert in debug.
- Hardcoding colors or route strings in overridden hooks.

## Verify

```bash
flutter analyze
flutter test
```
