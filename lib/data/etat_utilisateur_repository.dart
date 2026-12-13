import 'package:cloud_firestore/cloud_firestore.dart';

import 'etat_app.dart';
import 'firestore_helpers.dart';

/// Préférences et état privé d'un utilisateur dans Firestore :
/// `utilisateurs/{uid}/prive/etat` (favoris, règles de vie, évaluations…).
class EtatUtilisateurRepository {
  EtatUtilisateurRepository(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('utilisateurs').doc(uid).collection('prive').doc('etat');

  Future<EtatUtilisateurFirestore?> lire(String uid) async {
    final DocumentSnapshot<Map<String, dynamic>> snap = await _doc(uid).get();
    final Map<String, dynamic>? data = snap.data();
    return data == null ? null : etatUtilisateurDepuisMap(data);
  }

  Future<void> enregistrer(String uid, EtatUtilisateurFirestore etat) =>
      _doc(uid).set(<String, dynamic>{
        ...etatUtilisateurVersMap(etat),
        'misAJourLe': FieldValue.serverTimestamp(),
      });
}

class EtatUtilisateurFirestore {
  const EtatUtilisateurFirestore({
    required this.favoris,
    required this.colocsFavoris,
    required this.alertesColocs,
    required this.identiteVerifiee,
    required this.cohabitationEnCours,
    required this.evalues,
    required this.regles,
  });

  final List<String> favoris;
  final List<String> colocsFavoris;
  final bool alertesColocs;
  final bool identiteVerifiee;
  final bool cohabitationEnCours;
  final List<String> evalues;
  final List<RegleDeVie> regles;
}

Map<String, dynamic> etatUtilisateurVersMap(EtatUtilisateurFirestore e) =>
    <String, dynamic>{
      'favoris': e.favoris,
      'colocsFavoris': e.colocsFavoris,
      'alertesColocs': e.alertesColocs,
      'identiteVerifiee': e.identiteVerifiee,
      'cohabitationEnCours': e.cohabitationEnCours,
      'evalues': e.evalues,
      'regles': e.regles
          .map(
            (RegleDeVie r) => <String, dynamic>{
              'titre': r.titre,
              'categorie': r.categorie,
              'obligatoire': r.obligatoire,
              if (r.precision != null) 'precision': r.precision,
            },
          )
          .toList(),
    };

EtatUtilisateurFirestore etatUtilisateurDepuisMap(Map<String, dynamic> m) {
  final Object? rawRegles = m['regles'];
  final List<RegleDeVie> regles = rawRegles is List
      ? rawRegles
            .whereType<Map<String, dynamic>>()
            .map(
              (Map<String, dynamic> r) => RegleDeVie(
                titre: lireTexte(r, 'titre'),
                categorie: lireTexte(r, 'categorie', 'Autre'),
                obligatoire: lireBooleen(r, 'obligatoire', false),
                precision: r['precision'] is String
                    ? r['precision'] as String
                    : null,
              ),
            )
            .where((RegleDeVie r) => r.titre.isNotEmpty)
            .toList()
      : const <RegleDeVie>[];

  return EtatUtilisateurFirestore(
    favoris: lireListeTexte(m, 'favoris'),
    colocsFavoris: lireListeTexte(m, 'colocsFavoris'),
    alertesColocs: lireBooleen(m, 'alertesColocs', true),
    identiteVerifiee: lireBooleen(m, 'identiteVerifiee', false),
    cohabitationEnCours: lireBooleen(m, 'cohabitationEnCours', true),
    evalues: lireListeTexte(m, 'evalues'),
    regles: regles,
  );
}
