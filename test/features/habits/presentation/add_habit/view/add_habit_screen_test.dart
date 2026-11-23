import 'dart:async';

import 'package:claude_code/core/base/base_response.dart';
import 'package:claude_code/core/errors/app_failure.dart';
import 'package:claude_code/core/l10n/app_localizations.dart';
import 'package:claude_code/core/l10n/app_localizations_en.dart';
import 'package:claude_code/core/theme/app_theme.dart';
import 'package:claude_code/features/habits/domain/entities/habit.dart';
import 'package:claude_code/features/habits/presentation/add_habit/cubit/add_habit_cubit.dart';
import 'package:claude_code/features/habits/presentation/add_habit/view/add_habit_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/mockito.dart';

import '../cubit/add_habit_cubit_test.mocks.dart';

void main() {
  late MockAddHabitUseCase addHabit;
  final l10n = AppLocalizationsEn();
  final habit = Habit(
    id: '1',
    name: 'Read',
    createdAt: DateTime(2026),
    completedDates: const [],
  );

  setUpAll(() {
    provideDummy<BaseResponse<Habit>>(SuccessResponse(habit));
  });

  setUp(() => addHabit = MockAddHabitUseCase());

  Future<void> pumpScreen(WidgetTester tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('home')),
        ),
        GoRoute(
          path: '/add',
          builder: (_, _) => BlocProvider(
            create: (_) => AddHabitCubit(addHabit),
            child: const AddHabitScreen(),
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.lightTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    unawaited(router.push('/add'));
    await tester.pumpAndSettle();
  }

  Future<void> tapSave(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(FilledButton, l10n.saveButton));
    await tester.pumpAndSettle();
  }

  testWidgets('renders the title, name field and save button', (tester) async {
    await pumpScreen(tester);

    expect(find.text(l10n.addHabitTitle), findsOneWidget);
    expect(find.text(l10n.habitNameHelper), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text(l10n.saveButton), findsOneWidget);
    expect(find.text(l10n.habitNameRules), findsNothing);
  });

  testWidgets('shows the required error inline, cleared by typing', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tapSave(tester);
    verifyNever(addHabit(any));
    expect(find.text(l10n.habitNameRequired), findsOneWidget);
    expect(find.text(l10n.habitNameRules), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'R');
    await tester.pumpAndSettle();
    expect(find.text(l10n.habitNameRequired), findsNothing);
    expect(find.text(l10n.habitNameHelper), findsOneWidget);
  });

  testWidgets('shows the duplicate name error inline', (tester) async {
    when(
      addHabit('Read'),
    ).thenAnswer((_) async => const ErrorResponse(DuplicateNameFailure()));
    await pumpScreen(tester);

    await tester.enterText(find.byType(TextField), 'Read');
    await tapSave(tester);

    expect(find.text(l10n.duplicateHabitNameMessage), findsOneWidget);
  });

  testWidgets('caps the name at 50 characters', (tester) async {
    await pumpScreen(tester);

    await tester.enterText(find.byType(TextField), 'a' * 60);
    await tester.pump();

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text.length, 50);
    expect(find.text('50/50'), findsOneWidget);
  });

  testWidgets('shows a loading indicator while saving', (tester) async {
    final pending = Completer<BaseResponse<Habit>>();
    when(addHabit('Read')).thenAnswer((_) => pending.future);
    await pumpScreen(tester);

    await tester.enterText(find.byType(TextField), 'Read');
    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text(l10n.saveButton), findsNothing);

    pending.complete(SuccessResponse(habit));
    await tester.pumpAndSettle();
  });

  testWidgets('saves, shows a snackbar and returns home', (tester) async {
    when(addHabit('Read')).thenAnswer((_) async => SuccessResponse(habit));
    await pumpScreen(tester);

    await tester.enterText(find.byType(TextField), 'Read');
    await tapSave(tester);

    verify(addHabit('Read')).called(1);
    expect(find.text(l10n.habitAddedMessage), findsOneWidget);
    expect(find.text('home'), findsOneWidget);
  });
}
