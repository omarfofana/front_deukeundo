import 'package:cloud_firestore/cloud_firestore.dart';

import 'donnees_demo.dart';
import 'etat_app.dart';
import 'firestore_helpers.dart';

/// Candidatures dans Firestore (`candidatures/{candidatureId}`).
class CandidatureRepository {
  CandidatureRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('candidatures');

  Future<List<CandidatureEnvoyee>> lireEnvoyees(String uid) async {
    final QuerySnapshot<Map<String, dynamic>> snap = await _col
        .where('candidatUid', isEqualTo: uid)
        .get();
    return snap.docs
        .map(
          (QueryDocumentSnapshot<Map<String, dynamic>> d) =>
              candidatureEnvoyeeDepuisMap(d.data()),
        )
        .toList();
  }

  Future<List<CandidatureDemo>> lireRecues(String uid) async {
    final QuerySnapshot<Map<String, dynamic>> snap = await _col
        .where('proprietaireUid', isEqualTo: uid)
        .get();
    return snap.docs
        .map(
          (QueryDocumentSnapshot<Map<String, dynamic>> d) =>
              candidatureRecueDepuisMap(d.data(), id: d.id),
        )
        .toList();
  }

  Future<String> creer({
    required String candidatUid,
    required String candidatNom,
    required String proprietaireUid,
    required String annonceLibelle,
    required String date,
  }) async {
    final DocumentReference<Map<String, dynamic>> ref = _col.doc();
    await ref.set(<String, dynamic>{
      'candidatUid': candidatUid,
      'candidat': candidatNom,
      'proprietaireUid': proprietaireUid,
      'annonce': annonceLibelle,
      'date': date,
      'statut': 'En attente',
      'exigencesAcceptees': true,
      'creeLe': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Future<void> decider(String candidatureId, String statut) =>
      _col.doc(candidatureId).update(<String, dynamic>{
        'statut': statut,
        'misAJourLe': FieldValue.serverTimestamp(),
      });
}

CandidatureEnvoyee candidatureEnvoyeeDepuisMap(Map<String, dynamic> m) =>
    CandidatureEnvoyee(
      annonce: lireTexte(m, 'annonce'),
      date: lireTexte(m, 'date', 'Aujourd’hui'),
      statut: lireTexte(m, 'statut', 'En attente'),
    );

CandidatureDemo candidatureRecueDepuisMap(
  Map<String, dynamic> m, {
  String? id,
}) => CandidatureDemo(
  id: id,
  candidat: lireTexte(m, 'candidat'),
  annonce: lireTexte(m, 'annonce'),
  date: lireTexte(m, 'date', 'Aujourd’hui'),
  statut: lireTexte(m, 'statut', 'En attente'),
  exigencesAcceptees: lireBooleen(m, 'exigencesAcceptees', true),
);
