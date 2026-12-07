import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/habits/presentation/add_habit/cubit/add_habit_cubit.dart';
import '../../features/habits/presentation/add_habit/view/add_habit_screen.dart';
import '../di/injection.dart';

import 'route_paths.dart';

class AppRouter {
  const AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: RoutePaths.addHabit,
    routes: [
      GoRoute(
        path: RoutePaths.home,
        builder: (context, state) => const Placeholder(),
      ),
      GoRoute(
        path: RoutePaths.addHabit,
        builder: (context, state) => BlocProvider(
          create: (_) => getIt<AddHabitCubit>(),
          child: const AddHabitScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.editHabitPattern,
        builder: (context, state) => const Placeholder(),
      ),
    ],
  );
}
