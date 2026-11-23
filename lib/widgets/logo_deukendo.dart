import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Déclinaisons du logo prévues par la charte.
enum VarianteLogo {
  /// Tuile bleu nuit, toit jaune, deux personnes colorées.
  tuile,

  /// Symbole seul, monochrome bleu nuit, sur fond clair.
  symboleSombre,

  /// Symbole seul, monochrome crème, sur fond bleu nuit.
  symboleClair,
}

/// Le symbole Deukendo : un toit abritant deux personnes.
///
/// Dessiné en code plutôt qu'importé en image, pour rester net à toutes les
/// tailles et pouvoir changer de déclinaison sans nouvel asset.
class LogoDeukendo extends StatelessWidget {
  const LogoDeukendo({
    super.key,
    this.taille = 56,
    this.variante = VarianteLogo.tuile,
  });

  final double taille;
  final VarianteLogo variante;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: taille,
      child: CustomPaint(painter: _PeintreLogo(variante)),
    );
  }
}

/// Le logo complet : symbole suivi du mot « deukendo ».
class LogoDeukendoComplet extends StatelessWidget {
  const LogoDeukendoComplet({
    super.key,
    this.taille = 44,
    this.surFondSombre = false,
  });

  final double taille;
  final bool surFondSombre;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        LogoDeukendo(
          taille: taille,
          variante: surFondSombre
              ? VarianteLogo.symboleClair
              : VarianteLogo.tuile,
        ),
        SizedBox(width: taille * 0.28),
        Text(
          'deukendo',
          style: TextStyle(
            fontSize: taille * 0.62,
            fontWeight: FontWeight.w700,
            letterSpacing: -taille * 0.022,
            height: 1,
            color: surFondSombre ? AppColors.creme : AppColors.bleuNuit,
          ),
        ),
      ],
    );
  }
}

class _PeintreLogo extends CustomPainter {
  const _PeintreLogo(this.variante);

  final VarianteLogo variante;

  @override
  void paint(Canvas canvas, Size size) {
    // Tout est décrit dans un carré de 100 unités, puis mis à l'échelle.
    final double u = size.width / 100;
    Offset p(double x, double y) => Offset(x * u, y * u);

    final bool monochrome = variante != VarianteLogo.tuile;
    final Color encre = switch (variante) {
      VarianteLogo.tuile => AppColors.jaune,
      VarianteLogo.symboleSombre => AppColors.bleuNuit,
      VarianteLogo.symboleClair => AppColors.creme,
    };

    if (variante == VarianteLogo.tuile) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          Radius.circular(28 * u),
        ),
        Paint()..color = AppColors.bleuNuit,
      );
    }

    // Le toit.
    canvas.drawPath(
      Path()
        ..moveTo(p(22, 52).dx, p(22, 52).dy)
        ..lineTo(p(50, 27).dx, p(50, 27).dy)
        ..lineTo(p(78, 52).dx, p(78, 52).dy),
      Paint()
        ..color = encre
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8.5 * u
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Les deux têtes.
    canvas.drawCircle(
      p(40.5, 60),
      5.2 * u,
      Paint()..color = monochrome ? encre : AppColors.orange,
    );
    canvas.drawCircle(
      p(59.5, 60),
      5.2 * u,
      Paint()..color = monochrome ? encre : AppColors.sarcelle,
    );

    // Les deux bustes, en arche.
    final Paint buste = Paint()
      ..color = monochrome ? encre : AppColors.bleuBrume
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.5 * u
      ..strokeCap = StrokeCap.round;

    for (final double cx in <double>[40.5, 59.5]) {
      canvas.drawArc(
        Rect.fromCircle(center: p(cx, 77), radius: 9 * u),
        3.14159265,
        3.14159265,
        false,
        buste,
      );
    }
  }

  @override
  bool shouldRepaint(_PeintreLogo oldDelegate) =>
      oldDelegate.variante != variante;
}
