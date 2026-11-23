import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Emplacement de photo d'annonce, en attendant le stockage des images.
///
/// Un dégradé doux, avec la silhouette d'un toit en filigrane, plutôt qu'un
/// gris plat : la carte garde de la tenue même sans vraie photo.
class PhotoPlaceholder extends StatelessWidget {
  const PhotoPlaceholder({
    super.key,
    this.hauteur = 160,
    this.rayon = 16,
    this.icone = Icons.photo_outlined,
    this.etiquette,
    this.teinte = 0,
  });

  final double hauteur;
  final double rayon;
  final IconData icone;
  final String? etiquette;

  /// Index dans [AppColors.teintesPhoto], pour varier d'une carte à l'autre.
  final int teinte;

  @override
  Widget build(BuildContext context) {
    final List<Color> couleurs =
        AppColors.teintesPhoto[teinte % AppColors.teintesPhoto.length];
    return ClipRRect(
      borderRadius: BorderRadius.circular(rayon),
      child: Container(
        height: hauteur,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: couleurs,
          ),
        ),
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: CustomPaint(painter: _Filigrane(couleurs.last)),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    icone,
                    size: 26,
                    color: AppColors.encre.withValues(alpha: 0.28),
                  ),
                  if (etiquette != null) ...<Widget>[
                    const SizedBox(height: 6),
                    Text(
                      etiquette!,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.encre.withValues(alpha: 0.4),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Grand toit stylisé en filigrane, rappel discret du logo.
class _Filigrane extends CustomPainter {
  const _Filigrane(this.couleur);

  final Color couleur;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.shortestSide;
    final Paint trait = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.07
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final double cx = size.width * 0.82;
    final double cy = size.height * 0.62;
    canvas.drawPath(
      Path()
        ..moveTo(cx - s * 0.6, cy + s * 0.35)
        ..lineTo(cx, cy - s * 0.2)
        ..lineTo(cx + s * 0.6, cy + s * 0.35),
      trait,
    );
    canvas.drawCircle(
      Offset(size.width * 0.12, size.height * 0.15),
      s * 0.5,
      Paint()..color = Colors.white.withValues(alpha: 0.12),
    );
  }

  @override
  bool shouldRepaint(_Filigrane oldDelegate) => oldDelegate.couleur != couleur;
}
