import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';

import '../widgets/verre.dart';
import 'app_colors.dart';

/// Thème Deukeundo — charte « Marine & Coucher de soleil ».
///
/// Lexend pour les titres et les boutons, Inter pour le texte courant.
/// Fond gris bleuté clair, cartes blanches à filet bleu pâle, texte et
/// boutons marine, accents orange, rouge et jaune.
/// Hiérarchie typographique de la charte (page 04).
abstract final class Typo {
  /// Titre 1 — Lexend 600 · 44/52 : « Trouve ta coloc ».
  static const TextStyle titre1 = TextStyle(
    fontFamily: AppTheme.policeTitres,
    fontSize: 44,
    height: 52 / 44,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.5,
    color: AppColors.texte,
  );

  /// Titre 2 — Lexend 600 · 30/38 : « Chambres disponibles ».
  static const TextStyle titre2 = TextStyle(
    fontFamily: AppTheme.policeTitres,
    fontSize: 30,
    height: 38 / 30,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.25,
    color: AppColors.texte,
  );

  /// Titre 3 — Lexend 500 · 22/30 : « Détails du logement ».
  static const TextStyle titre3 = TextStyle(
    fontFamily: AppTheme.policeTitres,
    fontSize: 22,
    height: 30 / 22,
    fontWeight: FontWeight.w500,
    color: AppColors.texte,
  );

  /// Corps — Inter 400 · 16/24.
  static const TextStyle corps = TextStyle(
    fontFamily: AppTheme.policeTexte,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
    color: AppColors.texteDoux,
  );

  /// Légende — Inter 400 · 13/18 : « Publié par … ».
  static const TextStyle legende = TextStyle(
    fontFamily: AppTheme.policeTexte,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w400,
    color: AppColors.texteDoux,
  );

  /// Bouton — Lexend 600 · 16/20 : « Contacter ».
  static const TextStyle bouton = TextStyle(
    fontFamily: AppTheme.policeTitres,
    fontSize: 16,
    height: 20 / 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );
}

abstract final class AppTheme {
  /// Cartes (16 px), champs et boutons (12 px), petits éléments (6 px),
  /// comme dans le prototype Stitch.
  static const double rayon = 16;
  static const double rayonMoyen = 12;
  static const double rayonPetit = 6;

  /// Police des titres et des boutons.
  static const String policeTitres = 'Lexend';

  /// Police du texte courant.
  static const String policeTexte = 'Inter';

  static ThemeData get light {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: AppColors.bleuNuit,
      primary: AppColors.bleuNuit,
      onPrimary: Colors.white,
      secondary: AppColors.orange,
      tertiary: AppColors.jaune,
      surface: AppColors.surface,
      onSurface: AppColors.texte,
      error: AppColors.danger,
    );

    const TextStyle titre = TextStyle(
      fontFamily: policeTitres,
      color: AppColors.texte,
    );
    const TextStyle bouton = Typo.bouton;

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: policeTexte,
      scaffoldBackgroundColor: AppColors.fond,
      // Pages qui glissent depuis la droite avec un léger décalage de la
      // page précédente, comme sur iOS (et retour par glissement sur iOS).
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.fond,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.texte,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: Typo.titre3,
        iconTheme: IconThemeData(color: AppColors.texte, size: 22),
      ),
      textTheme: TextTheme(
        displayLarge: Typo.titre1,
        displayMedium: Typo.titre1,
        displaySmall: Typo.titre2,
        headlineSmall: Typo.titre3,
        titleLarge: titre.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
        titleMedium: titre.copyWith(
          fontSize: 15.5,
          fontWeight: FontWeight.w600,
          height: 1.3,
          letterSpacing: -0.1,
        ),
        bodyLarge: Typo.corps,
        bodyMedium: Typo.corps,
        bodySmall: Typo.legende,
        labelLarge: Typo.bouton,
        labelSmall: titre.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.texteEstompe,
          letterSpacing: 1.2,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        hintStyle: const TextStyle(
          fontFamily: policeTexte,
          color: AppColors.texteEstompe,
          fontSize: 16,
        ),
        prefixIconColor: AppColors.texteEstompe,
        suffixIconColor: AppColors.texteEstompe,
        border: _bordure(AppColors.bordureForte),
        enabledBorder: _bordure(AppColors.bordureForte),
        focusedBorder: _bordure(AppColors.bleuNuit, epaisseur: 1.5),
        errorBorder: _bordure(AppColors.danger),
        focusedErrorBorder: _bordure(AppColors.danger, epaisseur: 1.5),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.bleuNuit,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.bordure,
          disabledForegroundColor: AppColors.texteEstompe,
          minimumSize: const Size.fromHeight(48),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(rayonMoyen),
          ),
          textStyle: bouton,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.texte,
          backgroundColor: AppColors.surface,
          minimumSize: const Size.fromHeight(48),
          side: const BorderSide(color: AppColors.bordure),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(rayonMoyen),
          ),
          textStyle: bouton,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.lien,
          textStyle: bouton.copyWith(fontSize: 14),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: AppColors.texte),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: const Color(0x26003049),
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: Carte.forme(rayon: rayon),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.fondRetrait,
        selectedColor: AppColors.bleuNuit,
        labelStyle: const TextStyle(
          fontFamily: policeTexte,
          color: AppColors.texte,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: const TextStyle(
          fontFamily: policeTexte,
          color: Colors.white,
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
        checkColor: const WidgetStatePropertyAll<Color>(Colors.white),
        side: const BorderSide(color: AppColors.bordureForte, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll<Color>(Colors.white),
        trackColor: WidgetStateProperty.resolveWith<Color>(
          (Set<WidgetState> etats) => etats.contains(WidgetState.selected)
              ? AppColors.orange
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
        overlayColor: Color(0x14003049),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.orange,
        linearTrackColor: AppColors.bordure,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.bordure,
        thickness: 1,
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
        indicatorColor: AppColors.orange,
        dividerColor: AppColors.bordure,
        labelStyle: TextStyle(
          fontFamily: policeTitres,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: TextStyle(
          fontFamily: policeTitres,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.encre,
        contentTextStyle: const TextStyle(
          fontFamily: policeTexte,
          color: AppColors.blanc,
        ),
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
