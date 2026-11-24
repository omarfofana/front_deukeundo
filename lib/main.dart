import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'data/auth_repository.dart';
import 'data/etat_app.dart';
import 'data/profil_repository.dart';
import 'firebase_options.dart'; // Généré uniquement par flutterfire configure.
import 'screens/bienvenue_screen.dart';
import 'screens/coquille_screen.dart';
import 'theme/app_theme.dart';

// L'application démarre sur l'écran Bienvenue, ou directement sur les
// onglets si une session Firebase est déjà ouverte. CoquilleScreen affiche la
// barre d'onglets : Accueil, Rechercher, Favoris, Messages, Profil. Tous les
// autres écrans s'ouvrent depuis ceux-là.
//
// Les comptes passent par Firebase Auth et les profils sont enregistrés dans
// Firestore (`utilisateurs/{uid}`). Les autres données vivent encore en
// mémoire dans `lib/data/etat_app.dart`.

// Point d'entrée : les services natifs doivent être prêts avant Firebase.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final EtatApp etat = EtatApp.instance
    ..auth = AuthRepository(FirebaseAuth.instance)
    ..profils = ProfilRepository(FirebaseFirestore.instance);

  // Session restée ouverte depuis le dernier lancement.
  await etat.chargerSessionFirebase();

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
      home: EtatApp.instance.connecte
          ? const CoquilleScreen()
          : const BienvenueScreen(),
    );
  }
}
