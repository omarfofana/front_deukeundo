import 'package:cloud_firestore/cloud_firestore.dart';

import 'donnees_demo.dart';
import 'etat_app.dart';
import 'firestore_helpers.dart';

/// Annonces immobilières dans Firestore (`annonces/{annonceId}`).
///
/// Les annonces au statut `'Publiée'` sont lisibles par tous ; seul leur
/// propriétaire (`proprietaireUid`) peut les modifier ou les supprimer.
class AnnonceRepository {
  AnnonceRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('annonces');

  /// Annonces publiques (`statut == 'Publiée'`), les plus récentes d'abord.
  Future<List<AnnonceDemo>> lirePubliques() async {
    final QuerySnapshot<Map<String, dynamic>> snap = await _col
        .where('statut', isEqualTo: 'Publiée')
        .get();
    return snap.docs
        .map(
          (QueryDocumentSnapshot<Map<String, dynamic>> d) =>
              annonceDepuisMap(d.data(), id: d.id),
        )
        .toList();
  }

  /// Toutes les annonces créées par l'utilisateur connecté (publiées,
  /// brouillons, indisponibles).
  Future<List<MonAnnonce>> lirePourProprietaire(String uid) async {
    final QuerySnapshot<Map<String, dynamic>> snap = await _col
        .where('proprietaireUid', isEqualTo: uid)
        .get();
    return snap.docs
        .map(
          (QueryDocumentSnapshot<Map<String, dynamic>> d) =>
              monAnnonceDepuisMap(d.data(), id: d.id),
        )
        .toList();
  }

  /// Crée une nouvelle annonce et renvoie l'identifiant du document créé.
  Future<String> creer(
    String uid,
    AnnonceDemo annonce, {
    required String statut,
  }) async {
    final DocumentReference<Map<String, dynamic>> ref = _col.doc();
    await ref.set(<String, dynamic>{
      ...annonceVersMap(annonce),
      'proprietaireUid': uid,
      'statut': statut,
      'vues': 0,
      'candidatures': 0,
      'creeLe': FieldValue.serverTimestamp(),
      'misAJourLe': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Future<void> mettreAJour(
    String annonceId,
    AnnonceDemo annonce, {
    required String statut,
  }) => _col.doc(annonceId).update(<String, dynamic>{
    ...annonceVersMap(annonce),
    'statut': statut,
    'misAJourLe': FieldValue.serverTimestamp(),
  });

  Future<void> changerStatut(String annonceId, String statut) =>
      _col.doc(annonceId).update(<String, dynamic>{
        'statut': statut,
        'misAJourLe': FieldValue.serverTimestamp(),
      });

  Future<void> supprimer(String annonceId) => _col.doc(annonceId).delete();
}

Map<String, dynamic> annonceVersMap(AnnonceDemo a) => <String, dynamic>{
  'titre': a.titre,
  'quartier': a.quartier,
  'ville': a.ville,
  'prix': a.prix,
  'charges': a.charges,
  'type': a.type,
  'chambres': a.chambres,
  'disponibleLe': a.disponibleLe,
  'note': a.note,
  'nombreAvis': a.nombreAvis,
  'auteur': a.auteur,
  'surface': a.surface,
  'compatibilite': a.compatibilite,
  'equipements': a.equipements,
  'meuble': a.meuble,
  'description': a.description,
  'adresse': a.adresse,
  'publieIlYa': a.publieIlYa,
  'photos': a.photos,
  'colocataires': a.colocataires
      .map(
        (ColocataireDemo c) => <String, dynamic>{
          'prenom': c.prenom,
          'age': c.age,
          'detail': c.detail,
          'verifie': c.verifie,
        },
      )
      .toList(),
};

AnnonceDemo annonceDepuisMap(Map<String, dynamic> m, {String? id}) {
  final Object? rawColocs = m['colocataires'];
  final List<ColocataireDemo> colocs = rawColocs is List
      ? rawColocs
            .whereType<Map<String, dynamic>>()
            .map(
              (Map<String, dynamic> c) => ColocataireDemo(
                prenom: lireTexte(c, 'prenom'),
                age: lireEntier(c, 'age', 22),
                detail: lireTexte(c, 'detail'),
                verifie: lireBooleen(c, 'verifie', true),
              ),
            )
            .toList()
      : const <ColocataireDemo>[];

  return AnnonceDemo(
    id: id,
    titre: lireTexte(m, 'titre'),
    quartier: lireTexte(m, 'quartier'),
    ville: lireTexte(m, 'ville', 'Dakar'),
    prix: lireEntier(m, 'prix'),
    charges: lireEntier(m, 'charges'),
    type: lireTexte(m, 'type', 'Appartement'),
    chambres: lireEntier(m, 'chambres', 1),
    disponibleLe: lireTexte(m, 'disponibleLe'),
    note: lireReel(m, 'note'),
    nombreAvis: lireEntier(m, 'nombreAvis'),
    auteur: lireTexte(m, 'auteur'),
    surface: lireEntier(m, 'surface'),
    compatibilite: lireEntier(m, 'compatibilite'),
    colocataires: colocs,
    equipements: lireListeTexte(m, 'equipements'),
    meuble: lireBooleen(m, 'meuble', false),
    description: lireTexte(m, 'description'),
    adresse: lireTexte(m, 'adresse'),
    publieIlYa: lireTexte(m, 'publieIlYa', 'À l’instant'),
    photos: lireListeTexte(m, 'photos'),
  );
}

MonAnnonce monAnnonceDepuisMap(Map<String, dynamic> m, {String? id}) {
  return MonAnnonce(
    annonce: annonceDepuisMap(m, id: id),
    statut: lireTexte(m, 'statut', 'Publiée'),
    vues: lireEntier(m, 'vues'),
    candidatures: lireEntier(m, 'candidatures'),
  );
}
