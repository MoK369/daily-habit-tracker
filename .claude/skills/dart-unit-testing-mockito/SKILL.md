---
name: dart-unit-testing-mockito
description: Rules and patterns for writing unit tests in this Dart/Flutter project with Mockito-generated mocks (@GenerateNiceMocks, MockSpec, build_runner) and bloc_test for cubits. It covers what to mock per Clean Architecture layer, generating and sharing mocks, stubbing (when/thenReturn/thenAnswer/thenThrow), argument matchers, verification and captures, provideDummy for sealed BaseResponse returns, testing BaseResponse/AppFailure results, blocTest for cubits, test structure and naming, and coverage. Use this skill whenever the user writes, fixes, reviews or migrates a test, asks to "add tests", "mock" something, raise coverage, test a usecase, repository, mapper or cubit, sees MissingDummyValueError or a "thenReturn with a Future" error, or replaces hand-written fakes. Use it even when the user only says "test this" and doesn't mention Mockito.
model: claude-sonnet-5-5
---

# Unit Testing with Mockito

Every test double for a collaborator is a **Mockito-generated mock**. Never write `class FakeX implements X` or `class MockX extends Mock` by hand. Cubits are tested with `bloc_test`'s `blocTest` on a **real** cubit whose usecases are Mockito mocks.

Packages (dev): `mockito` (5.8.x), `bloc_test` (10.x), `build_runner`. Check `pubspec.lock` for exact versions and look up the docs (DocsExplorer) before using an API not covered here.

## 1. What to mock per layer

| System under test                | Mock                                   | Use real                                                     |
|----------------------------------|----------------------------------------|--------------------------------------------------------------|
| Usecase                          | Repository interface                   | Entities, `BaseResponse`, failures                           |
| Repository impl                  | Datasource interface (and other ports) | `ErrorHandler` with the real mappers, `Uuid`, models         |
| Cubit                            | Usecases                               | State, `BaseState`, entities                                 |
| Mapper, entity, model, BaseState | Nothing                                | Everything                                                   |
| Hive datasource                  | Nothing                                | Real Hive via `test/helpers/hive_test_helper.dart`           |

- **Mock only interfaces** (`HabitsRepository`, never `HabitsRepositoryImpl`). The interface-file rule makes this always possible.
- **Never mock data classes** (entities, models, failures, `BaseResponse`, `DateTime`). Construct them.
- **Never mock the class under test**, and don't mock what you don't own when a real object is cheap (`Uuid`, `ErrorHandler`).
- Mockito can't mock static methods, top-level functions, extension methods or constructors. Inject a wrapper interface if a test needs to control one (e.g. a `Clock` for "today"), but only once a real test needs it (YAGNI).

## 2. Generating mocks

Put the annotation on the import of the generated file, in the test file itself:

```dart
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

@GenerateNiceMocks([MockSpec<HabitsRepository>()])
import 'add_habit_usecase_test.mocks.dart';
```

Then run `dart run build_runner build`. `x_test.dart` produces `x_test.mocks.dart` next to it.

- **Use `@GenerateNiceMocks`**, the officially recommended form. Unstubbed calls return a legal default instead of throwing. Don't use the legacy `@GenerateMocks`.
- **Stub what the test depends on and verify what it must call.** Nice mocks don't fail on unexpected calls, so check them with `verify` / `verifyNever` / `verifyNoMoreInteractions`.
- **Shared mocks:** when a second test file needs the same mock, move the `MockSpec` to `test/helpers/mocks.dart` (annotated on `import 'mocks.mocks.dart';`) and import `mocks.mocks.dart`. Until then keep it in the test file.
- `MockSpec` options, only when needed: `as: #MockName` (rename, or a non-generic mock of `Foo<int>`), `onMissingStub: OnMissingStub.throwException` (strict mock for one spec), `unsupportedMembers` / `fallbackGenerators` (members whose return type is a bare type variable).
- `*.mocks.dart` files are generated: never edit them. Regenerate after changing an interface or a `MockSpec`. Commit them like the other generated files.
- Mock classes stay empty. Don't add methods or use the deprecated `mixingIn`.

## 3. Dummy values for sealed and generic returns

A nice mock needs a dummy value for each return type, both for unstubbed calls and while recording `when(...)` / `verify(...)`. Mockito can't invent one for a sealed class, so a method returning `Future<BaseResponse<Habit>>` throws `MissingDummyValueError: BaseResponse<Habit>` until you provide one:

```dart
setUpAll(() {
  provideDummy<BaseResponse<Habit>>(SuccessResponse(habit));
});
```

- One `provideDummy<T>` per concrete `T` (`BaseResponse<Habit>`, `BaseResponse<List<Habit>>`, `BaseResponse<void>` ...).
- Use `provideDummyBuilder<T>((parent, invocation) => ...)` when the value must be built per call.
- The dummy is not a stub. Still stub the result each test relies on.

## 4. Stubbing

```dart
when(repo.getAll()).thenReturn(habits);                         // sync value
when(repo.addHabit(any)).thenAnswer((_) async => SuccessResponse(habit)); // Future
when(repo.watch()).thenAnswer((_) => Stream.value(habits));    // Stream
when(local.put(any)).thenThrow(HiveError('box closed'));       // exception
when(repo.next()).thenReturnInOrder([a, b]);                   // successive calls
when(repo.addHabit(any)).thenAnswer((inv) async =>
    SuccessResponse(habitNamed(inv.positionalArguments.first as String)));
```

