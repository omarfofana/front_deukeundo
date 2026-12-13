// Avec Firebase (`EtatApp.demo == false`), aucune donnée fictive n'est
// affichée et rien ne passe d'un compte à l'autre.
import 'package:flutter_test/flutter_test.dart';

import 'package:front_deukeundo/data/donnees_demo.dart';
import 'package:front_deukeundo/data/etat_app.dart';

void main() {
  final EtatApp etat = EtatApp.instance;

  setUp(() {
    etat
      ..demo = false
      ..reinitialiser();
  });

  tearDown(() {
    etat
      ..demo = true
      ..reinitialiser();
  });

  test('sans démo : aucune donnée fictive', () {
    expect(etat.annonces, isEmpty);
    expect(etat.colocs, isEmpty);
    expect(etat.favoris, isEmpty);
    expect(etat.mesAnnonces, isEmpty);
    expect(etat.conversations, isEmpty);
    expect(etat.avis, isEmpty);
  });

  test('les favoris d’un compte ne passent pas au suivant', () async {
    final AnnonceDemo a = DonneesDemo.annonces.first;
    await etat.chargerDonneesUtilisateur('compte-A');
    etat.basculerFavori(a);
    expect(etat.estFavori(a), isTrue);

    // Connexion d'un autre compte sans favoris enregistrés.
    await etat.chargerDonneesUtilisateur('compte-B');
    expect(etat.estFavori(a), isFalse);
  });

  test('la déconnexion vide les données du compte', () async {
    final AnnonceDemo a = DonneesDemo.annonces.first;
    etat.connecter();
    await etat.chargerDonneesUtilisateur('compte-A');
    etat.basculerFavori(a);
    etat.deconnecter();
    expect(etat.connecte, isFalse);
    expect(etat.estFavori(a), isFalse);
  });

  test('en démo, les données fictives restent disponibles', () {
    etat
      ..demo = true
      ..reinitialiser();
    expect(etat.annonces, hasLength(DonneesDemo.annonces.length));
    expect(etat.colocs, isNotEmpty);
  });
}
