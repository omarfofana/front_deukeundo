import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Carte de base du design premium : surface claire, filet très fin, ombre
/// diffuse. À utiliser à la place d'un `Container` décoré à la main.
class SurfacePremium extends StatelessWidget {
  const SurfacePremium({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.rayon = 22,
    this.couleur = AppColors.surface,
    this.ombre = AppOmbres.douce,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double rayon;
  final Color couleur;
  final List<BoxShadow> ombre;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: couleur,
        borderRadius: BorderRadius.circular(rayon),
        border: Border.all(color: AppColors.bordure, width: 0.8),
        boxShadow: ombre,
      ),
      child: child,
    );
  }
}

/// Bouton rond translucide, posé sur une photo ou un fond sombre.
class BoutonRond extends StatelessWidget {
  const BoutonRond({
    super.key,
    required this.icone,
    this.taille = 40,
    this.couleurIcone = AppColors.texte,
    this.fond = AppColors.surface,
    this.onTap,
    this.semantique,
  });

  final IconData icone;
  final double taille;
  final Color couleurIcone;
  final Color fond;
  final VoidCallback? onTap;
  final String? semantique;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      label: semantique,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: taille,
          height: taille,
          decoration: BoxDecoration(
            color: fond,
            shape: BoxShape.circle,
            boxShadow: AppOmbres.douce,
          ),
          child: Icon(icone, size: taille * 0.47, color: couleurIcone),
        ),
      ),
    );
  }
}

/// Petite icône dans un carré arrondi teinté, pour les listes et menus.
class PastilleIcone extends StatelessWidget {
  const PastilleIcone({
    super.key,
    required this.icone,
    this.couleur = AppColors.bleuNuit,
    this.fond = AppColors.fondRetrait,
    this.taille = 38,
  });

  final IconData icone;
  final Color couleur;
  final Color fond;
  final double taille;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: taille,
      height: taille,
      decoration: BoxDecoration(
        color: fond,
        borderRadius: BorderRadius.circular(taille * 0.32),
      ),
      child: Icon(icone, size: taille * 0.5, color: couleur),
    );
  }
}
