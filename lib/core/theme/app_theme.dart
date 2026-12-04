import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Material theme replicating the SIGVOS web look:
/// Outfit for headings, Inter for body copy, rounded green CTAs.
abstract final class AppTheme {
  /// [useGoogleFonts] is disabled in widget tests to avoid network fetches.
  static ThemeData light({bool useGoogleFonts = true}) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.primaryDark,
        surface: AppColors.surface,
        error: AppColors.danger,
      ),
      scaffoldBackgroundColor: AppColors.surface,
    );

    final textTheme = _textTheme(base.textTheme, useGoogleFonts);

    return base.copyWith(
      textTheme: textTheme,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.inputFill,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
        prefixIconColor: AppColors.muted,
        suffixIconColor: AppColors.muted,
        border: _outline(AppColors.border),
        enabledBorder: _outline(AppColors.border),
        focusedBorder: _outline(AppColors.primary, width: 1.6),
        errorBorder: _outline(AppColors.danger),
        focusedErrorBorder: _outline(AppColors.danger, width: 1.6),
        errorStyle: textTheme.bodySmall?.copyWith(color: AppColors.danger),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryDark,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.primaryDark.withValues(alpha: .6),
          disabledForegroundColor: Colors.white70,
          minimumSize: const Size.fromHeight(54),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primaryDark,
          textStyle: textTheme.labelLarge,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        side: const BorderSide(color: AppColors.border, width: 1.4),
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.primaryDark
              : Colors.white,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.forest,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  static OutlineInputBorder _outline(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );

  static TextTheme _textTheme(TextTheme base, bool useGoogleFonts) {
    final headingFont = useGoogleFonts ? GoogleFonts.outfit().fontFamily : null;
    final bodyFont = useGoogleFonts ? GoogleFonts.inter().fontFamily : null;

    TextStyle h(double size, FontWeight w) => TextStyle(
          fontFamily: headingFont,
          fontSize: size,
          fontWeight: w,
          color: AppColors.ink,
          height: 1.15,
          letterSpacing: -.3,
        );

    TextStyle b(double size, {FontWeight w = FontWeight.w400}) => TextStyle(
          fontFamily: bodyFont,
          fontSize: size,
          fontWeight: w,
          color: AppColors.body,
          height: 1.55,
        );

    return base.copyWith(
      displayLarge: h(44, FontWeight.w800),
      displayMedium: h(38, FontWeight.w800),
      displaySmall: h(32, FontWeight.w800),
      headlineLarge: h(30, FontWeight.w800),
      headlineMedium: h(26, FontWeight.w700),
      headlineSmall: h(22, FontWeight.w700),
      titleLarge: h(20, FontWeight.w700),
      titleMedium: h(17, FontWeight.w700),
      titleSmall: h(15, FontWeight.w600),
      bodyLarge: b(16),
      bodyMedium: b(14),
      bodySmall: b(12.5),
      labelLarge: b(15, w: FontWeight.w600).copyWith(letterSpacing: .2),
      labelMedium: b(13, w: FontWeight.w600),
      labelSmall: b(11.5, w: FontWeight.w700).copyWith(letterSpacing: 1.4),
    );
  }
}
