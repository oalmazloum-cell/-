import 'package:material_ui/material_ui.dart';

/// All brand colors of "حسابي". Use these only — never hard-code colors.
abstract final class AppColors {
  static const background = Color(0xFF07060B);
  static const card = Color(0xFF14121C);
  static const surfaceRaised = Color(0xFF16141F);
  static const border = Color(0xFF2C2940);
  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFFA9A6B8);

  static const green = Color(0xFF00E38C);
  static const red = Color(0xFFFF2D55);
  static const blue = Color(0xFF2F6BFF);
  static const purple = Color(0xFF8B3DFF);
  static const yellow = Color(0xFFFFB800);
  static const orange = Color(0xFFFF5A1F);

  static const cyan = Color(0xFF00B4D8);
  static const deepBlue = Color(0xFF2F5BFF);
}

/// Brand gradients.
abstract final class AppGradients {
  /// Total-debts card on the home screen.
  static const totalDebts = LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: [AppColors.green, AppColors.cyan, AppColors.deepBlue],
  );

  /// The microphone button.
  static const mic = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.yellow, AppColors.orange, AppColors.red],
  );

  /// Main card on the customer web page (kept here for consistency).
  static const customerCard = LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: [AppColors.red, AppColors.orange, AppColors.purple],
  );

  /// App logo ("ح") badge.
  static const logo = LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: [AppColors.green, AppColors.deepBlue],
  );
}

/// Corner radii (18–26 px per the design identity).
abstract final class AppRadii {
  static const double small = 18;
  static const double medium = 22;
  static const double large = 26;
}

/// Minimum touch target size.
const double kMinTapSize = 48;

abstract final class AppTheme {
  static const fontFamily = 'Cairo';

  /// Cairo has no ₪ glyph, so it comes from this bundled fallback font.
  static const fontFallback = ['ShekelSign'];

  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: AppColors.green,
      onPrimary: AppColors.background,
      secondary: AppColors.blue,
      onSecondary: AppColors.textPrimary,
      error: AppColors.red,
      onError: AppColors.textPrimary,
      surface: AppColors.card,
      onSurface: AppColors.textPrimary,
      surfaceContainerHighest: AppColors.surfaceRaised,
      outline: AppColors.border,
    );

    const textTheme = TextTheme(
      displayLarge: TextStyle(fontSize: 44, fontWeight: FontWeight.w900),
      displayMedium: TextStyle(fontSize: 36, fontWeight: FontWeight.w900),
      headlineMedium: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
      titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: AppColors.textSecondary,
      ),
      labelLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
    );

    final roundedLarge = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadii.medium),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: fontFamily,
      fontFamilyFallback: fontFallback,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      textTheme: textTheme.apply(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFallback,
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      iconTheme: const IconThemeData(color: AppColors.textPrimary),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: AppColors.textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.medium),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(kMinTapSize, 52),
          shape: roundedLarge,
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(kMinTapSize, kMinTapSize),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceRaised,
        hintStyle: const TextStyle(color: AppColors.textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.small),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.small),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.small),
          borderSide: const BorderSide(color: AppColors.green, width: 1.5),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 2,
        extendedTextStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.medium),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surfaceRaised,
        contentTextStyle: const TextStyle(
          fontFamily: fontFamily,
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.small),
        ),
      ),
    );
  }
}
