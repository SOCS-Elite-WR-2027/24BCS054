import 'package:material_ui/material_ui.dart';

/// Consistent spacing scale (dp) used across BudgetFlow screens and widgets.
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double pagePadding = 16;
}

/// Consistent border-radius scale used across cards, inputs, chips, and buttons.
abstract final class AppRadii {
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 20;
  static const double xl = 28;
  static const double pill = 999;

  static const BorderRadius card = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius heroCard = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius input = BorderRadius.all(Radius.circular(md));
  static const BorderRadius button = BorderRadius.all(Radius.circular(md));
  static const BorderRadius chip = BorderRadius.all(Radius.circular(pill));
}

/// Semantic BudgetFlow palette extending Material 3 light and dark schemes.
@immutable
class BudgetColors extends ThemeExtension<BudgetColors> {
  const BudgetColors({
    required this.primary,
    required this.background,
    required this.card,
    required this.cardMuted,
    required this.text,
    required this.mutedText,
    required this.border,
    required this.success,
    required this.successContainer,
    required this.warning,
    required this.warningContainer,
    required this.danger,
    required this.dangerContainer,
    required this.stashAccent,
    required this.stashContainer,
  });

  final Color primary;
  final Color background;
  final Color card;
  final Color cardMuted;
  final Color text;
  final Color mutedText;
  final Color border;

  /// Income / received entries and healthy budget status.
  final Color success;
  final Color successContainer;

  /// Budget caution, approaching daily limit, or pending IOUs.
  final Color warning;
  final Color warningContainer;

  /// Overspent budget, low cash alert, or overdue IOUs.
  final Color danger;
  final Color dangerContainer;

  /// Flexible savings stash accents.
  final Color stashAccent;
  final Color stashContainer;

  static const BudgetColors light = BudgetColors(
    primary: Color(0xFF0F766E),
    background: Color(0xFFF4F8F7),
    card: Color(0xFFFFFFFF),
    cardMuted: Color(0xFFEAF1F0),
    text: Color(0xFF10201E),
    mutedText: Color(0xFF536966),
    border: Color(0xFFD5E1DF),
    success: Color(0xFF15803D),
    successContainer: Color(0xFFDCFCE7),
    warning: Color(0xFFC2410C),
    warningContainer: Color(0xFFFFEDD5),
    danger: Color(0xFFBE123C),
    dangerContainer: Color(0xFFFFE4E6),
    stashAccent: Color(0xFF0E7490),
    stashContainer: Color(0xFFCFFAFE),
  );

  static const BudgetColors dark = BudgetColors(
    primary: Color(0xFF2DD4BF),
    background: Color(0xFF0D1514),
    card: Color(0xFF152120),
    cardMuted: Color(0xFF1C2C2A),
    text: Color(0xFFE7F2F0),
    mutedText: Color(0xFF93ABA7),
    border: Color(0xFF273A38),
    success: Color(0xFF4ADE80),
    successContainer: Color(0xFF0F2F1D),
    warning: Color(0xFFFB923C),
    warningContainer: Color(0xFF3A1F0C),
    danger: Color(0xFFFB7185),
    dangerContainer: Color(0xFF3D121D),
    stashAccent: Color(0xFF22D3EE),
    stashContainer: Color(0xFF0C2E36),
  );

  @override
  BudgetColors copyWith({
    Color? primary,
    Color? background,
    Color? card,
    Color? cardMuted,
    Color? text,
    Color? mutedText,
    Color? border,
    Color? success,
    Color? successContainer,
    Color? warning,
    Color? warningContainer,
    Color? danger,
    Color? dangerContainer,
    Color? stashAccent,
    Color? stashContainer,
  }) =>
      BudgetColors(
        primary: primary ?? this.primary,
        background: background ?? this.background,
        card: card ?? this.card,
        cardMuted: cardMuted ?? this.cardMuted,
        text: text ?? this.text,
        mutedText: mutedText ?? this.mutedText,
        border: border ?? this.border,
        success: success ?? this.success,
        successContainer: successContainer ?? this.successContainer,
        warning: warning ?? this.warning,
        warningContainer: warningContainer ?? this.warningContainer,
        danger: danger ?? this.danger,
        dangerContainer: dangerContainer ?? this.dangerContainer,
        stashAccent: stashAccent ?? this.stashAccent,
        stashContainer: stashContainer ?? this.stashContainer,
      );

