import 'package:claude_code/core/theme/app_colors.dart';
import 'package:claude_code/core/theme/app_theme.dart';
import 'package:claude_code/core/theme/app_theme_colors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppTheme', () {
    test('light theme uses the Figma light palette', () {
      final theme = AppTheme.lightTheme;

      expect(theme.brightness, Brightness.light);
      expect(theme.scaffoldBackgroundColor, AppColors.lightBackground);
      expect(theme.colorScheme.primary, AppColors.lightPrimary);
      expect(theme.colorScheme.onSurface, AppColors.lightPrimaryText);
      expect(theme.extension<AppThemeColors>(), AppThemeColors.light);
    });

    test('dark theme uses the Figma dark palette', () {
      final theme = AppTheme.darkTheme;

      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, AppColors.darkBackground);
      expect(theme.colorScheme.primary, AppColors.darkPrimary);
      expect(theme.colorScheme.onSurface, AppColors.darkPrimaryText);
      expect(theme.extension<AppThemeColors>(), AppThemeColors.dark);
    });
    test('component themes follow the Figma form specs', () {
      for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
        final input = theme.inputDecorationTheme;
        final enabled = input.enabledBorder! as OutlineInputBorder;
        final error = input.errorBorder! as OutlineInputBorder;
        final button = theme.filledButtonTheme.style!;

        expect(enabled.borderRadius, BorderRadius.circular(12));
        expect(error.borderSide.width, 2);
        expect(error.borderSide.color, theme.colorScheme.error);
        expect(button.minimumSize!.resolve({}), const Size.fromHeight(52));
        expect(button.shape!.resolve({}), const StadiumBorder());
        expect(theme.appBarTheme.titleTextStyle!.fontWeight, FontWeight.w600);
        expect(
          theme.appBarTheme.titleTextStyle!.color,
          theme.colorScheme.onSurface,
        );
      }
    });
  });
}
