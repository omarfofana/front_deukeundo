import 'package:material_ui/material_ui.dart';

import 'screens/bienvenue_screen.dart';
import 'theme/app_theme.dart';

// L'application démarre sur l'écran Bienvenue. Après connexion (ou « Continuer
// sans compte »), l'écran CoquilleScreen affiche la barre d'onglets :
// Accueil, Rechercher, Favoris, Messages, Profil. Tous les autres écrans
// s'ouvrent depuis ceux-là.
//
// Les données vivent en mémoire dans `lib/data/etat_app.dart`, en attendant
// l'API Spring Boot.

void main() {
  runApp(const DeukendoApp());
}

class DeukendoApp extends StatelessWidget {
  const DeukendoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Deukendo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const BienvenueScreen(),
    );
  }
}
