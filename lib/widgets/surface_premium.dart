import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'verre.dart';
import 'animations.dart';

/// Carte de base : fond blanc, coins continus de 16 px, ombre douce et bord
/// translucide (voir [Carte]). À utiliser à la place d'un `Container`
/// décoré à la main.
class SurfacePremium extends StatelessWidget {
  const SurfacePremium({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.rayon = 16,
    this.couleur = AppColors.surface,
    this.ombre = const <BoxShadow>[],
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
      decoration: Carte.fond(rayon: rayon, couleur: couleur),
      foregroundDecoration: Carte.bord(rayon: rayon),
      child: child,
    );
  }
}

/// Bouton rond de 40 px en verre liquide (en-têtes, photos).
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
    return Pression(
      echelle: 0.9,
      child: Semantics(
        button: onTap != null,
        label: semantique,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: fond == AppColors.surface
              // Par défaut : bouton en verre liquide.
              ? Verre(
                  forme: const CircleBorder(),
                  child: SizedBox(
                    width: taille,
                    height: taille,
                    child: IconeRebond(
                      child: Icon(
                        icone,
                        key: ValueKey<IconData>(icone),
                        size: taille * 0.5,
                        color: couleurIcone,
                      ),
                    ),
                  ),
                )
              : Container(
                  width: taille,
                  height: taille,
                  decoration: BoxDecoration(
                    color: fond,
                    shape: BoxShape.circle,
                  ),
                  child: IconeRebond(
                    child: Icon(
                      icone,
                      key: ValueKey<IconData>(icone),
                      size: taille * 0.5,
                      color: couleurIcone,
                    ),
                  ),
                ),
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
