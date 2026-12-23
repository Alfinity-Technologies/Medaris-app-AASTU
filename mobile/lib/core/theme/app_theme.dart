import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

abstract final class AppTypography {
  static const mainTitle = 24.0;
  static const greeting = 20.0;
  static const sectionHeading = 18.0;
  static const cardTitle = 16.0;
  static const lessonTitle = 15.0;
  static const body = 14.0;
  static const supporting = 13.0;
  static const metadata = 12.0;
  static const button = 14.0;
  static const navigation = 12.0;
}

abstract final class AppTheme {
  static ThemeData get light => _build(AppColors.light, Brightness.light);
  static ThemeData get dark => _build(AppColors.dark, Brightness.dark);

  static ThemeData _build(AppColorPalette palette, Brightness brightness) {
    final colorScheme = brightness == Brightness.dark
        ? ColorScheme.dark(
            primary: palette.green,
            onPrimary: palette.canvas,
            secondary: palette.ochre,
            onSecondary: palette.ink,
            tertiary: palette.coral,
            surface: palette.surface,
            onSurface: palette.ink,
            error: palette.error,
            onError: palette.canvas,
          )
        : ColorScheme.light(
            primary: palette.green,
            onPrimary: Colors.white,
            secondary: palette.ochre,
            onSecondary: palette.ink,
            tertiary: palette.coral,
            surface: palette.surface,
            onSurface: palette.ink,
            error: palette.error,
            onError: Colors.white,
          );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: 'Roboto',
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.canvas,
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          color: palette.ink,
          fontSize: AppTypography.mainTitle,
          fontWeight: FontWeight.w800,
          height: 1.12,
        ),
        headlineMedium: TextStyle(
          color: palette.ink,
          fontSize: AppTypography.greeting,
          fontWeight: FontWeight.w700,
          height: 1.2,
        ),
        titleLarge: TextStyle(
          color: palette.ink,
          fontSize: AppTypography.sectionHeading,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: TextStyle(
          color: palette.ink,
          fontSize: AppTypography.cardTitle,
          fontWeight: FontWeight.w700,
        ),
        bodyLarge: TextStyle(
          color: palette.ink,
          fontSize: AppTypography.body,
          height: 1.5,
        ),
        bodyMedium: TextStyle(
          color: palette.mutedInk,
          fontSize: AppTypography.supporting,
          height: 1.45,
        ),
        labelLarge: TextStyle(
          fontSize: AppTypography.button,
          fontWeight: FontWeight.w600,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: palette.canvas,
        foregroundColor: palette.ink,
        centerTitle: false,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        elevation: 0,
        height: 76,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final color = states.contains(WidgetState.selected)
              ? palette.greenDark
              : palette.mutedInk;
          return TextStyle(
            color: color,
            fontSize: AppTypography.navigation,
            fontWeight: FontWeight.w500,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final color = states.contains(WidgetState.selected)
              ? palette.greenDark
              : palette.mutedInk;
          return IconThemeData(color: color, size: 26);
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: palette.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: palette.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: palette.green, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          backgroundColor: palette.green,
          foregroundColor: palette.canvas,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(
            fontSize: AppTypography.button,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
