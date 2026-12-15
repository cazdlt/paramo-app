import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PauseSwatch {
  final String name;
  final Color color;

  const PauseSwatch(this.name, this.color);
}

class MistPalette extends ThemeExtension<MistPalette> {
  final Color canvas;
  final Color surface;
  final Color surfaceMuted;
  final Color ink;
  final Color inkSecondary;
  final Color inkTertiary;
  final Color accent;
  final Color accentSoft;
  final Color onAccent;
  final Color divider;
  final Color statusActive;
  final Color statusIdle;
  final Color warning;

  const MistPalette({
    required this.canvas,
    required this.surface,
    required this.surfaceMuted,
    required this.ink,
    required this.inkSecondary,
    required this.inkTertiary,
    required this.accent,
    required this.accentSoft,
    required this.onAccent,
    required this.divider,
    required this.statusActive,
    required this.statusIdle,
    required this.warning,
  });

  static const light = MistPalette(
    canvas: Color(0xFFEFF2EE),
    surface: Color(0xFFF8FAF7),
    surfaceMuted: Color(0xFFE3EAE2),
    ink: Color(0xFF1D2823),
    inkSecondary: Color(0xFF51655B),
    inkTertiary: Color(0xFF72857B),
    accent: Color(0xFF2C463B),
    accentSoft: Color(0xFF698A7A),
    onAccent: Color(0xFFF3F6F3),
    divider: Color(0xFFDCE3DA),
    statusActive: Color(0xFF3E6051),
    statusIdle: Color(0xFF7D8E85),
    warning: Color(0xFF9A6B42),
  );

  static const dark = MistPalette(
    canvas: Color(0xFF101613),
    surface: Color(0xFF18211D),
    surfaceMuted: Color(0xFF202C26),
    ink: Color(0xFFE8EFEA),
    inkSecondary: Color(0xFF9BB0A5),
    inkTertiary: Color(0xFF6E8278),
    accent: Color(0xFF9CC2B0),
    accentSoft: Color(0xFF5A7F6E),
    onAccent: Color(0xFF101A15),
    divider: Color(0xFF25322B),
    statusActive: Color(0xFF83B19B),
    statusIdle: Color(0xFF6A7D73),
    warning: Color(0xFFD1A475),
  );

  static MistPalette of(BuildContext context) {
    return Theme.of(context).extension<MistPalette>() ?? light;
  }

  @override
  MistPalette copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceMuted,
    Color? ink,
    Color? inkSecondary,
    Color? inkTertiary,
    Color? accent,
    Color? accentSoft,
    Color? onAccent,
    Color? divider,
    Color? statusActive,
    Color? statusIdle,
    Color? warning,
  }) {
    return MistPalette(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      ink: ink ?? this.ink,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      inkTertiary: inkTertiary ?? this.inkTertiary,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      onAccent: onAccent ?? this.onAccent,
      divider: divider ?? this.divider,
      statusActive: statusActive ?? this.statusActive,
      statusIdle: statusIdle ?? this.statusIdle,
      warning: warning ?? this.warning,
    );
  }

  @override
  MistPalette lerp(ThemeExtension<MistPalette>? other, double t) {
    if (other is! MistPalette) return this;
    return MistPalette(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      inkTertiary: Color.lerp(inkTertiary, other.inkTertiary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      statusActive: Color.lerp(statusActive, other.statusActive, t)!,
      statusIdle: Color.lerp(statusIdle, other.statusIdle, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
    );
  }
}

class ThemeController extends ValueNotifier<ThemeMode> {
  static const _prefKey = 'theme_mode';
  static final ThemeController instance = ThemeController._();

  ThemeController._() : super(ThemeMode.system);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_prefKey);
    value = _fromStorage(stored);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (value == mode) return;
    value = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, _toStorage(mode));
  }

  static ThemeMode _fromStorage(String? stored) {
    switch (stored) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  static String _toStorage(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }
}

class AppTheme {
  static const String fontFamily = 'PlusJakartaSans';
  static const Color defaultPauseColor = Color(0xFF1E2E27);

  static const List<PauseSwatch> pauseSwatches = [
    PauseSwatch('Deep Moss', Color(0xFF1E2E27)),
    PauseSwatch('Pine Dusk', Color(0xFF263830)),
    PauseSwatch('Slate Mist', Color(0xFF222D35)),
    PauseSwatch('Warm Stone', Color(0xFF302D28)),
    PauseSwatch('Clay Earth', Color(0xFF3C2E29)),
    PauseSwatch('Night Indigo', Color(0xFF24293A)),
    PauseSwatch('Soft Moss', Color(0xFF374E43)),
    PauseSwatch('Charcoal', Color(0xFF1A1E1C)),
  ];

  static ThemeData light() => _build(Brightness.light, MistPalette.light);
  static ThemeData dark() => _build(Brightness.dark, MistPalette.dark);

  static ThemeData _build(Brightness brightness, MistPalette p) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: p.accent,
      onPrimary: p.onAccent,
      secondary: p.accentSoft,
      onSecondary: p.onAccent,
      error: p.warning,
      onError: p.onAccent,
      surface: p.surface,
      onSurface: p.ink,
      surfaceContainerHighest: p.surfaceMuted,
      outline: p.divider,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: p.canvas,
      extensions: [p],
      appBarTheme: AppBarTheme(
        backgroundColor: p.canvas,
        foregroundColor: p.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
          color: p.ink,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: p.divider,
        thickness: 1,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.accent,
          foregroundColor: p.onAccent,
          disabledBackgroundColor: p.surfaceMuted,
          disabledForegroundColor: p.inkTertiary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.ink,
          side: BorderSide(color: p.divider, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.accent,
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.canvas,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        hintStyle: TextStyle(color: p.inkTertiary, fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: p.divider, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: p.accentSoft, width: 1.5),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: p.accent,
        inactiveTrackColor: p.divider,
        thumbColor: p.accent,
        overlayColor: p.accent.withValues(alpha: 0.14),
        trackHeight: 4,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.ink,
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: p.canvas,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 0,
      ),
      textTheme: TextTheme(
        headlineMedium: TextStyle(
          fontFamily: fontFamily,
          fontSize: 24,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
          color: p.ink,
        ),
        titleLarge: TextStyle(
          fontFamily: fontFamily,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: p.ink,
        ),
        titleMedium: TextStyle(
          fontFamily: fontFamily,
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: p.ink,
        ),
        bodyLarge: TextStyle(
          fontFamily: fontFamily,
          fontSize: 15,
          height: 1.45,
          color: p.ink,
        ),
        bodyMedium: TextStyle(
          fontFamily: fontFamily,
          fontSize: 14,
          height: 1.45,
          color: p.inkSecondary,
        ),
        bodySmall: TextStyle(
          fontFamily: fontFamily,
          fontSize: 12.5,
          height: 1.4,
          color: p.inkSecondary,
        ),
        labelLarge: TextStyle(
          fontFamily: fontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: p.ink,
        ),
      ),
    );
  }
}
