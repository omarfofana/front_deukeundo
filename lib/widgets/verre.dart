import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Filtre du verre liquide : flou de l'arrière-plan et couleurs ravivées,
/// comme les matériaux d'iOS.
ui.ImageFilter filtreVerre({double flou = 22}) => ui.ImageFilter.compose(
  outer: const ColorFilter.matrix(_saturation),
  inner: ui.ImageFilter.blur(
    sigmaX: flou,
    sigmaY: flou,
    tileMode: TileMode.mirror,
  ),
);

/// Matrice de saturation × 1,6 (poids de luminance Rec. 709).
const List<double> _saturation = <double>[
  1.4725, -0.4288, -0.0437, 0, 0, //
  -0.1275, 1.1712, -0.0437, 0, 0, //
  -0.1275, -0.4288, 1.5563, 0, 0, //
  0, 0, 0, 1, 0, //
];

/// Verre liquide : fond flouté et translucide, reflet clair en haut et
/// bordure lumineuse en dégradé, ombre douce. Pour les commandes qui
/// flottent au-dessus du contenu (barre d'onglets, boutons, barres
/// d'action), jamais pour le contenu lui-même.
class Verre extends StatelessWidget {
  const Verre({
    super.key,
    required this.child,
    this.forme = const StadiumBorder(),
    this.padding = EdgeInsets.zero,
    this.opacite = 0.62,
    this.flou = 22,
    this.ombre = true,
  });

  final Widget child;

  /// Contour du verre : pilule par défaut, cercle pour les boutons ronds.
  final ShapeBorder forme;
  final EdgeInsetsGeometry padding;

  /// Opacité du voile blanc (0 = verre clair, 1 = blanc opaque).
  final double opacite;
  final double flou;
  final bool ombre;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: forme,
        shadows: ombre
            ? const <BoxShadow>[
                BoxShadow(
                  color: Color(0x1A003049),
                  blurRadius: 24,
                  offset: Offset(0, 8),
                ),
                BoxShadow(
                  color: Color(0x0F003049),
                  blurRadius: 2,
                  offset: Offset(0, 1),
                ),
              ]
            : null,
      ),
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: forme),
        child: BackdropFilter(
          filter: filtreVerre(flou: flou),
          child: CustomPaint(
            foregroundPainter: _Reflet(forme),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                shape: forme,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    AppColors.blanc.withValues(alpha: opacite + 0.12),
                    AppColors.blanc.withValues(alpha: opacite - 0.08),
                  ],
                ),
              ),
              child: Padding(padding: padding, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bordure du verre : un filet blanc éclatant en haut à gauche qui s'éteint
/// au centre et se rallume en bas à droite, doublé d'un fil marine très
/// léger pour détacher le verre d'un fond clair.
class _Reflet extends CustomPainter {
  const _Reflet(this.forme);

  final ShapeBorder forme;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect cadre = Offset.zero & size;
    final Path contour = forme.getOuterPath(cadre.deflate(0.6));
    canvas.drawPath(
      contour,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            AppColors.blanc.withValues(alpha: 0.95),
            AppColors.blanc.withValues(alpha: 0.30),
            AppColors.blanc.withValues(alpha: 0.10),
            AppColors.blanc.withValues(alpha: 0.70),
          ],
          stops: const <double>[0, 0.35, 0.65, 1],
        ).createShader(cadre),
    );
    canvas.drawPath(
      forme.getOuterPath(cadre.deflate(0.25)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5
        ..color = AppColors.bleuNuit.withValues(alpha: 0.10),
    );
  }

  @override
  bool shouldRepaint(_Reflet ancien) => ancien.forme != forme;
}

/// Liste qui défile sous un en-tête et une barre du bas en verre : ajoute
/// à ses marges la place prise par ces barres.
class ListeVerre extends StatelessWidget {
  const ListeVerre({
    super.key,
    this.padding = EdgeInsets.zero,
    required this.children,
  });

  final EdgeInsets padding;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final EdgeInsets systeme = MediaQuery.paddingOf(context);
    return ListView(
      padding: padding.copyWith(
        top: padding.top + systeme.top,
        bottom: padding.bottom + systeme.bottom,
      ),
      children: children,
    );
  }
}

/// Cartes à bord translucide : coins continus (superellipse, comme iOS),
/// ombre douce, et un bord qui capte la lumière comme une tranche de verre.
abstract final class Carte {
  /// Ombre très douce des cartes posées sur le fond.
  static const List<BoxShadow> ombre = <BoxShadow>[
    BoxShadow(color: Color(0x0F003049), blurRadius: 18, offset: Offset(0, 6)),
    BoxShadow(color: Color(0x0A003049), blurRadius: 2, offset: Offset(0, 1)),
  ];

  /// Forme seule, sans bord dessiné (fonds, découpes, effets d'encre).
  static RoundedSuperellipseBorder contour({double rayon = 16}) =>
      RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(rayon));

  /// Forme avec le bord translucide, pour `Material(shape: …)`.
  static BordVerre forme({double rayon = 16}) =>
      BordVerre(borderRadius: BorderRadius.circular(rayon));

  /// Fond blanc et ombre, à mettre en `decoration`.
  static ShapeDecoration fond({
    double rayon = 16,
    Color couleur = AppColors.surface,
  }) => ShapeDecoration(
    color: couleur,
    shape: contour(rayon: rayon),
    shadows: ombre,
  );

  /// Bord translucide, à mettre en `foregroundDecoration` pour passer
  /// au-dessus des photos.
  static ShapeDecoration bord({double rayon = 16}) =>
      ShapeDecoration(shape: forme(rayon: rayon));
}

/// Superellipse dont le bord est un dégradé translucide : blanc éclatant en
/// haut à gauche, presque transparent sur les côtés, bleu pâle en bas,
/// doublé d'un fil marine très léger qui dessine la tranche.
class BordVerre extends RoundedSuperellipseBorder {
  const BordVerre({super.borderRadius});

  @override
  BordVerre copyWith({BorderSide? side, BorderRadiusGeometry? borderRadius}) =>
      BordVerre(borderRadius: borderRadius ?? this.borderRadius);

  @override
  ShapeBorder scale(double t) => BordVerre(borderRadius: borderRadius * t);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    canvas.drawPath(
      getOuterPath(rect.deflate(0.25), textDirection: textDirection),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5
        ..color = AppColors.bleuNuit.withValues(alpha: 0.09),
    );
    canvas.drawPath(
      getOuterPath(rect.deflate(1), textDirection: textDirection),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            AppColors.blanc.withValues(alpha: 0.95),
            AppColors.blanc.withValues(alpha: 0.15),
            AppColors.bleuBrume.withValues(alpha: 0.25),
            AppColors.bleuBrume.withValues(alpha: 0.85),
          ],
          stops: const <double>[0, 0.4, 0.7, 1],
        ).createShader(rect),
    );
  }
}
