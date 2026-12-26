import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'risk_colors.dart';

class AppTheme {
  AppTheme._();

  static const _fontFamily = 'PlusJakartaSans';

  static ThemeData get light => _build(
    brightness: Brightness.light,
    primary: AppColors.lightPrimary,
    onPrimary: AppColors.lightOnPrimary,
    primaryContainer: AppColors.lightPrimaryContainer,
    onPrimaryContainer: AppColors.lightOnPrimaryContainer,
    background: AppColors.lightBackground,
    card: AppColors.lightCard,
    chip: AppColors.lightChip,
    outline: AppColors.lightOutline,
    text: AppColors.lightText,
    mutedText: AppColors.lightMutedText,
    riskColors: RiskColors.light,
  );

  static ThemeData get dark => _build(
    brightness: Brightness.dark,
    primary: AppColors.darkPrimary,
    onPrimary: AppColors.darkOnPrimary,
    primaryContainer: AppColors.darkPrimaryContainer,
    onPrimaryContainer: AppColors.darkOnPrimaryContainer,
    background: AppColors.darkBackground,
    card: AppColors.darkCard,
    chip: AppColors.darkChip,
    outline: AppColors.darkOutline,
    text: AppColors.darkText,
    mutedText: AppColors.darkMutedText,
    riskColors: RiskColors.dark,
  );

  static ThemeData _build({
    required Brightness brightness,
    required Color primary,
    required Color onPrimary,
    required Color primaryContainer,
    required Color onPrimaryContainer,
    required Color background,
    required Color card,
    required Color chip,
    required Color outline,
    required Color text,
    required Color mutedText,
    required RiskColors riskColors,
  }) {
    final isLight = brightness == Brightness.light;
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.brandOrange,
          brightness: brightness,
        ).copyWith(
          primary: primary,
          onPrimary: onPrimary,
          primaryContainer: primaryContainer,
          onPrimaryContainer: onPrimaryContainer,
          surface: background,
          onSurface: text,
          onSurfaceVariant: mutedText,
          outlineVariant: outline,
          surfaceContainerHigh: chip,
        );

    RoundedRectangleBorder rounded(double radius) =>
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));

    TextStyle buttonText(double size) => TextStyle(
      fontFamily: _fontFamily,
      fontSize: size,
      fontWeight: FontWeight.w700,
    );

    OutlineInputBorder inputBorder(Color color, double width) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: color, width: width),
        );

    final base = ThemeData(
      useMaterial3: true,
      fontFamily: _fontFamily,
      brightness: brightness,
      colorScheme: colorScheme,
    );
    final textTheme = base.textTheme;

    TextStyle? headline(TextStyle? style) =>
        style?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.4);

    return base.copyWith(
      scaffoldBackgroundColor: background,
      extensions: [riskColors],
      textTheme: textTheme.copyWith(
        headlineLarge: headline(textTheme.headlineLarge),
        headlineMedium: headline(textTheme.headlineMedium),
        headlineSmall: headline(textTheme.headlineSmall),
        titleLarge: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        titleMedium: textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        labelLarge: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: _fontFamily,
          fontSize: 19,
          fontWeight: FontWeight.w800,
          color: text,
        ),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: isLight ? 2 : 0,
        shadowColor: isLight ? AppColors.cardShadow : null,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: isLight
            ? rounded(24)
            : rounded(24).copyWith(side: BorderSide(color: outline)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 54),
          shape: const StadiumBorder(),
          textStyle: buttonText(16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 54),
          shape: const StadiumBorder(),
          side: BorderSide(color: outline, width: 1.5),
          backgroundColor: card,
          foregroundColor: text,
          textStyle: buttonText(16),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: const StadiumBorder(),
          textStyle: buttonText(14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        border: inputBorder(outline, 1.5),
        enabledBorder: inputBorder(outline, 1.5),
        focusedBorder: inputBorder(primary, 2),
        errorBorder: inputBorder(colorScheme.error, 1.5),
        focusedErrorBorder: inputBorder(colorScheme.error, 2),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        shape: rounded(24),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: outline),
        color: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? text : chip,
        ),
        checkmarkColor: background,
        labelStyle: TextStyle(
          fontFamily: _fontFamily,
          color: WidgetStateColor.resolveWith(
            (states) =>
                states.contains(WidgetState.selected) ? background : text,
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStatePropertyAll(rounded(16)),
          side: WidgetStatePropertyAll(BorderSide(color: outline)),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected) ? card : chip,
          ),
          foregroundColor: WidgetStatePropertyAll(text),
        ),
      ),
      // Devre dışıyken `null` dönülür, Material'ın soluk görünümü kalır.
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) &&
                  !states.contains(WidgetState.disabled)
              ? Colors.white
              : null,
        ),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return null;
          return states.contains(WidgetState.selected) ? primary : chip;
        }),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: rounded(16),
      ),
      dialogTheme: DialogThemeData(shape: rounded(28)),
      bottomSheetTheme: const BottomSheetThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        showDragHandle: true,
      ),
    );
  }
}
