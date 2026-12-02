import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TerravaColors {
  TerravaColors._();

  /// Set from the app builder so existing color reads follow the active theme.
  static Brightness brightness = Brightness.light;

  static bool get _dark => brightness == Brightness.dark;

  static Color get primary =>
      _dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
  static Color get onPrimary =>
      _dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF);
  static Color get secondary =>
      _dark ? const Color(0xFF68DBA9) : const Color(0xFF006C4A);
  static Color get secondaryContainer =>
      _dark ? const Color(0xFF0E3D2E) : const Color(0xFF82F5C1);
  static Color get onSecondaryContainer =>
      _dark ? const Color(0xFF85F8C4) : const Color(0xFF00714E);
  static Color get secondaryFixed =>
      _dark ? const Color(0xFF145C42) : const Color(0xFF85F8C4);
  static Color get secondaryFixedDim =>
      _dark ? const Color(0xFF0E3D2E) : const Color(0xFF68DBA9);
  static Color get onSecondary =>
      _dark ? const Color(0xFF003824) : const Color(0xFFFFFFFF);
  static Color get onSecondaryFixed =>
      _dark ? const Color(0xFF85F8C4) : const Color(0xFF002114);
  static Color get tertiaryContainer =>
      _dark ? const Color(0xFF4A2A12) : const Color(0xFF2F1500);
  static Color get tertiaryFixed =>
      _dark ? const Color(0xFF3A2414) : const Color(0xFFFFDCC3);
  static Color get tertiaryFixedDim =>
      _dark ? const Color(0xFF6E3900) : const Color(0xFFFFB77D);
  static Color get onTertiaryContainer =>
      _dark ? const Color(0xFFFFB77D) : const Color(0xFFC76C00);
  static Color get onTertiaryFixed =>
      _dark ? const Color(0xFFFFDCC3) : const Color(0xFF2F1500);
  static Color get onTertiaryFixedVariant =>
      _dark ? const Color(0xFFFFB77D) : const Color(0xFF6E3900);
  static Color get primaryContainer =>
      _dark ? const Color(0xFF2A3144) : const Color(0xFF131B2E);
  static Color get onPrimaryContainer =>
      _dark ? const Color(0xFFD5DBEA) : const Color(0xFF7C839B);
  static Color get primaryFixedDim =>
      _dark ? const Color(0xFFBEC6E0) : const Color(0xFFBEC6E0);
  static Color get background =>
      _dark ? const Color(0xFF101214) : const Color(0xFFF7F9FB);
  static Color get surface =>
      _dark ? const Color(0xFF101214) : const Color(0xFFF7F9FB);
  static Color get surfaceContainerLowest =>
      _dark ? const Color(0xFF1C1F22) : const Color(0xFFFFFFFF);
  static Color get surfaceContainerLow =>
      _dark ? const Color(0xFF22262A) : const Color(0xFFF2F4F6);
  static Color get surfaceContainer =>
      _dark ? const Color(0xFF2A2E32) : const Color(0xFFECEEF0);
  static Color get surfaceContainerHigh =>
      _dark ? const Color(0xFF34383C) : const Color(0xFFE6E8EA);
  static Color get surfaceContainerHighest =>
      _dark ? const Color(0xFF3E4246) : const Color(0xFFE0E3E5);
  static Color get onSurface =>
      _dark ? const Color(0xFFE8EAED) : const Color(0xFF191C1E);
  static Color get onSurfaceVariant =>
      _dark ? const Color(0xFFB0B4BA) : const Color(0xFF45464D);
  static Color get outline =>
      _dark ? const Color(0xFF8E9298) : const Color(0xFF76777D);
  static Color get outlineVariant =>
      _dark ? const Color(0xFF3A3E44) : const Color(0xFFC6C6CD);
  static Color get error =>
      _dark ? const Color(0xFFFFB4AB) : const Color(0xFFBA1A1A);
  static Color get errorContainer =>
      _dark ? const Color(0xFF5C1A1A) : const Color(0xFFFFDAD6);
  static Color get onErrorContainer =>
      _dark ? const Color(0xFFFFDAD6) : const Color(0xFF93000A);
  static Color get mapCanvas =>
      _dark ? const Color(0xFF1A2422) : const Color(0xFFE9EDEC);

  static ColorScheme get colorScheme => _dark ? _darkScheme : _lightScheme;
}

const _lightScheme = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF000000),
  onPrimary: Color(0xFFFFFFFF),
  secondary: Color(0xFF006C4A),
  onSecondary: Color(0xFFFFFFFF),
  error: Color(0xFFBA1A1A),
  onError: Color(0xFFFFFFFF),
  surface: Color(0xFFF7F9FB),
  onSurface: Color(0xFF191C1E),
  outline: Color(0xFF76777D),
  outlineVariant: Color(0xFFC6C6CD),
  surfaceContainerLowest: Color(0xFFFFFFFF),
  surfaceContainerLow: Color(0xFFF2F4F6),
  surfaceContainer: Color(0xFFECEEF0),
  surfaceContainerHigh: Color(0xFFE6E8EA),
  surfaceContainerHighest: Color(0xFFE0E3E5),
);

const _darkScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFFFFFFFF),
  onPrimary: Color(0xFF000000),
  secondary: Color(0xFF68DBA9),
  onSecondary: Color(0xFF003824),
  error: Color(0xFFFFB4AB),
  onError: Color(0xFF690005),
  surface: Color(0xFF101214),
  onSurface: Color(0xFFE8EAED),
  outline: Color(0xFF8E9298),
  outlineVariant: Color(0xFF3A3E44),
  surfaceContainerLowest: Color(0xFF1C1F22),
  surfaceContainerLow: Color(0xFF22262A),
  surfaceContainer: Color(0xFF2A2E32),
  surfaceContainerHigh: Color(0xFF34383C),
  surfaceContainerHighest: Color(0xFF3E4246),
);

