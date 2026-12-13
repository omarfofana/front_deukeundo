import 'package:material_ui/material_ui.dart';

import '../data/etat_app.dart';
import '../theme/app_colors.dart';
import '../widgets/animations.dart';
import '../widgets/verre.dart';
import 'accueil_screen.dart';
import 'favoris_screen.dart';
import 'messagerie_screen.dart';
import 'profil_screen.dart';
import 'recherche_screen.dart';

/// Écran principal : barre d'onglets Accueil, Recherche, Favoris, Messages
/// et Profil.
///
/// Chaque onglet garde son état (défilement, filtres) grâce à l'IndexedStack.
class CoquilleScreen extends StatelessWidget {
  const CoquilleScreen({super.key});

  static const List<Widget> _onglets = <Widget>[
    AccueilScreen(),
    RechercheScreen(),
    FavorisScreen(),
    MessagerieScreen(),
    ProfilScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final EtatApp etat = EtatApp.instance;
    return ValueListenableBuilder<Onglet>(
      valueListenable: etat.onglet,
      builder: (BuildContext context, Onglet onglet, _) {
        return Scaffold(
          // Le contenu défile sous la barre en verre.
          extendBody: true,
          body: IndexedStack(
            index: onglet.index,
            children: <Widget>[
              for (int i = 0; i < _onglets.length; i++)
                FonduOnglet(actif: i == onglet.index, child: _onglets[i]),
            ],
          ),
          bottomNavigationBar: ListenableBuilder(
            listenable: etat,
            builder: (BuildContext context, _) => _BarreOnglets(
              actif: onglet,
              nonLus: etat.connecte ? etat.nonLusTotal : 0,
              onChoix: (Onglet o) => etat.onglet.value = o,
            ),
          ),
        );
      },
    );
  }
}

/// Barre d'onglets flottante en verre liquide. Une capsule (la « lentille »)
/// glisse avec un rebond jusqu'à l'onglet choisi ; son icône grossit un peu.
class _BarreOnglets extends StatelessWidget {
  const _BarreOnglets({
    required this.actif,
    required this.nonLus,
    required this.onChoix,
  });

  final Onglet actif;
  final int nonLus;
  final ValueChanged<Onglet> onChoix;

  static const List<(IconData, IconData, String)> _items =
      <(IconData, IconData, String)>[
        (Icons.home_outlined, Icons.home_rounded, 'Accueil'),
        (Icons.search_rounded, Icons.search_rounded, 'Recherche'),
        (Icons.favorite_outline_rounded, Icons.favorite_rounded, 'Favoris'),
        (
          Icons.chat_bubble_outline_rounded,
          Icons.chat_bubble_rounded,
          'Messages',
        ),
        (Icons.person_outline_rounded, Icons.person_rounded, 'Profil'),
      ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
        child: Verre(
          padding: const EdgeInsets.all(6),
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: AnimatedAlign(
                  alignment: Alignment(
                    -1 + 2 * actif.index / (_items.length - 1),
                    0,
                  ),
                  duration: const Duration(milliseconds: 460),
                  curve: ressort,
                  child: FractionallySizedBox(
                    widthFactor: 1 / _items.length,
                    heightFactor: 1,
                    child: const _Lentille(),
                  ),
                ),
              ),
              Row(
                children: <Widget>[
                  for (int i = 0; i < _items.length; i++)
                    Expanded(child: _onglet(Onglet.values[i], _items[i])),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _onglet(Onglet onglet, (IconData, IconData, String) item) {
    final bool selectionne = onglet == actif;
    final Color couleur = selectionne
        ? AppColors.bleuNuit
        : AppColors.texteDoux;
    Widget icone = AnimatedScale(
      scale: selectionne ? 1.12 : 1,
      duration: const Duration(milliseconds: 380),
      curve: ressort,
      child: Icon(selectionne ? item.$2 : item.$1, size: 22, color: couleur),
    );
    if (onglet == Onglet.messages && nonLus > 0) {
      icone = Badge(
        label: Text('$nonLus'),
        backgroundColor: AppColors.orange,
        textColor: AppColors.bleuNuit,
        child: icone,
      );
    }
    return Semantics(
      button: true,
      selected: selectionne,
      child: GestureDetector(
        onTap: () => onChoix(onglet),
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          height: 56,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              icone,
              const SizedBox(height: 3),
              Text(
                item.$3,
                maxLines: 1,
                overflow: TextOverflow.fade,
                softWrap: false,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selectionne ? FontWeight.w600 : FontWeight.w500,
                  color: couleur,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lentille sous l'onglet actif : capsule marine translucide à reflet clair.
class _Lentille extends StatelessWidget {
  const _Lentille();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: StadiumBorder(
          side: BorderSide(color: AppColors.blanc.withValues(alpha: 0.7)),
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            AppColors.bleuNuit.withValues(alpha: 0.07),
            AppColors.bleuNuit.withValues(alpha: 0.13),
          ],
        ),
      ),
    );
  }
}
