import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:front_deukeundo/data/annonce_repository.dart';
import 'package:front_deukeundo/data/avis_signalement_repository.dart';
import 'package:front_deukeundo/data/candidature_repository.dart';
import 'package:front_deukeundo/data/donnees_demo.dart';
import 'package:front_deukeundo/data/etat_app.dart';
import 'package:front_deukeundo/data/etat_utilisateur_repository.dart';
import 'package:front_deukeundo/data/messagerie_repository.dart';

void main() {
  test('annonce Firestore : aller-retour sans perte', () {
    final AnnonceDemo source = DonneesDemo.annonces.first;
    final AnnonceDemo relu = annonceDepuisMap(
      annonceVersMap(source),
      id: 'ann-1',
    );
    expect(relu.id, 'ann-1');
    expect(relu.cle, 'ann-1');
    expect(relu.titre, source.titre);
    expect(relu.quartier, source.quartier);
    expect(relu.prix, source.prix);
    expect(relu.equipements, source.equipements);
    expect(relu.colocataires.length, source.colocataires.length);
    expect(relu.photos, source.photos);
    expect(relu.photos, isNotEmpty);
  });

  test('annonces de démo : photos présentes dans les assets', () {
    final Set<String> connues = PhotosDemo.toutes.toSet();
    for (final AnnonceDemo a in DonneesDemo.annonces) {
      expect(a.photos, isNotEmpty, reason: a.titre);
      for (final String p in a.photos) {
        expect(connues, contains(p));
        expect(File(p).existsSync(), isTrue, reason: p);
      }
    }
    expect(DonneesDemo.annonces[4].libelleCourt, 'Chambre · Almadies');
    expect(
      DonneesDemo.annonces.first.libelleCourt,
      'Chambre meublée · Sacré-Cœur 3',
    );
  });

  test('monAnnonce Firestore : lit statut, vues et candidatures', () {
    final MonAnnonce mienne = monAnnonceDepuisMap(<String, dynamic>{
      'titre': 'Studio Mermoz',
      'quartier': 'Mermoz',
      'prix': 120000,
      'statut': 'Brouillon',
      'vues': 14,
      'candidatures': 2,
    }, id: 'ann-2');
    expect(mienne.annonce.id, 'ann-2');
    expect(mienne.statut, 'Brouillon');
    expect(mienne.vues, 14);
    expect(mienne.candidatures, 2);
  });

  test('état utilisateur Firestore : aller-retour avec règles de vie', () {
    const EtatUtilisateurFirestore source = EtatUtilisateurFirestore(
      favoris: <String>['a1', 'a2'],
      colocsFavoris: <String>['Fatou S.'],
      alertesColocs: false,
      identiteVerifiee: true,
      cohabitationEnCours: false,
      evalues: <String>['Aïssatou D.'],
      regles: <RegleDeVie>[
        RegleDeVie(
          titre: 'Non-fumeur',
          categorie: 'Santé',
          obligatoire: true,
          precision: 'Balcon toléré',
        ),
      ],
    );
    final EtatUtilisateurFirestore relu = etatUtilisateurDepuisMap(
      etatUtilisateurVersMap(source),
    );
    expect(relu.favoris, source.favoris);
    expect(relu.colocsFavoris, source.colocsFavoris);
    expect(relu.alertesColocs, isFalse);
    expect(relu.identiteVerifiee, isTrue);
    expect(relu.cohabitationEnCours, isFalse);
    expect(relu.evalues, source.evalues);
    expect(relu.regles.length, 1);
    expect(relu.regles.first.precision, 'Balcon toléré');
  });

  test(
    'candidatures, messagerie, avis et signalements : lecture tolérante',
    () {
      final CandidatureEnvoyee env = candidatureEnvoyeeDepuisMap(
        <String, dynamic>{
          'annonce': 'Chambre · Sacré-Cœur 3',
          'statut': 'Acceptée',
        },
      );
      expect(env.annonce, 'Chambre · Sacré-Cœur 3');
      expect(env.statut, 'Acceptée');

      final CandidatureDemo rec = candidatureRecueDepuisMap(<String, dynamic>{
        'candidat': 'Moussa B.',
        'annonce': 'Studio · Mermoz',
      }, id: 'cand-1');
      expect(rec.id, 'cand-1');
      expect(rec.statut, 'En attente');

      final ConversationDemo conv = conversationDepuisMap(<String, dynamic>{
        'interlocuteur': 'Aïssatou D.',
        'dernierMessage': 'Bonjour',
        'nonLus': 2,
      }, id: 'conv-1');
      expect(conv.id, 'conv-1');
      expect(conv.nonLus, 2);

      final MessageDemo msg = messageDepuisMap(<String, dynamic>{
        'auteurUid': 'uid-1',
        'contenu': 'Salut',
        'heure': '14:00',
      }, uidCourant: 'uid-1');
      expect(msg.deMoi, isTrue);

      final AvisDemo avis = avisDepuisMap(<String, dynamic>{
        'auteur': 'Fatou S.',
        'note': 4.5,
        'commentaire': 'Très bien',
      }, id: 'avis-1');
      expect(avis.id, 'avis-1');
      expect(avis.note, 4.5);

      final SignalementEnAttente sig = signalementDepuisMap(<String, dynamic>{
        'type': 'Annonce',
        'cible': 'Studio',
        'motif': 'Arnaque',
      }, id: 'sig-1');
      expect(sig.id, 'sig-1');
      expect(sig.type, 'Annonce');
    },
  );
}
