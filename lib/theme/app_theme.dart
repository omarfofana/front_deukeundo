import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Thème Deukendo premium : fond papier, encre bleu nuit, accents rares.
///
/// Typographie serrée et contrastée, rayons généreux, bordures à peine
/// visibles relayées par des ombres très diffuses.
abstract final class AppTheme {
  static const double rayon = 22;
  static const double rayonMoyen = 16;
  static const double rayonPetit = 12;

  static ThemeData get light {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: AppColors.bleuNuit,
      primary: AppColors.bleuNuit,
      onPrimary: AppColors.creme,
      secondary: AppColors.sarcelle,
      tertiary: AppColors.jaune,
      surface: AppColors.surface,
      onSurface: AppColors.texte,
      error: AppColors.danger,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.fond,
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.fond,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.texte,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: AppColors.texte,
          fontSize: 16,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        iconTheme: IconThemeData(color: AppColors.texte, size: 22),
      ),
      textTheme: const TextTheme(
        displayMedium: TextStyle(
          fontSize: 40,
          fontWeight: FontWeight.w800,
          color: AppColors.texte,
          height: 1.05,
          letterSpacing: -1.8,
        ),
        displaySmall: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w800,
          color: AppColors.texte,
          height: 1.1,
          letterSpacing: -1.3,
        ),
        headlineSmall: TextStyle(
          fontSize: 23,
          fontWeight: FontWeight.w800,
          color: AppColors.texte,
          height: 1.2,
          letterSpacing: -0.8,
        ),
        titleLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.texte,
          letterSpacing: -0.4,
        ),
        titleMedium: TextStyle(
          fontSize: 15.5,
          fontWeight: FontWeight.w700,
          color: AppColors.texte,
          letterSpacing: -0.3,
          height: 1.3,
        ),
        bodyLarge: TextStyle(
          fontSize: 15.5,
          color: AppColors.texteDoux,
          height: 1.55,
          letterSpacing: -0.1,
        ),
        bodyMedium: TextStyle(
          fontSize: 14.5,
          color: AppColors.texteDoux,
          height: 1.55,
          letterSpacing: -0.1,
        ),
        bodySmall: TextStyle(
          fontSize: 12.5,
          color: AppColors.texteEstompe,
          height: 1.4,
        ),
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
        ),
        labelSmall: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.texteEstompe,
          letterSpacing: 1.2,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        hintStyle: const TextStyle(
          color: AppColors.texteEstompe,
          fontSize: 14.5,
        ),
        prefixIconColor: AppColors.texteEstompe,
        suffixIconColor: AppColors.texteEstompe,
        border: _bordure(AppColors.bordure),
        enabledBorder: _bordure(AppColors.bordure),
        focusedBorder: _bordure(AppColors.bleuNuit, epaisseur: 1.4),
        errorBorder: _bordure(AppColors.danger),
        focusedErrorBorder: _bordure(AppColors.danger, epaisseur: 1.4),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.bleuNuit,
          foregroundColor: AppColors.creme,
          disabledBackgroundColor: AppColors.bordure,
          minimumSize: const Size.fromHeight(56),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(rayonMoyen),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.texte,
          backgroundColor: AppColors.surface,
          minimumSize: const Size.fromHeight(56),
          side: const BorderSide(color: AppColors.bordureForte),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(rayonMoyen),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.sarcelleProfond,
          textStyle: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.1,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: AppColors.texte),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: const Color(0x260F2234),
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(rayon),
          side: const BorderSide(color: AppColors.bordure, width: 0.8),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.fondRetrait,
        selectedColor: AppColors.bleuNuit,
        labelStyle: const TextStyle(
          color: AppColors.texte,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color>(
          (Set<WidgetState> etats) => etats.contains(WidgetState.selected)
              ? AppColors.bleuNuit
              : Colors.transparent,
        ),
        checkColor: const WidgetStatePropertyAll<Color>(AppColors.creme),
        side: const BorderSide(color: AppColors.bordureForte, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll<Color>(Colors.white),
        trackColor: WidgetStateProperty.resolveWith<Color>(
          (Set<WidgetState> etats) => etats.contains(WidgetState.selected)
              ? AppColors.sarcelle
              : AppColors.bordureForte,
        ),
        trackOutlineColor: const WidgetStatePropertyAll<Color>(
          Colors.transparent,
        ),
      ),
      radioTheme: const RadioThemeData(
        fillColor: WidgetStatePropertyAll<Color>(AppColors.bleuNuit),
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: AppColors.bleuNuit,
        inactiveTrackColor: AppColors.bordure,
        thumbColor: AppColors.bleuNuit,
        trackHeight: 3,
        overlayColor: Color(0x141E3D59),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.sarcelle,
        linearTrackColor: AppColors.bordure,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.bordure,
        thickness: 0.8,
        space: 1,
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: AppColors.texteDoux,
        contentPadding: EdgeInsets.symmetric(horizontal: 18),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.bleuNuit,
        unselectedItemColor: AppColors.texteEstompe,
        elevation: 0,
      ),
      tabBarTheme: const TabBarThemeData(
        labelColor: AppColors.texte,
        unselectedLabelColor: AppColors.texteEstompe,
        indicatorColor: AppColors.bleuNuit,
        dividerColor: AppColors.bordure,
        labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        unselectedLabelStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.encre,
        contentTextStyle: const TextStyle(color: AppColors.creme),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(rayonPetit),
        ),
      ),
    );
  }

  static OutlineInputBorder _bordure(Color couleur, {double epaisseur = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(rayonMoyen),
      borderSide: BorderSide(color: couleur, width: epaisseur),
    );
  }
}
