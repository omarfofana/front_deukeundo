import 'package:material_ui/material_ui.dart';

import '../data/etat_app.dart';
import '../theme/app_colors.dart';
import 'accueil_screen.dart';
import 'favoris_screen.dart';
import 'messagerie_screen.dart';
import 'profil_screen.dart';
import 'recherche_screen.dart';

/// Écran principal après connexion : barre d'onglets en bas.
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
          body: IndexedStack(index: onglet.index, children: _onglets),
          bottomNavigationBar: ListenableBuilder(
            listenable: etat,
            builder: (BuildContext context, _) {
              final int nonLus = etat.connecte ? etat.nonLusTotal : 0;
              return NavigationBar(
                selectedIndex: onglet.index,
                backgroundColor: AppColors.surface,
                indicatorColor: AppColors.sarcelleVoile,
                onDestinationSelected: (int i) =>
                    etat.onglet.value = Onglet.values[i],
                destinations: <NavigationDestination>[
                  const NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home_rounded),
                    label: 'Accueil',
                  ),
                  const NavigationDestination(
                    icon: Icon(Icons.search_rounded),
                    label: 'Rechercher',
                  ),
                  const NavigationDestination(
                    icon: Icon(Icons.favorite_outline_rounded),
                    selectedIcon: Icon(Icons.favorite_rounded),
                    label: 'Favoris',
                  ),
                  NavigationDestination(
                    icon: Badge(
                      isLabelVisible: nonLus > 0,
                      label: Text('$nonLus'),
                      backgroundColor: AppColors.orange,
                      child: const Icon(Icons.chat_bubble_outline_rounded),
                    ),
                    selectedIcon: Badge(
                      isLabelVisible: nonLus > 0,
                      label: Text('$nonLus'),
                      backgroundColor: AppColors.orange,
                      child: const Icon(Icons.chat_bubble_rounded),
                    ),
                    label: 'Messages',
                  ),
                  const NavigationDestination(
                    icon: Icon(Icons.person_outline_rounded),
                    selectedIcon: Icon(Icons.person_rounded),
                    label: 'Profil',
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
