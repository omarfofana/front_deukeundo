import 'package:material_ui/material_ui.dart';

/// Charte graphique Deukeundo — « Marine & Coucher de soleil ».
///
/// Les couleurs viennent de la charte (marine, rouge, orange, jaune, gris
/// clair, et les utilitaires blanc, bleu pâle, gris bleu, noir). Proportions :
/// 50 % gris clair (fond des écrans), 15 % blanc (cartes), 25 % marine (texte,
/// titres, boutons), 10 % accents — une seule couleur chaude par bloc.
///
/// Les noms de ces tokens sont stables : changer une valeur ici restyle toute
/// l'application sans toucher aux écrans.
abstract final class AppColors {
  // --- Palette de la charte -----------------------------------------------
  /// Marine #003049 : nom du logo, titres, boutons.
  static const Color bleuNuit = Color(0xFF003049);

  /// Rouge #D62828 : branche du D, texte d'accent.
  static const Color rouge = Color(0xFFD62828);

  /// Orange #F77F00 : courbe du D, accent principal. Jamais de texte blanc
  /// dessus (contraste 2,6:1).
  static const Color orange = Color(0xFFF77F00);

  /// Jaune #FCBF49 : base du D, mises en avant (texte marine dessus).
  static const Color jaune = Color(0xFFFCBF49);

  /// Blanc : cartes et zones de lecture.
  static const Color blanc = Color(0xFFFFFFFF);

  /// Bleu pâle #D9E4EA : fonds de sections, états survolés, texte
  /// secondaire sur marine.
  static const Color bleuBrume = Color(0xFFD9E4EA);

  /// Gris bleu #4F5D66 : texte secondaire.
  static const Color grisBleu = Color(0xFF4F5D66);

  /// Noir #141414 : impression une couleur.
  static const Color noir = Color(0xFF141414);

  /// Gris clair #EEF1F4 : fond doux des écrans.
  static const Color grisClair = Color(0xFFEEF1F4);

  /// Contour des champs de saisie.
  static const Color contour = Color(0xFFB8C4CC);

  // --- Rôles --------------------------------------------------------------
  /// Accent secondaire : l'orange.
  static const Color sarcelle = orange;

  /// Repères et icônes d'accent : le marine.
  static const Color bleu = bleuNuit;

  /// Texte posé sur le jaune ou l'orange : le marine.
  static const Color encre = bleuNuit;

  /// Mise en avant en texte sur fond clair : le marine (le jaune n'est pas
  /// lisible en texte sur gris clair ou blanc).
  static const Color or = bleuNuit;

  /// Mention « Nouveau » : le rouge, texte d'accent.
  static const Color sarcelleProfond = rouge;

  /// Liens : le marine, lisible sur gris clair comme sur blanc.
  static const Color lien = bleuNuit;

  // --- Surfaces et texte --------------------------------------------------
  /// Fond général des écrans : le gris bleuté clair.
  static const Color fond = grisClair;

  /// Fond secondaire : le bleu pâle (puces, encadrés, segments).
  static const Color fondRetrait = bleuBrume;

  /// Cartes et feuilles posées sur le fond : le blanc.
  static const Color surface = blanc;

  /// Contour des cartes et des puces : le bleu pâle.
  static const Color bordure = bleuBrume;

  /// Contour des champs de saisie.
  static const Color bordureForte = contour;

  static const Color texte = bleuNuit;
  static const Color texteDoux = grisBleu;
  static const Color texteEstompe = grisBleu;

  // --- États --------------------------------------------------------------
  /// Vert de réussite (en ligne, validé).
  static const Color succes = Color(0xFF1B6B4A);
  static const Color danger = rouge;
}

/// Ombres douces et diffuses, teintées de marine.
abstract final class AppOmbres {
  static const List<BoxShadow> douce = <BoxShadow>[
    BoxShadow(color: Color(0x0A003049), blurRadius: 18, offset: Offset(0, 4)),
  ];

  static const List<BoxShadow> elevee = <BoxShadow>[
    BoxShadow(color: Color(0x12003049), blurRadius: 28, offset: Offset(0, 10)),
  ];

  static const List<BoxShadow> bouton = <BoxShadow>[];
}
