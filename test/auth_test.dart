import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front_deukeundo/data/auth_repository.dart';
import 'package:front_deukeundo/data/etat_app.dart';
import 'package:front_deukeundo/data/profil_repository.dart';

void main() {
  setUp(() => EtatApp.instance.reinitialiser());

  test('ouvrirSession reprend le nom affiché Firebase', () {
    EtatApp.instance.ouvrirSession(
      email: 'moussa@exemple.sn',
      nomComplet: 'Moussa Ba Ndiaye',
    );
    final Profil profil = EtatApp.instance.profil!;
    expect(profil.prenom, 'Moussa');
    expect(profil.nom, 'Ba Ndiaye');
    expect(profil.email, 'moussa@exemple.sn');
  });

  test('ouvrirSession sans nom part de l’e-mail, sans données de démo', () {
    EtatApp.instance.ouvrirSession(email: 'khady.fall@exemple.sn');
    final Profil profil = EtatApp.instance.profil!;
    expect(profil.prenom, 'khady.fall');
    expect(profil.email, 'khady.fall@exemple.sn');
    expect(profil.telephone, isEmpty);
  });

  test('profil Firestore : aller-retour sans perte', () {
    const Profil profil = Profil(
      prenom: 'Fatou',
      nom: 'Sarr',
      email: 'fatou@exemple.sn',
      telephone: '+221 70 000 00 00',
      role: 'Propriétaire',
      aPropos: 'Calme',
      nonFumeur: false,
      animaux: true,
      visiteurs: false,
      visible: false,
    );
    final Profil relu = profilDepuisMap(profilVersMap(profil));
    expect(profilVersMap(relu), profilVersMap(profil));
  });

  test('profil Firestore incomplet : valeurs par défaut', () {
    final Profil relu = profilDepuisMap(<String, dynamic>{
      'prenom': 'Ali',
      'animaux': 'oui', // mauvais type : ignoré
    });
    expect(relu.prenom, 'Ali');
    expect(relu.role, 'Colocataire');
    expect(relu.animaux, isFalse);
    expect(relu.nonFumeur, isTrue);
  });

  test('supprimerCompte sans Firebase vide la session', () async {
    EtatApp.instance.connecter();
    await EtatApp.instance.supprimerCompte();
    expect(EtatApp.instance.connecte, isFalse);
  });

  test('messages d’erreur Firebase en français', () {
    expect(
      messageErreurAuth(FirebaseAuthException(code: 'invalid-credential')),
      'Identifiant ou mot de passe incorrect.',
    );
    expect(
      messageErreurAuth(FirebaseAuthException(code: 'email-already-in-use')),
      'Un compte existe déjà avec cet e-mail ou ce numéro.',
    );
  });

  test('un numéro sénégalais devient un identifiant e-mail', () {
    expect(
      AuthRepository.emailDepuisIdentifiant('77 123 45 67'),
      '221771234567@tel.deukeundo.app',
    );
    expect(
      AuthRepository.emailDepuisIdentifiant('+221 77 123 45 67'),
      '221771234567@tel.deukeundo.app',
    );
    expect(
      AuthRepository.emailDepuisIdentifiant(' Awa@Exemple.SN '),
      'awa@exemple.sn',
    );
    expect(AuthRepository.emailDepuisIdentifiant('77 12'), isNull);
    expect(
      AuthRepository.estAdresseTelephone('221771234567@tel.deukeundo.app'),
      isTrue,
    );
  });
}
