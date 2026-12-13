import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Déclinaisons du logo prévues par la charte.
enum VarianteLogo {
  /// Symbole couleur, sur fond clair.
  tuile,

  /// Symbole couleur, sur fond clair (alias historique).
  symboleSombre,

  /// Symbole couleur, sur fond marine : la charte garde le D en couleur.
  symboleClair,
}

/// Le symbole Deukeundo : le D aux trois pétales (rouge, orange, jaune).
class LogoDeukendo extends StatelessWidget {
  const LogoDeukendo({
    super.key,
    this.taille = 56,
    this.variante = VarianteLogo.tuile,
  });

  /// Hauteur du symbole ; la largeur suit ses proportions (346 × 408).
  final double taille;
  final VarianteLogo variante;

  static const double _ratio = 346 / 408;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/logo/symbole.svg',
      height: taille,
      width: taille * _ratio,
      semanticsLabel: 'Deukeundo',
    );
  }
}

/// Le logo empilé de la charte : le D aux trois pétales au-dessus de
/// « deukeundo » en blanc. Version inversée, pour les fonds marine.
///
/// `taille` donne la hauteur ; la largeur suit ses proportions (927 × 585).
class LogoDeukendoEmpile extends StatelessWidget {
  const LogoDeukendoEmpile({super.key, this.taille = 110});

  final double taille;

  static const double _ratio = 927 / 585;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/logo/empile_clair.svg',
      height: taille,
      width: taille * _ratio,
      semanticsLabel: 'Deukeundo',
    );
  }
}

/// Le logo horizontal : le D sert de première lettre de « Deukeundo ».
///
/// `taille` donne la hauteur du logo ; la largeur suit ses proportions
/// (1172 × 404). `surFondSombre` choisit la version à texte blanc.
class LogoDeukendoComplet extends StatelessWidget {
  const LogoDeukendoComplet({
    super.key,
    this.taille = 44,
    this.surFondSombre = false,
  });

  final double taille;
  final bool surFondSombre;

  static const double _ratio = 1172 / 404;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      surFondSombre ? 'assets/logo/blanc.svg' : 'assets/logo/principal.svg',
      height: taille,
      width: taille * _ratio,
      semanticsLabel: 'Deukeundo',
    );
  }
}
