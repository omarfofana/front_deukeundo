import 'package:cloud_firestore/cloud_firestore.dart';

import 'donnees_demo.dart';
import 'firestore_helpers.dart';

/// Messagerie dans Firestore : `conversations/{conversationId}` et
/// sous-collection `messages/{messageId}`.
class MessagerieRepository {
  MessagerieRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('conversations');

  Future<List<ConversationDemo>> lireConversations(String uid) async {
    final QuerySnapshot<Map<String, dynamic>> snap = await _col
        .where('participants', arrayContains: uid)
        .get();
    return snap.docs
        .map(
          (QueryDocumentSnapshot<Map<String, dynamic>> d) =>
              conversationDepuisMap(d.data(), id: d.id),
        )
        .toList();
  }

  Stream<List<ConversationDemo>> ecouterConversations(String uid) => _col
      .where('participants', arrayContains: uid)
      .snapshots()
      .map(
        (QuerySnapshot<Map<String, dynamic>> snap) => snap.docs
            .map(
              (QueryDocumentSnapshot<Map<String, dynamic>> d) =>
                  conversationDepuisMap(d.data(), id: d.id),
            )
            .toList(),
      );

  Future<List<MessageDemo>> lireMessages(
    String conversationId,
    String uid,
  ) async {
    final QuerySnapshot<Map<String, dynamic>> snap = await _col
        .doc(conversationId)
        .collection('messages')
        .orderBy('creeLe')
        .get();
    return snap.docs
        .map(
          (QueryDocumentSnapshot<Map<String, dynamic>> d) =>
              messageDepuisMap(d.data(), uidCourant: uid),
        )
        .toList();
  }

  Stream<List<MessageDemo>> ecouterMessages(
    String conversationId,
    String uid,
  ) => _col
      .doc(conversationId)
      .collection('messages')
      .orderBy('creeLe')
      .snapshots()
      .map(
        (QuerySnapshot<Map<String, dynamic>> snap) => snap.docs
            .map(
              (QueryDocumentSnapshot<Map<String, dynamic>> d) =>
                  messageDepuisMap(d.data(), uidCourant: uid),
            )
            .toList(),
      );

  /// Crée une conversation et renvoie son identifiant.
  Future<String> creerConversation({
    required String uid,
    required String interlocuteur,
    required String annonce,
    required String dernierMessage,
    required String heure,
  }) async {
    final DocumentReference<Map<String, dynamic>> ref = _col.doc();
    await ref.set(<String, dynamic>{
      'participants': <String>[uid],
      'interlocuteur': interlocuteur,
      'annonce': annonce,
      'dernierMessage': dernierMessage,
      'heure': heure,
      'nonLus': 0,
      'misAJourLe': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Future<void> envoyerMessage({
    required String conversationId,
    required String auteurUid,
    required String contenu,
    required String heure,
  }) async {
    final DocumentReference<Map<String, dynamic>> convRef = _col.doc(
      conversationId,
    );
    await convRef.collection('messages').add(<String, dynamic>{
      'auteurUid': auteurUid,
      'contenu': contenu,
      'heure': heure,
      'creeLe': FieldValue.serverTimestamp(),
    });
    await convRef.update(<String, dynamic>{
      'dernierMessage': contenu,
      'heure': heure,
      'nonLus': 0,
      'misAJourLe': FieldValue.serverTimestamp(),
    });
  }

  Future<void> marquerLu(String conversationId) =>
      _col.doc(conversationId).update(<String, dynamic>{'nonLus': 0});

  Future<void> supprimer(String conversationId) =>
      _col.doc(conversationId).delete();
}

ConversationDemo conversationDepuisMap(Map<String, dynamic> m, {String? id}) =>
    ConversationDemo(
      id: id,
      interlocuteur: lireTexte(m, 'interlocuteur'),
      annonce: lireTexte(m, 'annonce'),
      dernierMessage: lireTexte(m, 'dernierMessage'),
      heure: lireTexte(m, 'heure'),
      nonLus: lireEntier(m, 'nonLus'),
      enLigne: lireBooleen(m, 'enLigne', false),
    );

MessageDemo messageDepuisMap(
  Map<String, dynamic> m, {
  required String uidCourant,
}) => MessageDemo(
  contenu: lireTexte(m, 'contenu'),
  heure: lireTexte(m, 'heure'),
  deMoi: lireTexte(m, 'auteurUid') == uidCourant,
);
