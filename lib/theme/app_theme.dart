import 'package:flutter/material.dart';

/// Colours and type for Avec.
///
/// The idea is a printed shop catalogue: cool paper, bottle-green ink,
/// a brass accent for the few things that should catch the eye
/// (favourites, the bag count) and Anton reserved for prices and the wordmark.
class AppColors {
  AppColors._();

  static const paper = Color(0xFFF2F3EE);
  static const card = Color(0xFFFBFBF8);
  static const ink = Color(0xFF16352C);
  static const inkSoft = Color(0xFFDCE6E0);
  static const text = Color(0xFF1B1E1C);
  static const muted = Color(0xFF6E756F);
  static const line = Color(0xFFDCDFD7);
  static const brass = Color(0xFFD9A021);
  static const danger = Color(0xFFB3402F);

  /// Soft tints used when a product has no usable image.
  static const placeholderTints = <Color>[
    Color(0xFFD9E3DC),
    Color(0xFFE6DFCF),
    Color(0xFFD7DEE6),
    Color(0xFFE5D8D6),
  ];
}

class AppText {
  AppText._();

  static const display = 'Anton';

  static const wordmark = TextStyle(
    fontFamily: display,
    fontSize: 30,
    letterSpacing: 0.5,
    color: AppColors.ink,
    height: 1,
  );

  static const price = TextStyle(
    fontFamily: display,
    fontSize: 18,
    letterSpacing: 0.4,
    color: AppColors.ink,
    height: 1.1,
  );

  static const priceLarge = TextStyle(
    fontFamily: display,
    fontSize: 34,
    letterSpacing: 0.4,
    color: AppColors.ink,
    height: 1,
  );
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.ink,
    primary: AppColors.ink,
    onPrimary: Colors.white,
    secondary: AppColors.brass,
    onSecondary: AppColors.text,
    surface: AppColors.paper,
    onSurface: AppColors.text,
    error: AppColors.danger,
  );

  const border = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
    borderSide: BorderSide(color: AppColors.line),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.paper,
    fontFamily: 'Lato',
    dividerColor: AppColors.line,
    textTheme: const TextTheme(
      headlineSmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: AppColors.text,
        height: 1.2,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.text,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.text,
      ),
      bodyLarge: TextStyle(fontSize: 16, height: 1.55, color: AppColors.text),
      bodyMedium: TextStyle(fontSize: 14, height: 1.45, color: AppColors.text),
      bodySmall: TextStyle(fontSize: 12.5, color: AppColors.muted),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.paper,
      surfaceTintColor: Colors.transparent,
      foregroundColor: AppColors.text,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'Lato',
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.text,
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: AppColors.card,
      surfaceTintColor: Colors.transparent,
      indicatorColor: AppColors.inkSoft,
      height: 68,
      elevation: 0,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.ink,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(
          fontFamily: 'Lato',
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: AppColors.ink),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: AppColors.card,
      border: border,
      enabledBorder: border,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: AppColors.ink, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: AppColors.danger),
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      labelStyle: TextStyle(color: AppColors.muted),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.ink,
      contentTextStyle: TextStyle(fontFamily: 'Lato', color: Colors.white),
      actionTextColor: AppColors.brass,
    ),
  );
}
