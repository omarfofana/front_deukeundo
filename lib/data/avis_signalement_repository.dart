import 'package:cloud_firestore/cloud_firestore.dart';

import 'donnees_demo.dart';
import 'etat_app.dart';
import 'firestore_helpers.dart';

/// Avis publiés dans Firestore (`avis/{avisId}`).
class AvisRepository {
  AvisRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('avis');

  Future<List<AvisDemo>> lireTous() async {
    final QuerySnapshot<Map<String, dynamic>> snap = await _col.get();
    return snap.docs
        .map(
          (QueryDocumentSnapshot<Map<String, dynamic>> d) =>
              avisDepuisMap(d.data(), id: d.id),
        )
        .toList();
  }

  Future<String> creer(String auteurUid, AvisDemo avis) async {
    final DocumentReference<Map<String, dynamic>> ref = _col.doc();
    await ref.set(<String, dynamic>{
      'auteurUid': auteurUid,
      'auteur': avis.auteur,
      'role': avis.role,
      'note': avis.note,
      'date': avis.date,
      'commentaire': avis.commentaire,
      if (avis.reponse != null) 'reponse': avis.reponse,
      'creeLe': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Future<void> repondre(String avisId, String reponse) =>
      _col.doc(avisId).update(<String, dynamic>{
        'reponse': reponse,
        'misAJourLe': FieldValue.serverTimestamp(),
      });
}

AvisDemo avisDepuisMap(Map<String, dynamic> m, {String? id}) => AvisDemo(
  id: id,
  auteur: lireTexte(m, 'auteur'),
  role: lireTexte(m, 'role', 'Colocataire'),
  note: lireReel(m, 'note', 5),
  date: lireTexte(m, 'date'),
  commentaire: lireTexte(m, 'commentaire'),
  reponse: m['reponse'] is String ? m['reponse'] as String : null,
);

/// Signalements envoyés par l'utilisateur (`signalements/{signalementId}`).
class SignalementRepository {
  SignalementRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('signalements');

  Future<List<SignalementEnAttente>> lirePourAuteur(String uid) async {
    final QuerySnapshot<Map<String, dynamic>> snap = await _col
        .where('auteurUid', isEqualTo: uid)
        .get();
    return snap.docs
        .map(
          (QueryDocumentSnapshot<Map<String, dynamic>> d) =>
              signalementDepuisMap(d.data(), id: d.id),
        )
        .toList();
  }

  Future<String> creer(String uid, SignalementEnAttente s) async {
    final DocumentReference<Map<String, dynamic>> ref = _col.doc();
    await ref.set(<String, dynamic>{
      'auteurUid': uid,
      'type': s.type,
      'cible': s.cible,
      'motif': s.motif,
      'quand': s.quand,
      'creeLe': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Future<void> supprimer(String signalementId) =>
      _col.doc(signalementId).delete();
}

SignalementEnAttente signalementDepuisMap(
  Map<String, dynamic> m, {
  String? id,
}) => SignalementEnAttente(
  id: id,
  type: lireTexte(m, 'type'),
  cible: lireTexte(m, 'cible'),
  motif: lireTexte(m, 'motif'),
  quand: lireTexte(m, 'quand', 'À l’instant'),
);
