# Writing a cubit state class

A cubit's state is **one immutable `Equatable` class**. It holds `BaseState<T>` fields for actions, plus any other fields the feature needs. Set up `BaseState` itself with the `flutter-base-state` skill.

## Shape

- `final class XState extends Equatable`, with every field `final`.
- A `const` constructor with defaults, so the cubit starts from `const XState()`. `BaseState` fields default to `const BaseState()`.
- `props` lists **every** field. A missing field means changes to it never rebuild the UI.
- File: `features/<f>/presentation/cubit/<f>_state.dart`, next to the cubit.

## Choosing BaseState fields

| Situation                                                                                | Fields                                          |
|------------------------------------------------------------------------------------------|-------------------------------------------------|
| The UI shows each action's status on its own (list spinner, save button, delete spinner) | One per action: `load`, `save`, `delete`        |
| The UI treats several actions as one (one busy overlay for toggle and delete)            | One shared field, e.g. `mutation`               |
| The action returns data the screen draws                                                 | `BaseState<List<Habit>>`, read with `load.data` |
| The action returns nothing                                                               | `BaseState<void>`                               |

Name each field after its **action**, not after the data (`load`, not `habits`). Separate fields don't overwrite each other: a failed delete doesn't hide the loaded list.

## Other fields

Feature data that isn't the result of an action goes in plain fields, such as a filter, a selected id or a draft input. For collections:

- **Never mutate a list in place.** Always replace it: `[...habits, newHabit]`.
- **Expose read-only views:** pass lists through `List.unmodifiable` at the cubit boundary when they come from code you don't control.

## copyWith

Pick by the fields:

**1. Every field is non-nullable** (the common case, since `BaseState` fields never are). Use a plain `copyWith` with `??`:

```dart
final class HabitsState extends Equatable {
  const HabitsState({
    this.load = const BaseState(),
    this.mutation = const BaseState(),
    this.filter = HabitFilter.all,
  });

  final BaseState<List<Habit>> load;
  final BaseState<void> mutation; // shared by toggle and delete
  final HabitFilter filter;

  HabitsState copyWith({
    BaseState<List<Habit>>? load,
    BaseState<void>? mutation,
    HabitFilter? filter,
  }) => HabitsState(
    load: load ?? this.load,
    mutation: mutation ?? this.mutation,
    filter: filter ?? this.filter,
  );

  @override
  List<Object?> get props => [load, mutation, filter];
}
```

**2. Any nullable field must be clearable.** With `??`, `copyWith(selectedId: null)` can't clear it, so use the same typed pattern as `BaseState`. The getter returns a typed interface, and the private implementation uses a sentinel. Never put `Object?` in the public signature, because callers would lose compile-time type checks.

```dart
final class HabitsState extends Equatable {
  const HabitsState({this.load = const BaseState(), this.selectedId});

  final BaseState<List<Habit>> load;
  final String? selectedId;

  HabitsStateCopyWith<HabitsState> get copyWith => _HabitsStateCopyWith(this);

  @override
  List<Object?> get props => [load, selectedId];
}

// Generic return type, as freezed's `$Res`: on a non-generic interface,
// `avoid_redundant_argument_values` wrongly flags `copyWith(selectedId: null)`.
abstract interface class HabitsStateCopyWith<R> {
  R call({BaseState<List<Habit>>? load, String? selectedId});
}

const Object _unset = Object();

final class _HabitsStateCopyWith implements HabitsStateCopyWith<HabitsState> {
  const _HabitsStateCopyWith(this._state);

  final HabitsState _state;

  @override
  HabitsState call({Object? load = _unset, Object? selectedId = _unset}) =>
      HabitsState(
        load: load is BaseState<List<Habit>> ? load : _state.load,
        selectedId: identical(selectedId, _unset)
            ? _state.selectedId
            : selectedId as String?,
      );
}
```

- **Non-nullable fields** use `x is T ? x : _state.x`, so an omitted argument or `null` keeps the current value.
- **Nullable fields** use `identical(x, _unset) ? _state.x : x as T?`, so an explicit `null` clears the field.
- **Keep the interface generic over its return type** (`<R>`). Without it, the `avoid_redundant_argument_values` lint flags every `null` you pass to clear a field. `BaseStateCopyWith<T>` is already generic, so it isn't affected.
- Switch from style 1 to style 2 when the first clearable nullable field shows up. Don't add style 2 ahead of time.

## Methods

- **Cheap derived getters are fine.** They keep widgets free of logic, and they work well as `BlocSelector` selectors:
  ```dart
  List<Habit> get habits => load.data ?? const [];
  bool get isBusy => load.isLoading || mutation.isLoading;
  ```
- **Business rules stay in the domain** (entities and usecases), not in state getters. That covers streaks, "done today", validation and date normalization. A getter may call a domain method, such as `habits.where((h) => h.isDoneOn(today))`, but it never reimplements the rule.
- **No `BuildContext`, user text or effects** in state. Messages and navigation are UI events.
- Keep the class at 200 lines or fewer. If it grows past that, the cubit probably does too much, so split the feature.

## Updating from the cubit

```dart
emit(state.copyWith(load: state.load.copyWith(status: BaseStatus.loading, failure: null)));
```

Write the emit inline in the intent handler. Add a private helper (`void _emitLoad(BaseState<List<Habit>> load) => emit(state.copyWith(load: load));`) only when it keeps a handler within the 20-line limit (MVI rule: handlers stay flat). Always build the next state from the current `state`, never from a stale copy held across an `await`.

## Rebuild scoping

Give each UI section a `BlocSelector` on its own field or getter:

```dart
BlocSelector<HomeCubit, HomeState, BaseState<List<Habit>>>(
  selector: (s) => s.load,
  builder: (context, load) => ...,
)
```

## Testing

- **Style 2 `copyWith`:** test that omitted arguments keep their values, passed ones are set, and `null` clears nullable fields.
- **Equality and derived getters:** test them. A plain style 1 `copyWith` needs no dedicated test.
- **Cubit tests** assert fields like `cubit.state.load.status` or `cubit.state.habits`, not the whole object, unless that's simpler.

## Mistakes to avoid

- A field missing from `props`.
- Mutating a list held in state, or exposing a mutable one.
- A public `copyWith` with `Object?` parameters.
- Using `??` for a nullable field that must be clearable.
- Business rules (streaks, validation) in state getters.
- Effect flags in state, such as `isSaved`, `errorMessage` for a snackbar, or `navigateTo`.
- A single `BaseState` reused for unrelated actions whose statuses the UI shows separately.