  @override
  BudgetColors lerp(ThemeExtension<BudgetColors>? other, double t) {
    if (other is! BudgetColors) return this;
    return BudgetColors(
      primary: Color.lerp(primary, other.primary, t) ?? primary,
      background: Color.lerp(background, other.background, t) ?? background,
      card: Color.lerp(card, other.card, t) ?? card,
      cardMuted: Color.lerp(cardMuted, other.cardMuted, t) ?? cardMuted,
      text: Color.lerp(text, other.text, t) ?? text,
      mutedText: Color.lerp(mutedText, other.mutedText, t) ?? mutedText,
      border: Color.lerp(border, other.border, t) ?? border,
      success: Color.lerp(success, other.success, t) ?? success,
      successContainer:
          Color.lerp(successContainer, other.successContainer, t) ??
              successContainer,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      warningContainer:
          Color.lerp(warningContainer, other.warningContainer, t) ??
              warningContainer,
      danger: Color.lerp(danger, other.danger, t) ?? danger,
      dangerContainer:
          Color.lerp(dangerContainer, other.dangerContainer, t) ??
              dangerContainer,
      stashAccent:
          Color.lerp(stashAccent, other.stashAccent, t) ?? stashAccent,
      stashContainer:
          Color.lerp(stashContainer, other.stashContainer, t) ?? stashContainer,
    );
  }
}

/// Convenience accessor for BudgetFlow semantic colors and theme scales.
extension BudgetThemeContext on BuildContext {
  BudgetColors get budgetColors =>
      Theme.of(this).extension<BudgetColors>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? BudgetColors.dark
          : BudgetColors.light);
}

/// Material 3 light and dark theme factory tailored for BudgetFlow students.
abstract final class BudgetFlowTheme {
  static const Color seedColor = Color(0xFF0F766E);

  /// Adds tabular numerals so ₹ currency values align cleanly in lists and cards.
  static TextStyle currencyStyle(TextStyle? base, {Color? color}) =>
      (base ?? const TextStyle()).copyWith(
        color: color,
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      );

  static ThemeData get light => _buildTheme(
        brightness: Brightness.light,
        palette: BudgetColors.light,
      );

  static ThemeData get dark => _buildTheme(
        brightness: Brightness.dark,
        palette: BudgetColors.dark,
      );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required BudgetColors palette,
  }) {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );
    final scheme = baseScheme.copyWith(
      primary: palette.primary,
      surface: palette.card,
      surfaceContainerLowest: palette.card,
      surfaceContainerLow: palette.background,
      surfaceContainer: palette.cardMuted,
      onSurface: palette.text,
      onSurfaceVariant: palette.mutedText,
      outlineVariant: palette.border,
      error: palette.danger,
      errorContainer: palette.dangerContainer,
    );

    final textTheme = _buildTextTheme(brightness, palette);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.background,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[palette],
      appBarTheme: AppBarTheme(
        backgroundColor: palette.background,
        foregroundColor: palette.text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: palette.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.card,
          side: BorderSide(color: palette.border, width: 1),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: palette.border,
        thickness: 1,
        space: 1,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.card,
        surfaceTintColor: Colors.transparent,
        indicatorColor: palette.primary.withValues(alpha: 0.14),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        height: 68,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? palette.primary : palette.mutedText,
            size: 24,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return textTheme.labelMedium!.copyWith(
            color: isSelected ? palette.primary : palette.mutedText,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.md,
          ),
          shape: const RoundedRectangleBorder(borderRadius: AppRadii.button),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          side: BorderSide(color: palette.border),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          shape: const RoundedRectangleBorder(borderRadius: AppRadii.button),
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.card,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(color: palette.mutedText),
        hintStyle: textTheme.bodyMedium?.copyWith(color: palette.mutedText),
        border: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(color: palette.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(color: palette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(color: palette.primary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(color: palette.danger),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: palette.cardMuted,
        selectedColor: palette.primary.withValues(alpha: 0.16),
        side: BorderSide(color: palette.border),
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.chip),
        labelStyle: textTheme.labelMedium?.copyWith(color: palette.text),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor:
            brightness == Brightness.dark ? palette.cardMuted : palette.text,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: brightness == Brightness.dark ? palette.text : Colors.white,
        ),
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.input),
      ),
    );
  }

  static TextTheme _buildTextTheme(
    Brightness brightness,
    BudgetColors palette,
  ) {
    final base = brightness == Brightness.dark
        ? Typography.material2021().white
        : Typography.material2021().black;

    return base.copyWith(
      displaySmall: base.displaySmall?.copyWith(
        fontSize: 34,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
        height: 1.15,
        color: palette.text,
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      ),
      headlineLarge: base.headlineLarge?.copyWith(
        fontSize: 30,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        height: 1.18,
        color: palette.text,
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      ),
      headlineSmall: base.headlineSmall?.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        height: 1.25,
        color: palette.text,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: palette.text,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: palette.text,
      ),
      bodyLarge: base.bodyLarge?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: palette.text,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: palette.text,
      ),
      bodySmall: base.bodySmall?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.35,
        color: palette.mutedText,
      ),
      labelLarge: base.labelLarge?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: palette.text,
      ),
      labelMedium: base.labelMedium?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: palette.mutedText,
      ),
    );
  }
}
