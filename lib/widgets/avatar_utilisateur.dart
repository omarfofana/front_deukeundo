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

  static const List<List<Color>> _teintes = <List<Color>>[
    <Color>[Color(0xFF2F5878), Color(0xFF1E3D59)],
    <Color>[Color(0xFF35B2A3), Color(0xFF1F7A6F)],
    <Color>[Color(0xFFFF8A63), Color(0xFFE2582E)],
    <Color>[Color(0xFF5E7489), Color(0xFF34495C)],
  ];

  @override
  Widget build(BuildContext context) {
    final List<Color> couleurs =
        _teintes[nom.codeUnits.fold<int>(0, (int a, int b) => a + b) %
            _teintes.length];

    final Widget disque = Container(
      width: taille,
      height: taille,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: couleurs,
        ),
      ),
      child: Text(
        initiales(nom),
        style: TextStyle(
          color: Colors.white,
          fontSize: taille * 0.36,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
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
                  color: AppColors.sarcelle,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.surface, width: 2),
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: taille * 0.18,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
