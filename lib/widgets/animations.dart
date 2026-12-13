import 'package:material_ui/material_ui.dart';

/// Courbe à ressort légère, comme les rebonds d'iOS : dépasse un peu sa
/// cible puis s'y pose.
const Curve ressort = Cubic(0.34, 1.36, 0.64, 1);

/// Enfoncement au toucher : l'élément se resserre (97 %) tant que le doigt
/// est posé, puis revient avec un léger rebond. N'intercepte aucun geste ;
/// un défilement annule l'effet.
class Pression extends StatefulWidget {
  const Pression({super.key, required this.child, this.echelle = 0.97});

  final Widget child;
  final double echelle;

  @override
  State<Pression> createState() => _PressionState();
}

class _PressionState extends State<Pression> {
  bool _enfonce = false;
  Offset _depart = Offset.zero;

  void _poser(bool v) {
    if (_enfonce != v) setState(() => _enfonce = v);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (PointerDownEvent e) {
        _depart = e.position;
        _poser(true);
      },
      onPointerMove: (PointerMoveEvent e) {
        if ((e.position - _depart).distance > 10) _poser(false);
      },
      onPointerUp: (_) => _poser(false),
      onPointerCancel: (_) => _poser(false),
      child: AnimatedScale(
        scale: _enfonce ? widget.echelle : 1,
        duration: Duration(milliseconds: _enfonce ? 110 : 420),
        curve: _enfonce ? Curves.easeOut : ressort,
        child: widget.child,
      ),
    );
  }
}

/// Apparition d'un élément de liste : fondu et montée de 16 px, décalés
/// selon sa position pour un effet de cascade. Joue une seule fois.
class Apparition extends StatelessWidget {
  const Apparition({super.key, required this.index, required this.child});

  /// Rang dans la liste ; au-delà de 6, plus de décalage supplémentaire.
  final int index;
  final Widget child;

  static const int _pas = 55;
  static const int _duree = 420;

  @override
  Widget build(BuildContext context) {
    final int retard = index.clamp(0, 6) * _pas;
    final int total = retard + _duree;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(retard / total, 1, curve: Curves.easeOutCubic),
      child: child,
      builder: (BuildContext context, double t, Widget? enfant) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 16 * (1 - t)),
          child: enfant,
        ),
      ),
    );
  }
}

/// Onglet qui réapparaît en fondu, avec un très léger zoom, chaque fois
/// qu'il redevient actif.
class FonduOnglet extends StatefulWidget {
  const FonduOnglet({super.key, required this.actif, required this.child});

  final bool actif;
  final Widget child;

  @override
  State<FonduOnglet> createState() => _FonduOngletState();
}

class _FonduOngletState extends State<FonduOnglet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
    value: 1,
  );
  late final Animation<double> _courbe = CurvedAnimation(
    parent: _c,
    curve: Curves.easeOutCubic,
  );

  @override
  void didUpdateWidget(FonduOnglet ancien) {
    super.didUpdateWidget(ancien);
    if (widget.actif && !ancien.actif) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _courbe,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.985, end: 1).animate(_courbe),
        child: widget.child,
      ),
    );
  }
}

/// Icône qui rebondit quand elle change (cœur des favoris, par exemple).
class IconeRebond extends StatelessWidget {
  const IconeRebond({super.key, required this.child});

  /// Donner une clé différente à chaque état pour déclencher le rebond.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 380),
      switchInCurve: ressort,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (Widget enfant, Animation<double> animation) =>
          ScaleTransition(scale: animation, child: enfant),
      child: child,
    );
  }
}
