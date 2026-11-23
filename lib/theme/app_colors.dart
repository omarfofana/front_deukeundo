import 'package:material_ui/material_ui.dart';

/// Charte graphique Deukendo — édition premium.
///
/// Les six couleurs de marque restent la base. Autour d'elles : des fonds
/// plus lumineux, des bordures plus fines, une encre plus profonde, et
/// quelques dégradés très retenus réservés aux surfaces bleu nuit.
abstract final class AppColors {
  // --- Couleurs de marque -------------------------------------------------
  static const Color bleuNuit = Color(0xFF1E3D59);
  static const Color jaune = Color(0xFFFFC13B);
  static const Color orange = Color(0xFFFF6E40);
  static const Color creme = Color(0xFFF5F0E1);
  static const Color sarcelle = Color(0xFF2A9D8F);
  static const Color bleuBrume = Color(0xFFBFD7E5);

  // --- Déclinaisons -------------------------------------------------------
  /// Encre presque noire, pour les titres et les surfaces les plus denses.
  static const Color encre = Color(0xFF0F2234);
  static const Color bleuNuitProfond = Color(0xFF152C40);
  static const Color bleuNuitClair = Color(0xFF2F5878);

  /// Or doux : le jaune de la charte, assagi pour le texte sur fond clair.
  static const Color or = Color(0xFFC8921A);
  static const Color sarcelleProfond = Color(0xFF1F7A6F);

  static const Color jauneVoile = Color(0xFFFFF6E2);
  static const Color orangeVoile = Color(0xFFFFEEE7);
  static const Color sarcelleVoile = Color(0xFFE7F4F2);
  static const Color bleuBrumeVoile = Color(0xFFEEF4F8);

  // --- Surfaces et texte --------------------------------------------------
  /// Fond général : un crème plus lumineux, plus « papier ».
  static const Color fond = Color(0xFFF8F5EE);

  /// Fond secondaire, pour les zones en retrait (champs, segments).
  static const Color fondRetrait = Color(0xFFF1ECE1);

  /// Cartes et feuilles posées sur le fond.
  static const Color surface = Color(0xFFFFFEFB);

  /// Bordures très fines, presque invisibles.
  static const Color bordure = Color(0xFFEAE4D6);
  static const Color bordureForte = Color(0xFFDCD4C2);

  static const Color texte = encre;
  static const Color texteDoux = Color(0xFF5B6B7C);
  static const Color texteEstompe = Color(0xFF98A5B2);

  // --- États --------------------------------------------------------------
  static const Color succes = sarcelle;
  static const Color alerte = jaune;
  static const Color danger = orange;

  // --- Dégradés -----------------------------------------------------------
  /// Bleu nuit profond, légèrement éclairé en haut à gauche.
  static const LinearGradient degradeNuit = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[Color(0xFF26496A), bleuNuit, encre],
    stops: <double>[0, 0.45, 1],
  );

  /// Voile utilisé sur les photos pour lire le texte posé dessus.
  static const LinearGradient voilePhoto = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[Color(0x00000000), Color(0x00000000), Color(0x8C0F2234)],
    stops: <double>[0, 0.45, 1],
  );

  /// Teintes des emplacements photo, pour varier d'une carte à l'autre.
  static const List<List<Color>> teintesPhoto = <List<Color>>[
    <Color>[Color(0xFFD9E6EE), Color(0xFFB7CEDD)],
    <Color>[Color(0xFFEDE3CF), Color(0xFFDCCBA8)],
    <Color>[Color(0xFFD5EAE6), Color(0xFFA9D2CB)],
    <Color>[Color(0xFFF1DCD2), Color(0xFFE2BBA9)],
  ];
}

/// Ombres douces et diffuses : elles détachent sans alourdir.
abstract final class AppOmbres {
  static const List<BoxShadow> douce = <BoxShadow>[
    BoxShadow(color: Color(0x0A0F2234), blurRadius: 2, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x0F0F2234), blurRadius: 24, offset: Offset(0, 8)),
  ];

  static const List<BoxShadow> elevee = <BoxShadow>[
    BoxShadow(color: Color(0x0D0F2234), blurRadius: 4, offset: Offset(0, 2)),
    BoxShadow(color: Color(0x1A0F2234), blurRadius: 40, offset: Offset(0, 18)),
  ];

  static const List<BoxShadow> bouton = <BoxShadow>[
    BoxShadow(color: Color(0x331E3D59), blurRadius: 20, offset: Offset(0, 10)),
  ];
}
