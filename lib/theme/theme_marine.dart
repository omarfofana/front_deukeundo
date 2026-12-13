import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Couleurs des écrans d'accès (lancement, connexion, code SMS, profil),
/// d'après la charte : fond marine, texte blanc, texte secondaire bleu pâle,
/// champs blancs et bouton principal jaune à texte marine.
abstract final class CouleursMarine {
  /// Titres et liens : blanc sur marine.
  static const Color titre = AppColors.blanc;

  /// Texte courant.
  static const Color texte = AppColors.bleuBrume;

  /// Aides, mentions et indicateurs secondaires.
  static const Color estompe = AppColors.bleuBrume;

  /// Contour des cartes et cases non choisies (bleu pâle translucide).
  static const Color contour = Color(0x4DD9E4EA);

  /// Fond des cartes posées sur le marine.
  static const Color carte = Color(0x14FFFFFF);
}

/// Applique le thème marine à un écran d'accès et passe la barre d'état en
/// clair.
class FondMarine extends StatelessWidget {
  const FondMarine({super.key, required this.child});

  final Widget child;

  static ThemeData theme(ThemeData base) {
    const TextStyle texte = TextStyle(color: CouleursMarine.texte);
    final TextTheme textes = base.textTheme.apply(
      bodyColor: CouleursMarine.titre,
      displayColor: CouleursMarine.titre,
    );
    OutlineInputBorder bordure(Color couleur, [double epaisseur = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: couleur, width: epaisseur),
      );
    }

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.bleuNuit,
      colorScheme: base.colorScheme.copyWith(
        primary: AppColors.jaune,
        onPrimary: AppColors.encre,
        error: AppColors.jaune,
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.bleuNuit,
        selectionColor: Color(0x55FCBF49),
        selectionHandleColor: AppColors.jaune,
      ),
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: AppColors.bleuNuit,
        foregroundColor: CouleursMarine.titre,
        iconTheme: const IconThemeData(color: CouleursMarine.titre, size: 22),
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      textTheme: textes.copyWith(
        bodyLarge: textes.bodyLarge?.merge(texte),
        bodyMedium: textes.bodyMedium?.merge(texte),
        bodySmall: textes.bodySmall?.copyWith(color: CouleursMarine.estompe),
      ),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        fillColor: Colors.white,
        border: bordure(Colors.transparent),
        enabledBorder: bordure(Colors.transparent),
        focusedBorder: bordure(AppColors.jaune, 2),
        errorBorder: bordure(AppColors.jaune),
        focusedErrorBorder: bordure(AppColors.jaune, 2),
        errorStyle: const TextStyle(
          color: AppColors.jaune,
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: base.filledButtonTheme.style?.copyWith(
          backgroundColor: WidgetStateProperty.resolveWith<Color>(
            (Set<WidgetState> etats) => etats.contains(WidgetState.disabled)
                ? const Color(0x33FCBF49)
                : AppColors.jaune,
          ),
          foregroundColor: WidgetStateProperty.resolveWith<Color>(
            (Set<WidgetState> etats) => etats.contains(WidgetState.disabled)
                ? CouleursMarine.estompe
                : AppColors.encre,
          ),
          overlayColor: const WidgetStatePropertyAll<Color>(Color(0x14003049)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: base.textButtonTheme.style?.copyWith(
          foregroundColor: const WidgetStatePropertyAll<Color>(
            CouleursMarine.titre,
          ),
          overlayColor: const WidgetStatePropertyAll<Color>(Color(0x14FFFFFF)),
        ),
      ),
      checkboxTheme: base.checkboxTheme.copyWith(
        fillColor: WidgetStateProperty.resolveWith<Color>(
          (Set<WidgetState> etats) => etats.contains(WidgetState.selected)
              ? AppColors.jaune
              : Colors.transparent,
        ),
        checkColor: const WidgetStatePropertyAll<Color>(AppColors.encre),
        side: const BorderSide(color: CouleursMarine.estompe, width: 1.5),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: CouleursMarine.titre,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Theme(data: theme(Theme.of(context)), child: child),
    );
  }
}
