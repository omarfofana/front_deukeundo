import 'package:cloud_firestore/cloud_firestore.dart';

import 'etat_app.dart';

/// Profils des utilisateurs dans Firestore : un document par compte,
/// `utilisateurs/{uid}`. Seul le propriétaire du compte peut le lire ou
/// l'écrire (voir `firestore.rules`).
class ProfilRepository {
  ProfilRepository(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('utilisateurs').doc(uid);

  /// Profil enregistré, ou `null` s'il n'existe pas encore.
  Future<Profil?> lire(String uid) async {
    final DocumentSnapshot<Map<String, dynamic>> snap = await _doc(uid).get();
    final Map<String, dynamic>? data = snap.data();
    return data == null ? null : profilDepuisMap(data);
  }

  Future<void> enregistrer(String uid, Profil profil) => _doc(uid)
      .set(<String, dynamic>{
        ...profilVersMap(profil),
        'misAJourLe': FieldValue.serverTimestamp(),
      });

  Future<void> supprimer(String uid) => _doc(uid).delete();
}

Map<String, dynamic> profilVersMap(Profil p) => <String, dynamic>{
  'prenom': p.prenom,
  'nom': p.nom,
  'email': p.email,
  'telephone': p.telephone,
  'role': p.role,
  'aPropos': p.aPropos,
  'nonFumeur': p.nonFumeur,
  'animaux': p.animaux,
  'visiteurs': p.visiteurs,
  'visible': p.visible,
};

/// Lecture tolérante : un champ absent ou mal typé prend sa valeur par défaut.
Profil profilDepuisMap(Map<String, dynamic> m) {
  String texte(String cle, [String defaut = '']) {
    final Object? v = m[cle];
    return v is String ? v : defaut;
  }

  bool booleen(String cle, bool defaut) {
    final Object? v = m[cle];
    return v is bool ? v : defaut;
  }

  return Profil(
    prenom: texte('prenom'),
    nom: texte('nom'),
    email: texte('email'),
    telephone: texte('telephone'),
    role: texte('role', 'Colocataire'),
    aPropos: texte('aPropos'),
    nonFumeur: booleen('nonFumeur', true),
    animaux: booleen('animaux', false),
    visiteurs: booleen('visiteurs', true),
    visible: booleen('visible', true),
  );
}
