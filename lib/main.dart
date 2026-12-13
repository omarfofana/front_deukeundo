import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'data/annonce_repository.dart';
import 'data/auth_repository.dart';
import 'data/avis_signalement_repository.dart';
import 'data/candidature_repository.dart';
import 'data/etat_app.dart';
import 'data/etat_utilisateur_repository.dart';
import 'data/messagerie_repository.dart';
import 'data/profil_repository.dart';
import 'firebase_options.dart'; // Généré uniquement par flutterfire configure.
import 'screens/lancement_screen.dart';
import 'theme/app_theme.dart';

// L'application démarre sur l'écran Bienvenue, ou directement sur les
// onglets si une session Firebase est déjà ouverte. CoquilleScreen affiche la
// barre d'onglets : Accueil, Rechercher, Favoris, Messages, Profil. Tous les
// autres écrans s'ouvrent depuis ceux-là.
//
// Les comptes passent par Firebase Auth et les profils sont enregistrés dans
// Firestore (`utilisateurs/{uid}`), comme les annonces, favoris,
// candidatures et messages. Les données de `donnees_demo.dart` ne servent
// plus qu'aux tests et aux maquettes (`EtatApp.demo`).

/// Tests manuels sur les émulateurs Firebase locaux au lieu du vrai projet :
/// `flutter run --dart-define=EMULATEURS=true` (voir
/// `scripts/emulateurs_firebase.sh`).
const bool _emulateurs = bool.fromEnvironment('EMULATEURS');

// Point d'entrée : l'écran de lancement s'affiche tout de suite, pendant
// que Firebase démarre et que la session est reprise.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DeukendoApp(demarrage: _demarrer));
}

Future<void> _demarrer() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final FirebaseFirestore db = FirebaseFirestore.instance;
  if (_emulateurs) {
    // Émulateurs Firebase lancés sur le Mac (`firebase emulators:start`).
    // Depuis l'émulateur Android, le Mac répond à l'adresse 10.0.2.2.
    final String hote = defaultTargetPlatform == TargetPlatform.android
        ? '10.0.2.2'
        : 'localhost';
    await FirebaseAuth.instance.useAuthEmulator(hote, 9099);
    db.useFirestoreEmulator(hote, 8080);
  }
  final EtatApp etat = EtatApp.instance
    ..auth = AuthRepository(FirebaseAuth.instance)
    ..profils = ProfilRepository(db)
    ..annoncesRepo = AnnonceRepository(db)
    ..etatUtilisateurRepo = EtatUtilisateurRepository(db)
    ..candidaturesRepo = CandidatureRepository(db)
    ..messagerieRepo = MessagerieRepository(db)
    ..avisRepo = AvisRepository(db)
    ..signalementsRepo = SignalementRepository(db)
    // Plus de données de démonstration : Firestore et le compte font foi.
    ..demo = false
    ..reinitialiser();

  // Session restée ouverte depuis le dernier lancement.
  await etat.chargerSessionFirebase();
}

class DeukendoApp extends StatelessWidget {
  const DeukendoApp({super.key, this.demarrage});

  /// Démarrage à faire derrière l'écran de lancement. Sans lui (tests),
  /// l'application ouvre directement son premier écran.
  final Future<void> Function()? demarrage;

  @override
  Widget build(BuildContext context) {
    final Future<void> Function()? travail = demarrage;
    return MaterialApp(
      title: 'Deukeundo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: travail == null
          ? LancementScreen.ecranDeDepart()
          : LancementScreen(demarrage: travail),
    );
  }
}
