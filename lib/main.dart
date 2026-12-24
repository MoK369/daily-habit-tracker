import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/database/hive_database.dart';
import 'core/di/injection.dart';
import 'core/l10n/app_localizations.dart';
import 'core/l10n/locale_manager.dart';
import 'core/route/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initHive();
  await configureDependencies();
  await Future.wait([
    getIt<ThemeManager>().init(),
    getIt<LocaleManager>().init(),
  ]);
  await openInstantBoxes();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: getIt<ThemeManager>()),
        ChangeNotifierProvider.value(value: getIt<LocaleManager>()),
      ],
      child: Consumer2<ThemeManager, LocaleManager>(
        builder: (context, themeManager, localeManager, _) {
          return MaterialApp.router(
            routerConfig: AppRouter.router,
            title: AppConstants.appTitle,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.lightTheme,
            themeMode: themeManager.themeMode,
            locale: localeManager.locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          );
        },
      ),
    );
  }
}