- **Never `thenReturn` a `Future` or `Stream`.** Mockito throws `ArgumentError`. Use `thenAnswer`, which also builds a fresh value per call.
- A stub applies to every matching call. The **last matching stub wins**, so a test can override a `setUp` default.
- Stub inside `setUp` (shared defaults) or the test. Never inside a mock class or `tearDown`.

## 5. Argument matchers

- `any`, `argThat(matcher)`, `captureAny`, `captureThat(matcher)`.
- **Named args need the name:** `repo.update(id: anyNamed('id'))`, `captureAnyNamed('id')`. Plain `any` for a named arg is an error.
- Plain values match with `equals`, so `verify(repo.addHabit('Read'))` is fine. Use `argThat(same(x))` for identity.
- Never mix a bare `null` with matchers. Use `argThat(isNull)`.
- Don't chain mock calls inside `when` / `verify` (`when(a.b.c())`). Stub `a.b` to return another mock.

## 6. Verification

```dart
verify(repo.addHabit('Read')).called(1);
verifyNever(repo.addHabit(any));
verifyInOrder([local.existsByName('Read'), local.put(any)]);
verifyNoMoreInteractions(repo);          // after verifying the expected calls
final saved = verify(local.put(captureAny)).captured.single as HabitModel;
await untilCalled(repo.addHabit(any));    // wait for a call made asynchronously
```

- A call is matched by one `verify` only. Capture once and assert on the captured values instead of verifying twice.
- Prefer asserting the **result** over verifying calls. Verify calls when the call itself is the behavior (a write happened, a write was skipped).
- Build fresh mocks in `setUp`, so `reset` / `clearInteractions` are rarely needed.

## 7. Asserting `BaseResponse` and `AppFailure`

```dart
expect(result, isA<SuccessResponse<Habit>>().having((r) => r.data.name, 'name', 'Read'));
expect(result, isA<ErrorResponse<Habit>>()
    .having((r) => r.failure, 'failure', isA<DuplicateNameFailure>()));
```

For several assertions on the data, cast once: `final habit = (result as SuccessResponse<Habit>).data;`. Test failures by **type**, never by `message` or `details`.

Repository error paths: make the mocked datasource `thenThrow` the real library exception (`HiveError`, `DuplicateNameException`) and assert the mapped `AppFailure`. This tests `safeCall` and the mappers together.

## 8. Cubits with `blocTest`

```dart
blocTest<AddHabitCubit, AddHabitState>(
  'emits loading then success when the habit is saved',
  setUp: () => when(addHabit(any)).thenAnswer((_) async => SuccessResponse(habit)),
  build: () => AddHabitCubit(addHabit),
  act: (cubit) => cubit.onIntent(const SubmitHabit('Read')),
  expect: () => [
    isA<AddHabitState>().having((s) => s.save.status, 'status', BaseStatus.loading),
    isA<AddHabitState>().having((s) => s.save.status, 'status', BaseStatus.success),
  ],
  verify: (_) => verify(addHabit('Read')).called(1),
);
```

- Use `seed:` for a starting state, `errors:` only for uncaught errors (there should be none).
- `blocTest` checks **states**. Test UI events (snackbars, navigation) with the `expectLater(cubit.uiEvents, emitsInOrder(...))` pattern in `flutter-base-cubit-usage` §7, started before the action.
- **Don't use `MockCubit`, `whenListen` or `mocktail`.** `bloc_test` pulls in mocktail, but its mocks don't work with Mockito's `when` / `verify`. Widget tests use a real cubit with mocked usecases.

## 9. Test structure

- Mirror `lib/` paths: `lib/features/habits/domain/usecases/add_habit_usecase.dart` → `test/features/habits/domain/usecases/add_habit_usecase_test.dart`.
- `late` mocks and SUT, built fresh in `setUp`. `provideDummy` in `setUpAll`.
- One `group` per public method (or per scenario for a single-method class). Names read as behavior: `'returns DuplicateNameFailure when the name exists'`.
- One behavior per test, laid out Arrange / Act / Assert with a blank line between.
- Deterministic: fixed dates (`DateTime(2026, 1, 15)`), no real time, no randomness in assertions. Don't assert on `DateTime.now()` values.
- Cover edges for business rules: empty, whitespace, the 50 / 51 character boundary, duplicate names (case/whitespace), date normalization across midnight, streak grace day (spec.md §7).
- Test helpers follow the code-quality rules in CLAUDE.md (≤ 20-line functions, DRY). Put helpers used by 2+ files in `test/helpers/`.

## Mistakes to avoid

- Hand-written fakes or `extends Mock` classes instead of generated mocks.
- `@GenerateMocks` instead of `@GenerateNiceMocks`.
- `thenReturn(Future...)` / `thenReturn(Stream...)`.
- `any` for a named argument, or a bare `null` next to matchers.
- Mocking entities, models, `BaseResponse` or the implementation class.
- Missing `provideDummy` for a sealed return type (`MissingDummyValueError`).
- Editing `*.mocks.dart` or forgetting to regenerate after an interface change.
- Relying on nice-mock defaults instead of stubbing, so a test passes for the wrong reason.
- Asserting failure `message` text, or verifying the same call twice.
- `MockCubit` / mocktail.

## Verify

```bash
dart run build_runner build        # regenerate *.mocks.dart
flutter analyze
flutter test --coverage            # keep line coverage >= 70% (coverage/lcov.info)
```
