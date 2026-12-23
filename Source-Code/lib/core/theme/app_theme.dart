import 'package:flutter/material.dart';

/// Semantic status colors tuned for both light and dark modes.
@immutable
class AppStatusColors extends ThemeExtension<AppStatusColors> {
  const AppStatusColors({
    required this.normal,
    required this.normalContainer,
    required this.watch,
    required this.watchContainer,
    required this.urgent,
    required this.urgentContainer,
    required this.accent,
    required this.accentContainer,
  });

  final Color normal;
  final Color normalContainer;
  final Color watch;
  final Color watchContainer;
  final Color urgent;
  final Color urgentContainer;
  final Color accent;
  final Color accentContainer;

  static const AppStatusColors light = AppStatusColors(
    normal: Color(0xFF1F6F5B),
    normalContainer: Color(0xFFD8F0E8),
    watch: Color(0xFF9C5D00),
    watchContainer: Color(0xFFFDEACC),
    urgent: Color(0xFFB3261E),
    urgentContainer: Color(0xFFF9DEDC),
    accent: Color(0xFFC86939),
    accentContainer: Color(0xFFFCE6DA),
  );

  static const AppStatusColors dark = AppStatusColors(
    normal: Color(0xFF81D4BA),
    normalContainer: Color(0xFF1A4237),
    watch: Color(0xFFF7BD6B),
    watchContainer: Color(0xFF4A310B),
    urgent: Color(0xFFF2B8B5),
    urgentContainer: Color(0xFF5D1D1A),
    accent: Color(0xFFF4A882),
    accentContainer: Color(0xFF4F2B19),
  );

  @override
  AppStatusColors copyWith({
    Color? normal,
    Color? normalContainer,
    Color? watch,
    Color? watchContainer,
    Color? urgent,
    Color? urgentContainer,
    Color? accent,
    Color? accentContainer,
  }) {
    return AppStatusColors(
      normal: normal ?? this.normal,
      normalContainer: normalContainer ?? this.normalContainer,
      watch: watch ?? this.watch,
      watchContainer: watchContainer ?? this.watchContainer,
      urgent: urgent ?? this.urgent,
      urgentContainer: urgentContainer ?? this.urgentContainer,
      accent: accent ?? this.accent,
      accentContainer: accentContainer ?? this.accentContainer,
    );
  }

  @override
  AppStatusColors lerp(ThemeExtension<AppStatusColors>? other, double t) {
    if (other is! AppStatusColors) return this;
    return AppStatusColors(
      normal: Color.lerp(normal, other.normal, t)!,
      normalContainer: Color.lerp(normalContainer, other.normalContainer, t)!,
      watch: Color.lerp(watch, other.watch, t)!,
      watchContainer: Color.lerp(watchContainer, other.watchContainer, t)!,
      urgent: Color.lerp(urgent, other.urgent, t)!,
      urgentContainer: Color.lerp(urgentContainer, other.urgentContainer, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentContainer: Color.lerp(accentContainer, other.accentContainer, t)!,
    );
  }
}

/// Warm, clean, cat-friendly Material 3 themes.
class AppTheme {
  const AppTheme._();

  // Calming sage/teal paired with warm terracotta accents and soft cream neutrals.
  static const Color _primarySeed = Color(0xFF2A7F78);
  static const Color _terracotta = Color(0xFFD97B48);
  static const Color _lightBackground = Color(0xFFFAF7F2);
  static const Color _lightCard = Color(0xFFFFFFFF);
  static const Color _darkBackground = Color(0xFF141918);
  static const Color _darkCard = Color(0xFF1D2422);

  static ThemeData get lightTheme {
    final scheme = ColorScheme.fromSeed(
      seedColor: _primarySeed,
      secondary: _terracotta,
      brightness: Brightness.light,
      surface: _lightBackground,
    );

    return _buildTheme(
      colorScheme: scheme,
      scaffoldBackground: _lightBackground,
      cardColor: _lightCard,
      statusColors: AppStatusColors.light,
    );
  }

  static ThemeData get darkTheme {
    final scheme = ColorScheme.fromSeed(
      seedColor: _primarySeed,
      secondary: _terracotta,
      brightness: Brightness.dark,
      surface: _darkBackground,
    );

    return _buildTheme(
      colorScheme: scheme,
      scaffoldBackground: _darkBackground,
      cardColor: _darkCard,
      statusColors: AppStatusColors.dark,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBackground,
    required Color cardColor,
    required AppStatusColors statusColors,
  }) {
    final isDark = colorScheme.brightness == Brightness.dark;
    final outlineColor = isDark
        ? colorScheme.outlineVariant.withAlpha(110)
        : colorScheme.outlineVariant.withAlpha(160);

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackground,
      extensions: <ThemeExtension<dynamic>>[statusColors],
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBackground,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: outlineColor),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardColor,
        indicatorColor: colorScheme.primaryContainer,
        elevation: 1,
        height: 70,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? colorScheme.surfaceContainerHighest.withAlpha(90)
            : colorScheme.surfaceContainerLowest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: outlineColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: outlineColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.8),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}

extension AppThemeContext on BuildContext {
  AppStatusColors get statusColors =>
      Theme.of(this).extension<AppStatusColors>() ?? AppStatusColors.light;
}
