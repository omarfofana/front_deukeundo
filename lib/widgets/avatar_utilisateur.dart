import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'format.dart';

/// Avatar à initiales, en attendant les photos de profil du serveur.
///
/// La teinte de fond découle du nom, pour que chaque personne garde la même
/// couleur partout dans l'application.
class AvatarUtilisateur extends StatelessWidget {
  const AvatarUtilisateur({
    super.key,
    required this.nom,
    this.taille = 44,
    this.verifie = false,
    this.anneau = false,
  });

  final String nom;
  final double taille;

  /// Affiche une pastille de vérification en bas à droite.
  final bool verifie;

  /// Entoure l'avatar d'un fin anneau doré.
  final bool anneau;

  /// Fond et initiales, d'après les contrastes de la charte : blanc sur
  /// marine ou rouge, marine sur orange ou jaune.
  static const List<(Color, Color)> _teintes = <(Color, Color)>[
    (AppColors.bleuNuit, AppColors.blanc),
    (AppColors.rouge, AppColors.blanc),
    (AppColors.orange, AppColors.bleuNuit),
    (AppColors.jaune, AppColors.bleuNuit),
  ];

  @override
  Widget build(BuildContext context) {
    final (Color fond, Color initialesCouleur) =
        _teintes[nom.codeUnits.fold<int>(0, (int a, int b) => a + b) %
            _teintes.length];

    final Widget disque = Container(
      width: taille,
      height: taille,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: fond, shape: BoxShape.circle),
      child: Text(
        initiales(nom),
        style: TextStyle(
          fontFamily: 'Lexend',
          color: initialesCouleur,
          fontSize: taille * 0.36,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    return SizedBox(
      width: taille + (anneau ? 8 : 0),
      height: taille + (anneau ? 8 : 0),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: <Widget>[
          if (anneau)
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.jaune, width: 2),
              ),
            ),
          disque,
          if (verifie)
            Positioned(
              right: anneau ? 2 : -1,
              bottom: anneau ? 2 : -1,
              child: Container(
                width: taille * 0.32,
                height: taille * 0.32,
                decoration: BoxDecoration(
                  color: AppColors.jaune,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.surface, width: 2),
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: taille * 0.18,
                  color: AppColors.bleuNuit,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
