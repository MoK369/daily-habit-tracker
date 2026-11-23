# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## General Rules
Keep your replies concise, simple and short. Focus on conveying the key information. No unnecessary fluff, no long code snippets.

## Code quality rules

- **Function size**: no function or method body longer than 20 lines (the signature and closing brace don't count). Split long logic into well-named private helpers. This applies to non-widget code only. Widget code (`build` methods, widget classes) follows the `flutter-widget-best-practices` skill instead: a widget class is at most 200 lines and a widget file at most 300 lines. Generated files (`*.g.dart`, `*.config.dart`, generated l10n) are exempt.
- **Comments**: write a comment only when the code alone would be ambiguous, such as a non-obvious *why*, a workaround, or a business rule reference (e.g. `spec.md §7 Rule 4`). Don't restate what the code does. Make unclear code clear by renaming or extracting first. No commented-out code, and no TODOs without context.
- **Design principles**:
  - DRY: keep shared logic in one place (e.g. one date-normalization helper, `safeCall` for exception mapping). Don't copy code between features.
  - YAGNI: build only what `spec.md` requires now. No speculative parameters, abstractions or packages.
  - KISS: use the simplest solution that works. Add an abstraction only once there is a second real use.
  - SoC: one concern per layer, class and file (see Clean Architecture below).
  - SSOT: each fact lives in one place. `spec.md` holds requirements, Figma → `AppColors` holds colors, ARB files hold UI text, and "done today" is derived from `completedDates`, never stored separately. Generated files are regenerated, never edited.
- **SOLID**, applied to functions, classes and modules:
  - Single responsibility: one reason to change per class or function (e.g. one usecase per action).
  - Open/closed: extend by adding classes, not by editing working ones (e.g. a new `ExceptionMapper`).
  - Liskov substitution: subclasses keep the base contract (e.g. every `AppFailure` subtype).
  - Interface segregation: small, focused interfaces. No class depends on methods it doesn't use.
  - Interface files: an interface always lives in its own file, separate from its implementation (`x.dart` holds `abstract interface class X`, `x_impl.dart` holds `class XImpl implements X`). This forces implementations to use `implements`, and consumers import only the interface.
  - Dependency inversion: depend on abstractions (repository interfaces in `domain/`), wired through `get_it`/`injectable`.
- **Clean Architecture** (SoC across layers):
  - `domain/`: entities, repository interfaces and usecases. Pure Dart, with no Flutter, Hive or `data/` imports.
  - `data/`: models, datasources and repository implementations. It maps models to entities and is the only layer that catches exceptions (`safeCall`).
  - `presentation/`: cubits, screens and widgets. Cubits call usecases only, never datasources or repositories directly. No business rules in widgets, except input-format validation through `Form` + `AppValidators` (`lib/core/validators/`), which returns `ValidationError` enums that are localized in the UI.
  - Dependencies point inward only: presentation → domain ← data.

## Testing

- Keep unit-test line coverage at **70% or higher**, measured with `flutter test --coverage` (`coverage/lcov.info`). Generated files don't count.
- Not every function needs a test. Cover the important ones first: usecases, business rules (streaks, date normalization, unique names, validation), repositories, mappers and cubits.
- New feature code ships with tests for its important logic, so coverage never drops below 70%.
- Mock collaborators only with Mockito-generated mocks (`@GenerateNiceMocks`, then `dart run build_runner build`), never hand-written fakes. Test cubits with `blocTest` on a real cubit. Follow the `dart-unit-testing-mockito` skill.

## Third-party packages and documentation

- Before writing, changing or debugging code that uses a third-party package, SDK, tool or API (pub.dev packages, Flutter/Dart SDK APIs, build_runner, Figma, etc.), look up its official, current documentation. Don't rely on memory.
- Use the `DocsExplorer` subagent for these lookups. Give it the package name and the version from `pubspec.yaml` / `pubspec.lock`, and ask for the specific API or setup you need.
- This applies to adding a package, upgrading one, and fixing errors that come from one.
- If the docs differ from the patterns in this file or `spec.md`, follow the docs and tell the user about the mismatch.

## Project Status

The app shell is in place: `main.dart`, dependency injection, theme and locale managers, the error-handling core, and the light/dark theme built from the Figma palette. The habits feature is not built yet. The only tests so far are the theme tests in `test/core/theme/`. The actual app to build is fully specified in `spec.md` — **read `spec.md` before writing any feature code**, it is the source of truth for requirements, architecture, and business rules.

### What's being built

A "Daily Habit Tracker" MVP: users create habits, mark daily completion, and see streaks. Offline-first, no auth/cloud sync/social features (see `spec.md` §1 for full non-goals).

## Commands

```bash
flutter pub get                 # install dependencies after editing pubspec.yaml
dart run build_runner build     # regenerate DI config and *.mocks.dart after changing injectable classes, interfaces or MockSpecs
flutter gen-l10n                # regenerate AppLocalizations after changing ARB files
flutter run                     # run on a connected device/emulator
flutter analyze                 # static analysis (uses analysis_options.yaml / flutter_lints)
flutter test                    # run all tests
flutter test --coverage         # run tests and write coverage/lcov.info
flutter test test/widget_test.dart          # run a single test file
flutter test --plain-name "test name"       # run a single test by name
flutter build apk / ios / linux / web       # platform builds
```

There is no CI config or build script beyond the standard Flutter toolchain. `analysis_options.yaml` includes `package:flutter_lints/flutter.yaml` and enables `avoid_catching_errors`.

## Architecture (per `spec.md`)

The app must follow **Clean Architecture** with this `lib/` layout:

```
lib/
├── core/
│   ├── base/                  # BaseResponse, SafeCallMixin (repository wrappers)
│   ├── constants/
│   ├── di/                    # get_it + injectable setup, ErrorHandlerModule
│   ├── errors/                # AppFailure, AppException, ErrorHandler, ExceptionMapper
│   │   ├── mappers/           # one ExceptionMapper per data source
│   │   └── presentation/      # AppFailure -> localized text (UI only)
│   ├── l10n/                  # ARB files, generated AppLocalizations
│   ├── secure_storage/
│   ├── theme/
│   └── route/
└── features/
    └── habits/
        ├── data/               # models, Hive datasources, repository implementations
        ├── domain/             # entities, repository interfaces, usecases
        └── presentation/       # one dir per screen (home/, add_habit/, edit_habit/), each with cubit/ + view/; shared widgets/
└── main.dart
```

Key decisions baked into the spec — don't deviate without checking with the user:

- **State management**: `flutter_bloc` Cubit, not raw Bloc. One cubit per screen (`HomeCubit`, `AddHabitCubit`, `EditHabitCubit`), in that screen's `cubit/` directory next to its `view/`. A cubit's state is one immutable Equatable class that holds a `BaseState<T>` field (`lib/core/base/presentation/base_state.dart`: `status` initial/loading/success/failure, `data`, `failure`) for each action, or one field shared by several actions when that fits the logic better. This lets `BlocSelector` rebuild only the section that depends on that field. `BaseState.copyWith` keeps any argument you omit and clears `data`/`failure` when you pass `null`. For the state's own copyWith, use the typed getter + sentinel copyWith only when a nullable field must be clearable (see the `flutter-base-cubit-usage` skill). Use `provider` for simple view models / global app-level state (theme, locale) — Cubit stays for feature state.
- **MVI**: every cubit extends `BaseCubit<State, Intent, UiEvent>` (`lib/core/base/presentation/`). The view triggers every action by sending a `sealed class XIntent` (in `x_intent.dart`, named after the user action, data only) to `onIntent`, the cubit's only public method. Everything else in the cubit is private. `onIntent` is an exhaustive switch calling one private handler per intent. Handlers stay flat: extract a further private helper only when a handler would exceed the 20-line limit.
- **Cubit base and UI events**: State is for rebuilds only; one-shot effects (snackbars, navigation) go through the UiEvent stream via `showSuccess`/`showError`/`navigateTo`/... or `emitUiEvent` for screen-specific events. Cubits never build user text: success/info messages are `UiMessage` enum values (`enum XMessage implements UiMessage`), localized only in the UI by a feature extension (`message.localized(l10n)`) used from the screen's `localizeMessage` override. Screens consume them with `UiEventHandlerMixin` (subscribes in `initState`), not `BlocListener`/`BlocConsumer`. Screen-specific events are a `sealed class XUiEvent extends BaseUiEvent` handled in `onCustomUiEvent`; use `NoCustomUiEvent` when there are none. Load failures stay in state (`BaseState.failure` with status `failure`); action failures use `showError`.
- **Persistence**: Hive CE (via `hive_ce_flutter`), fully offline — no backend. `flutter_secure_storage` handles app settings (theme, language — backs `ThemeManager`/`LocaleManager`) and is reserved for future sensitive data (e.g. a PIN/passcode lock), kept separate from Hive's habit data.
- **Dependency injection**: `get_it` + `injectable` (code-generated registration).
- **Localization**: Flutter's official `gen-l10n` (ARB files in `lib/core/l10n/`, `l10n.yaml` config, generated `AppLocalizations`) — no third-party i18n package.
- **Navigation**: `go_router`, declarative named routes (`/`, `/habit/add`, `/habit/:id/edit`), push/pop only.
- **Habit entity fields**: `id` (uuid), `name`, `createdAt`, `completedDates` (list of normalized dates).
- **List item interactions**: tap checkbox toggles completion; swipe (via `flutter_slidable`) reveals Edit/Delete actions.

## Error handling

The architecture is set up. Skills in `.claude/skills/` describe how to use and extend it: `dart-error-handling-architecture` (setup in a new project), `dart-error-handling-add-data-source` (new data source or library upgrade), and `dart-safecall-repository-usage` (writing repository methods, and when not to use `safeCall`).

- Only repository implementations catch exceptions, through `safeCall` (returns `BaseResponse<T>`) or `safeCallOrNull` (returns `T?`, for fixed nullable signatures). Datasources and cubits don't add try/catch, so all mapping stays in one place.
- Every public repository method returns `BaseResponse<T>`, or a `Stream` of them, unless a documented exception applies.
- `AppFailure` is the only error type the domain and presentation layers see. Name its subclasses for what the user experiences (`CacheFailure`, not `HiveFailure`).
- Mappers implement `ExceptionMapper`, use `canHandle(Object)`, and must be mutually exclusive, so registration order never matters.
- Never catch an `Error` to hide a bug. Mappers may use narrow type tests (`exception is HiveError`), because Hive uses `Error` for recoverable conditions. Don't write `on Error` catch clauses.
- `details` is for logs only. `message` is only for text that is already user-safe, such as a backend-provided message.
- UI text comes from `failure.localized(l10n)` in `lib/core/errors/presentation/`. Nothing outside `presentation/` imports it.
- A new failure type needs a localizer case and an ARB key. The exhaustive switch in the localizer enforces this.

## Dependency injection and localization rules

- `@InjectableInit` keeps `allowMultipleRegistrations: true`, because mappers are registered `as: ExceptionMapper`.
- `ErrorHandler` is built only in `lib/core/di/error_handler_module.dart`, as a `@lazySingleton`. Don't change it to `@singleton`: that runs before the mappers are registered and yields an empty list.
- New mappers use `@Injectable(as: ExceptionMapper)`. Don't build an `ErrorHandler` by hand elsewhere.
- Regenerate instead of editing. Run `dart run build_runner build` for `*.config.dart`, and `flutter gen-l10n` after ARB changes. Never hand-edit generated files.

## Theme and colors

The palette comes from the Figma "Color Palette" frame. It lives in three files in `lib/core/theme/`: `app_colors.dart` (raw hex values), `app_theme_colors.dart` (`AppThemeColors` extension) and `app_theme.dart` (builds light and dark).

- Widgets never use `AppColors`, `Color(0x...)` or `Colors.*` (except `Colors.transparent`). Read colors from `Theme.of(context).colorScheme` or `context.appColors`, so light and dark both work. Only `lib/core/theme/` imports `app_colors.dart`.
- Don't branch on brightness in widgets (`Theme.of(context).brightness == ...`). If a color differs between modes, it belongs in the theme.
- Which role to use:
  - background → `surface`
  - main text → `onSurface`
  - secondary text → `onSurfaceVariant`
  - borders and unchecked checkbox → `outline`
  - primary blue → `primary`
  - FAB and progress card → `primaryContainer`
  - error and delete → `error` / `errorContainer`
  - completed state → `appColors.success` / `successContainer`
  - habit card → `appColors.habitSurface`
  - progress bar track → `appColors.progressTrack`
- Style components through the component themes in `AppTheme._build` (card, checkbox, FAB, input, dialog, progress), not per widget. Override in a widget only for a one-off.
- Text uses `Theme.of(context).textTheme` styles. Don't hardcode font sizes or text colors.
- A new design color needs:
  - a light and a dark constant in `AppColors`
  - a `ColorScheme` role in `_build` if one fits; otherwise a new `AppThemeColors` field, added to `light`, `dark`, `copyWith` and `lerp`
  - an assertion in `test/core/theme/app_theme_test.dart`
- Figma is the source of truth for colors. Change a hex value there first, then copy it to `AppColors`. Don't invent shades in code.
- Theme mode changes go only through `ThemeManager` (`setThemeMode` / `toggleTheme`), which saves the choice.

## Business rules that affect implementation

- Habit names must be unique.
- One completion record per calendar day — normalize timestamps to date-only before storing/comparing (see spec.md §7 Rule 3).
- Current streak counts backward, stopping at the first missed day; if today isn't completed yet, counting starts from yesterday (grace day, spec.md §7 Rule 4).
- Nothing resets at midnight. "Done today" is derived from `completedDates`. The home screen reloads on app resume and at local midnight when the date changed (spec.md §7 Rule 5).
- Name validation: required (`AppValidators` in the form), ≤ 50 characters (`maxLength` enforcement). Usecases don't validate input format. Uniqueness is checked by the repository.

Full functional requirements, UI mockups, and the suggested build order are in `spec.md` §2–§13 — consult it directly rather than re-deriving requirements from scratch.