/// Colors used only on the dark editorial home tab.
class TerravaHomeColors {
  TerravaHomeColors._();

  static bool get _dark => TerravaColors.brightness == Brightness.dark;

  static Color get background =>
      _dark ? const Color(0xFF0C0C0C) : const Color(0xFFF4F6F7);
  static Color get card =>
      _dark ? const Color(0xFF152226) : const Color(0xFFFFFFFF);
  static Color get newsletter =>
      _dark ? const Color(0xFF10211E) : const Color(0xFFE6F4EE);
  static Color get field =>
      _dark ? const Color(0xFF0A1614) : const Color(0xFFFFFFFF);
  static Color get muted =>
      _dark ? const Color(0xFFA8B0B0) : const Color(0xFF5C6563);
  static Color get border =>
      _dark ? const Color(0xFF2A3436) : const Color(0xFFE0E3E5);
  static Color get nav =>
      _dark ? const Color(0xFF1A1A1A) : const Color(0xFFFFFFFF);
  static Color get navSelected =>
      _dark ? const Color(0xFF2A2A2A) : const Color(0xFFE8E8E8);
  static Color get ink =>
      _dark ? const Color(0xFFFFFFFF) : const Color(0xFF191C1E);
}

/// Applies [brightness] to [TerravaColors] and rebuilds the existing tree so
/// screens that read those colors pick up light and dark without losing state.
class TerravaThemeRefresh extends StatefulWidget {
  const TerravaThemeRefresh({
    super.key,
    required this.brightness,
    required this.child,
  });

  final Brightness brightness;
  final Widget child;

  @override
  State<TerravaThemeRefresh> createState() => _TerravaThemeRefreshState();
}

class _TerravaThemeRefreshState extends State<TerravaThemeRefresh> {
  @override
  void didUpdateWidget(TerravaThemeRefresh oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.brightness == widget.brightness) return;
    TerravaColors.brightness = widget.brightness;
    _markTreeDirty();
  }

  void _markTreeDirty() {
    void walk(Element element) {
      element.visitChildren((child) {
        child.markNeedsBuild();
        walk(child);
      });
    }

    walk(context as Element);
  }

  @override
  Widget build(BuildContext context) {
    TerravaColors.brightness = widget.brightness;
    return widget.child;
  }
}

TextStyle terravaDisplay({
  double fontSize = 28,
  Color? color,
  double height = 1.12,
}) {
  final ink = color ?? TerravaHomeColors.ink;
  return GoogleFonts.newsreader(
    fontSize: fontSize,
    fontWeight: FontWeight.w400,
    height: height,
    color: ink,
  );
}

/// Inter for interface text, Newsreader for display and headline roles.
TextTheme terravaTextTheme(TextTheme base, {required Color color}) {
  final inter = GoogleFonts.interTextTheme(
    base,
  ).apply(bodyColor: color, displayColor: color);
  TextStyle? display(TextStyle? style) {
    if (style == null) return null;
    return GoogleFonts.newsreader(
      textStyle: style,
      fontWeight: FontWeight.w400,
      color: color,
    );
  }

  return inter.copyWith(
    displayLarge: display(inter.displayLarge),
    displayMedium: display(inter.displayMedium),
    displaySmall: display(inter.displaySmall),
    headlineLarge: display(inter.headlineLarge),
    headlineMedium: display(inter.headlineMedium),
    headlineSmall: display(inter.headlineSmall),
  );
}

ThemeData buildTerravaHomeTheme() {
  final dark = TerravaColors.brightness == Brightness.dark;
  final ink = TerravaHomeColors.ink;
  final base = ThemeData(
    useMaterial3: true,
    brightness: dark ? Brightness.dark : Brightness.light,
    scaffoldBackgroundColor: TerravaHomeColors.background,
    colorScheme: (dark ? const ColorScheme.dark() : const ColorScheme.light())
        .copyWith(
          primary: dark ? Colors.white : Colors.black,
          onPrimary: dark ? Colors.black : Colors.white,
          surface: TerravaHomeColors.background,
          onSurface: ink,
        ),
  );
  final textTheme = terravaTextTheme(base.textTheme, color: ink);
  return base.copyWith(
    textTheme: textTheme,
    progressIndicatorTheme: ProgressIndicatorThemeData(color: ink),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: dark ? Colors.white : Colors.black,
        foregroundColor: dark ? Colors.black : Colors.white,
        disabledBackgroundColor: const Color(0xFFD0D0D0),
        disabledForegroundColor: Colors.black54,
        minimumSize: const Size(0, 48),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(2)),
        ),
        textStyle: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w500),
      ),
    ),
  );
}

ThemeData buildTerravaTheme() => _buildTerravaTheme(_lightScheme);

ThemeData buildTerravaDarkTheme() => _buildTerravaTheme(_darkScheme);

ThemeData _buildTerravaTheme(ColorScheme scheme) {
  final base = ThemeData(
    useMaterial3: true,
    brightness: scheme.brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
  );
  final textTheme = terravaTextTheme(base.textTheme, color: scheme.onSurface);
  return base.copyWith(
    textTheme: textTheme,
    dividerColor: scheme.outlineVariant,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surfaceContainerLowest,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surfaceContainerLowest,
    ),
  );
}
