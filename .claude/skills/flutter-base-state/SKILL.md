---
name: flutter-base-state
description: Sets up a generic, immutable BaseState<T> (status initial/loading/success/failure, data, AppFailure failure) in a Flutter project that uses flutter_bloc and Equatable, with a freezed-style typed copyWith that keeps omitted arguments and clears fields passed as null, without the freezed package. A cubit state then holds one BaseState field per action (load, save, delete) or one shared field, so statuses don't overwrite each other and BlocSelector rebuilds only the affected section. Use this skill whenever the user wants a base state, a generic loading/success/failure state, a Resource/AsyncValue/Status wrapper for cubit state, wants to stop repeating XLoading/XLoaded/XError classes, wants per-action status in one cubit, needs a copyWith that can set a field to null, or wants to reuse this state setup in another project. Use it even when the user doesn't name BaseState.
model: claude-sonnet-5
---

# Flutter BaseState

Most cubit actions go initial → loading → success (with data) or failure (with an `AppFailure`). `BaseState<T>` holds that once, so you don't write `XLoading` / `XLoaded` / `XError` classes per cubit. The cubit's state class holds one `BaseState` field per action, or one field shared by several actions.

```dart
final class HabitsState extends Equatable {
  const HabitsState({this.load = const BaseState(), this.delete = const BaseState()});

  final BaseState<List<Habit>> load;   // the list section selects this
  final BaseState<void> delete;        // a delete spinner selects this

  HabitsState copyWith({BaseState<List<Habit>>? load, BaseState<void>? delete}) =>
      HabitsState(load: load ?? this.load, delete: delete ?? this.delete);

  @override
  List<Object?> get props => [load, delete];
}
```

For the cubit state class itself (nullable fields, the typed copyWith, getters), see `flutter-base-cubit-usage` → `references/cubit_state.md`.

## Workflow

```
- [ ] 0. Survey the target project
- [ ] 1. Add base_state.dart
- [ ] 2. Add the test
- [ ] 3. Document the rule
- [ ] 4. Verify
```

### 0. Survey the target project

- Get the package name (`name:` in `pubspec.yaml`) for the test imports.
- Check that `equatable` is a dependency. If it isn't, ask the user before adding it, and look up its current docs (the project's docs subagent, or Context7).
- Check whether `AppFailure` exists. If it doesn't, run `dart-error-handling-architecture` first, or ask which failure type to use.
- Pick the target folder. The default is `lib/core/base/presentation/`, next to `BaseCubit` if the project has one.

### 1. Add `base_state.dart`

Copy `references/base_state.dart` into the target folder, then fix the `app_failure.dart` import path.

### 2. Add the test

Copy `references/tests/base_state_test.dart` into the matching `test/` folder. Replace `package:claude_code/` with the target package name. Swap `CacheFailure` for any concrete `AppFailure` subtype the target has.

### 3. Document the rule

Add this to the project's `CLAUDE.md`, and replace any guideline that lists sealed `XInitial` / `XLoading` / `XLoaded` / `XError` states:

> A cubit's state is one immutable `Equatable` class holding a `BaseState<T>` field per action, or one field shared by several actions when that fits the logic better. `BaseState.copyWith` keeps omitted arguments, and passing `null` clears `data` or `failure`. Load failures stay in `BaseState.failure`. Action failures also go through `showError` when the project uses `BaseCubit` UI events.

### 4. Verify

```bash
dart format lib test
flutter analyze
flutter test
```

## Design rules (keep them unless the user asks otherwise)

- **`copyWith` is a getter that returns a typed interface** (`BaseStateCopyWith<T>`). The private implementation overrides `call` with `Object? x = _unset` defaults, which Dart allows because the parameter type is wider. Callers see only typed parameters, so `copyWith(data: 'x')` on a `BaseState<int>` doesn't compile. Never expose `Object?` parameters publicly.
- **The sentinel tells omitted apart from null.** An omitted argument keeps the current value, and an explicit `null` clears `data` or `failure`. Passing `null` for `status` keeps the current status, because a status is always required.
- **No freezed package.** One hand-written class is simpler than adding build_runner output for it.
- **Equality uses `props => [status, data, failure]`.** If `AppFailure` isn't Equatable, each new failure instance counts as a change, so a repeated error still rebuilds the UI. Keep it that way.
- **`initial` is a separate status,** so the UI can tell "never started" (a save button before it's pressed) apart from "done".
- **No helpers beyond the status getters** (`isLoading`, ...). Add transitions such as `toLoading()` only once real cubits repeat the same `copyWith` calls.

## Using it in a cubit

```dart
emit(state.copyWith(load: state.load.copyWith(status: BaseStatus.loading, failure: null)));
// keeps the old data visible during a reload
final response = await _getHabits();
if (isClosed) return;
emit(state.copyWith(load: switch (response) {
  SuccessResponse(:final data) => BaseState(status: BaseStatus.success, data: data),
  ErrorResponse(:final failure) =>
      state.load.copyWith(status: BaseStatus.failure, failure: failure),
}));
```

- **Choose fields deliberately.** Use one field per action when the UI shows their statuses separately. Share a field when the UI treats several actions as one, for example a single busy indicator.
- **Rebuild narrowly** with `BlocSelector<XCubit, XState, BaseState<T>>(selector: (s) => s.load, ...)`.
- If the project uses `BaseCubit` UI events, follow `flutter-base-cubit-usage` for snackbars and navigation after an action.
