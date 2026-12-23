import 'package:material_ui/material_ui.dart';

class AppColorPalette {
  const AppColorPalette({
    required this.canvas,
    required this.surface,
    required this.card,
    required this.ink,
    required this.mutedInk,
    required this.green,
    required this.greenDark,
    required this.greenWash,
    required this.goldAccent,
    required this.ochre,
    required this.ochreWash,
    required this.coral,
    required this.line,
    required this.error,
  });

  final Color canvas;
  final Color surface;
  final Color card;
  final Color ink;
  final Color mutedInk;
  final Color green;
  final Color greenDark;
  final Color greenWash;
  final Color goldAccent;
  final Color ochre;
  final Color ochreWash;
  final Color coral;
  final Color line;
  final Color error;
}

abstract final class AppColors {
  static const light = AppColorPalette(
    canvas: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    card: Color(0xFFF7F8F9),
    ink: Color(0xFF202124),
    mutedInk: Color(0xFF7D858B),
    green: Color(0xFF14401D),
    greenDark: Color(0xFF14401D),
    greenWash: Color(0xFFE8EFE8),
    goldAccent: Color(0xFFC4A75B),
    ochre: Color(0xFFB77A26),
    ochreWash: Color(0xFFF4E8D3),
    coral: Color(0xFFB85E4A),
    line: Color(0xFFE1E5E8),
    error: Color(0xFFAA3C37),
  );

  static const dark = AppColorPalette(
    canvas: Color(0xFF000000),
    surface: Color(0xFF141414),
    card: Color(0xFF141414),
    ink: Color(0xFFF1F5F1),
    mutedInk: Color(0xFFA8AFA9),
    green: Color(0xFF91C89E),
    greenDark: Color(0xFFB5D9BC),
    greenWash: Color(0xFF16241A),
    goldAccent: Color(0xFFD8C27E),
    ochre: Color(0xFFE3B878),
    ochreWash: Color(0xFF2E271C),
    coral: Color(0xFFE4957E),
    line: Color(0xFF2E2E2E),
    error: Color(0xFFFF9A90),
  );

  static bool _nightMode = false;

  static void setNightMode(bool enabled) => _nightMode = enabled;

  static AppColorPalette get current => _nightMode ? dark : light;
  static Color get canvas => current.canvas;
  static Color get surface => current.surface;
  static Color get card => current.card;
  static Color get ink => current.ink;
  static Color get mutedInk => current.mutedInk;
  static Color get green => current.green;
  static Color get greenDark => current.greenDark;
  static Color get greenWash => current.greenWash;
  static Color get goldAccent => current.goldAccent;
  static Color get ochre => current.ochre;
  static Color get ochreWash => current.ochreWash;
  static Color get coral => current.coral;
  static Color get line => current.line;
  static Color get error => current.error;
}
