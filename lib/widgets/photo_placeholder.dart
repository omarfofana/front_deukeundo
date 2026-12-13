import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Emplacement de photo d'annonce, en attendant le stockage des images.
///
/// Plutôt qu'un dégradé vide, une petite scène de Dakar en aplats d'une seule
/// teinte de la charte : ciel, soleil bas, toits plats, minaret, palmier.
/// Chaque annonce garde la même scène, tirée de [teinte].
class PhotoPlaceholder extends StatelessWidget {
  const PhotoPlaceholder({
    super.key,
    this.hauteur = 160,
    this.rayon = 16,
    this.icone = Icons.add_photo_alternate_outlined,
    this.etiquette,
    this.teinte = 0,
    this.image,
  });

  final double hauteur;
  final double rayon;

  /// Icône affichée avec [etiquette] (emplacement d'ajout de photo).
  final IconData icone;
  final String? etiquette;

  /// Choisit la teinte et la composition de la scène.
  final int teinte;

  /// Photo réelle (chemin d'asset) affichée par-dessus la scène, avec un
  /// fondu à l'arrivée. La scène reste visible pendant le chargement ou si
  /// l'image est introuvable.
  final String? image;

  @override
  Widget build(BuildContext context) {
    final _Teinte t = _Teinte.toutes[teinte % _Teinte.toutes.length];
    return ClipRRect(
      borderRadius: BorderRadius.circular(rayon),
      child: SizedBox(
        height: hauteur,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            CustomPaint(painter: _Scene(t, teinte)),
            if (image != null) _Photo(image!),
            if (etiquette != null)
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(icone, size: 14, color: AppColors.texteDoux),
                      const SizedBox(width: 5),
                      Text(
                        etiquette!,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.texteDoux,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Une teinte de scène : ciel (haut, bas), soleil, plan lointain, premier plan.
class _Teinte {
  const _Teinte(this.cielHaut, this.cielBas, this.soleil, this.loin, this.pres);

  final Color cielHaut;
  final Color cielBas;
  final Color soleil;
  final Color loin;
  final Color pres;

  // Couleurs pleines de la charte, du ciel au premier plan.
  static const List<_Teinte> toutes = <_Teinte>[
    // Jaune — fin de matinée.
    _Teinte(
      AppColors.blanc,
      AppColors.grisClair,
      AppColors.jaune,
      AppColors.jaune,
      AppColors.orange,
    ),
    // Orange — coucher de soleil.
    _Teinte(
      AppColors.jaune,
      AppColors.orange,
      AppColors.bleuBrume,
      AppColors.rouge,
      AppColors.bleuNuit,
    ),
    // Rouge — crépuscule.
    _Teinte(
      AppColors.grisClair,
      AppColors.jaune,
      AppColors.blanc,
      AppColors.orange,
      AppColors.rouge,
    ),
    // Marine — matin sur la corniche.
    _Teinte(
      AppColors.blanc,
      AppColors.bleuBrume,
      AppColors.jaune,
      AppColors.grisBleu,
      AppColors.bleuNuit,
    ),
  ];
}

class _Scene extends CustomPainter {
  const _Scene(this.t, this.graine);

  final _Teinte t;
  final int graine;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final math.Random r = math.Random(graine * 7919 + 17);
    final Rect tout = Offset.zero & size;

    // Ciel.
    canvas.drawRect(
      tout,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[t.cielHaut, t.cielBas],
        ).createShader(tout),
    );

    // Soleil bas, à demi caché par la ville.
    final double rayonSoleil = math.min(w, h) * 0.16;
    final double xSoleil = w * (0.55 + r.nextDouble() * 0.25);
    canvas.drawCircle(
      Offset(xSoleil, h * 0.52),
      rayonSoleil,
      Paint()..color = t.soleil,
    );

    // Plan lointain : immeubles hauts et un minaret.
    final Paint loin = Paint()..color = t.loin;
    double x = -w * 0.02;
    final int minaret = 1 + r.nextInt(3);
    int i = 0;
    while (x < w) {
      final double largeur = w * (0.07 + r.nextDouble() * 0.09);
      final double haut = h * (0.38 + r.nextDouble() * 0.2);
      canvas.drawRect(Rect.fromLTRB(x, h - haut, x + largeur, h), loin);
      if (i == minaret) {
        final double cx = x + largeur / 2;
        final double tour = largeur * 0.22;
        final double sommet = h - haut - h * 0.2;
        canvas.drawRect(
          Rect.fromLTRB(cx - tour, sommet, cx + tour, h - haut + 1),
          loin,
        );
        canvas.drawCircle(Offset(cx, sommet), tour * 1.15, loin);
        canvas.drawRect(
          Rect.fromLTRB(cx - 0.6, sommet - tour * 2.6, cx + 0.6, sommet),
          loin,
        );
      }
      x += largeur + w * 0.01;
      i++;
    }

    // Premier plan : toits plats, citernes, fenêtres claires.
    final Paint pres = Paint()..color = t.pres;
    final Paint fenetre = Paint()..color = t.cielBas.withValues(alpha: 0.75);
    x = -w * 0.03;
    while (x < w) {
      final double largeur = w * (0.12 + r.nextDouble() * 0.12);
      final double haut = h * (0.2 + r.nextDouble() * 0.16);
      final double toit = h - haut;
      canvas.drawRect(Rect.fromLTRB(x, toit, x + largeur, h), pres);
      if (r.nextBool()) {
        // Citerne sur le toit.
        final double c = largeur * 0.18;
        canvas.drawRect(
          Rect.fromLTWH(x + largeur * 0.62, toit - c * 0.7, c, c * 0.7),
          pres,
        );
      }
      // Rangées de fenêtres.
      final double fw = math.max(2, largeur * 0.12);
      final double fh = fw * 1.3;
      for (double fy = toit + fh; fy < h - fh * 1.5; fy += fh * 2.2) {
        for (double fx = x + fw; fx < x + largeur - fw * 1.5; fx += fw * 2.2) {
          if (r.nextDouble() < 0.55) {
            canvas.drawRect(Rect.fromLTWH(fx, fy, fw, fh), fenetre);
          }
        }
      }
      x += largeur;
    }

    // Palmier.
    final double base = w * (r.nextBool() ? 0.14 : 0.86);
    final double hauteurPalmier = h * 0.62;
    final Offset tete = Offset(base + w * 0.03, h - hauteurPalmier);
    final Paint tronc = Paint()
      ..color = t.pres
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2, w * 0.012)
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()
        ..moveTo(base, h)
        ..quadraticBezierTo(
          base - w * 0.02,
          h - hauteurPalmier * 0.5,
          tete.dx,
          tete.dy,
        ),
      tronc,
    );
    final Paint palme = Paint()..color = t.pres;
    final double longueur = math.min(w, h) * 0.2;
    for (final double angle in <double>[-2.7, -2.1, -1.5, -0.9, -0.35]) {
      final Offset bout =
          tete + Offset(math.cos(angle), math.sin(angle) + 0.55) * longueur;
      final Offset milieu =
          tete +
          Offset(math.cos(angle), math.sin(angle) - 0.15) * longueur * 0.6;
      final Offset normale =
          Offset(-math.sin(angle), math.cos(angle)) * longueur * 0.09;
      canvas.drawPath(
        Path()
          ..moveTo(tete.dx, tete.dy)
          ..quadraticBezierTo(
            milieu.dx + normale.dx,
            milieu.dy + normale.dy,
            bout.dx,
            bout.dy,
          )
          ..quadraticBezierTo(
            milieu.dx - normale.dx,
            milieu.dy - normale.dy,
            tete.dx,
            tete.dy,
          ),
        palme,
      );
    }
  }

  @override
  bool shouldRepaint(_Scene ancien) => ancien.t != t || ancien.graine != graine;
}

/// Photo d'annonce en `cover`, décodée à la taille utile et révélée en fondu.
class _Photo extends StatelessWidget {
  const _Photo(this.chemin);

  final String chemin;

  @override
  Widget build(BuildContext context) {
    final double ratio = MediaQuery.maybeDevicePixelRatioOf(context) ?? 2;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final int? largeur = c.maxWidth.isFinite
            ? (c.maxWidth * ratio).round()
            : null;
        return Image.asset(
          chemin,
          fit: BoxFit.cover,
          cacheWidth: largeur,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
          frameBuilder: (_, Widget enfant, int? image, bool synchrone) {
            if (synchrone) return enfant;
            return AnimatedOpacity(
              opacity: image == null ? 0 : 1,
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeOut,
              child: enfant,
            );
          },
        );
      },
    );
  }
}
