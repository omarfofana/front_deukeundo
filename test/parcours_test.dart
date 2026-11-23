// Parcours de bout en bout sur les données de démonstration : connexion,
// favoris, messagerie et candidature.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:front_deukeundo/data/donnees_demo.dart';
import 'package:front_deukeundo/data/etat_app.dart';
import 'package:front_deukeundo/main.dart';
import 'package:front_deukeundo/screens/coquille_screen.dart';
import 'package:front_deukeundo/screens/detail_annonce_screen.dart';
import 'package:front_deukeundo/screens/postuler_screen.dart';
import 'package:front_deukeundo/theme/app_theme.dart';

Future<void> _demarrer(WidgetTester tester, Widget ecran) async {
  tester.view.physicalSize = const Size(375, 812);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MediaQuery(
      data: const MediaQueryData(textScaler: TextScaler.linear(0.52)),
      child: MaterialApp(theme: AppTheme.light, home: ecran),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(EtatApp.instance.reinitialiser);

  testWidgets('connexion puis arrivée sur les onglets', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(0.52)),
        child: DeukendoApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('J’ai déjà un compte'));
    await tester.pumpAndSettle();

    // Formulaire vide : erreurs affichées, on reste sur la connexion.
    final Finder seConnecter = find.widgetWithText(
      FilledButton,
      'Se connecter',
    );
    await tester.ensureVisible(seConnecter);
    await tester.tap(seConnecter);
    await tester.pumpAndSettle();
    expect(find.text('Saisissez une adresse e-mail valide.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'awa@exemple.sn');
    await tester.enterText(find.byType(TextField).at(1), 'motdepasse');
    await tester.ensureVisible(seConnecter);
    await tester.tap(seConnecter);
    await tester.pumpAndSettle();

    expect(find.byType(CoquilleScreen), findsOneWidget);
    expect(EtatApp.instance.connecte, isTrue);
    expect(find.text('Bonjour Awa'), findsOneWidget);
  });

  testWidgets('les onglets changent de page', (WidgetTester tester) async {
    EtatApp.instance.connecter();
    await _demarrer(tester, const CoquilleScreen());

    await tester.tap(find.text('Favoris'));
    await tester.pumpAndSettle();
    expect(find.text('Mes favoris'), findsOneWidget);

    await tester.tap(find.text('Messages').last);
    await tester.pumpAndSettle();
    expect(find.text('Aïssatou D.'), findsWidgets);
  });

  test('basculer un favori', () {
    final EtatApp etat = EtatApp.instance;
    final AnnonceDemo a = DonneesDemo.annonces[1];
    expect(etat.estFavori(a), isFalse);
    etat.basculerFavori(a);
    expect(etat.favoris, contains(a));
    etat.basculerFavori(a);
    expect(etat.favoris, isNot(contains(a)));
  });

  test('envoyer un message remonte la conversation en tête', () {
    final EtatApp etat = EtatApp.instance;
    etat.envoyerMessage('Fatou S.', '  Bonjour Fatou  ', heure: '10:00');
    expect(etat.conversations.first.interlocuteur, 'Fatou S.');
    expect(etat.conversations.first.dernierMessage, 'Bonjour Fatou');
    expect(etat.messagesAvec('Fatou S.').last.deMoi, isTrue);
  });

  test('publier puis supprimer une annonce', () {
    final EtatApp etat = EtatApp.instance;
    const AnnonceDemo nouvelle = AnnonceDemo(
      titre: 'Chambre lumineuse à Fann',
      quartier: 'Fann',
      ville: 'Dakar',
      prix: 80000,
      charges: 10000,
      type: 'Appartement',
      chambres: 3,
      disponibleLe: 'Immédiatement',
      note: 0,
      nombreAvis: 0,
      auteur: 'Awa D.',
    );
    etat.publierAnnonce(nouvelle);
    expect(etat.annonces.first, nouvelle);
    etat.supprimerAnnonce(etat.mesAnnonces.first);
    expect(etat.annonces, isNot(contains(nouvelle)));
  });

  testWidgets('postuler exige les règles obligatoires', (
    WidgetTester tester,
  ) async {
    EtatApp.instance.connecter();
    final AnnonceDemo annonce = DonneesDemo.annonces[1];
    await _demarrer(tester, DetailAnnonceScreen(annonce: annonce));

    await tester.tap(find.text('Postuler'));
    await tester.pumpAndSettle();
    expect(find.byType(PostulerScreen), findsOneWidget);

    final Finder envoyer = find.widgetWithText(
      FilledButton,
      'Envoyer ma candidature',
    );
    await tester.scrollUntilVisible(
      envoyer,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.widget<FilledButton>(envoyer).onPressed, isNull);

    // Coche les trois règles obligatoires.
    await tester.scrollUntilVisible(
      find.byType(Checkbox).first,
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    for (int i = 0; i < 3; i++) {
      await tester.tap(find.byType(Checkbox).at(i));
    }
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(envoyer).onPressed, isNotNull);

    await tester.ensureVisible(find.byType(TextField).first);
    await tester.enterText(
      find.byType(TextField).first,
      'Étudiante en master, calme et organisée.',
    );
    await tester.ensureVisible(envoyer);
    await tester.tap(envoyer);
    await tester.pumpAndSettle();

    expect(EtatApp.instance.aPostule(annonce), isTrue);
    expect(find.byType(DetailAnnonceScreen), findsOneWidget);
    expect(find.text('Candidature envoyée'), findsOneWidget);
  });

  testWidgets('se connecter depuis une annonce y ramène', (
    WidgetTester tester,
  ) async {
    final AnnonceDemo annonce = DonneesDemo.annonces[1];
    await _demarrer(tester, DetailAnnonceScreen(annonce: annonce));

    await tester.tap(find.text('Postuler'));
    await tester.pumpAndSettle();
    expect(find.text('Un compte est nécessaire'), findsOneWidget);

    await tester.tap(find.text('J’ai déjà un compte'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'awa@exemple.sn');
    await tester.enterText(find.byType(TextField).at(1), 'motdepasse');
    final Finder seConnecter = find.widgetWithText(
      FilledButton,
      'Se connecter',
    );
    await tester.ensureVisible(seConnecter);
    await tester.tap(seConnecter);
    await tester.pumpAndSettle();

    expect(EtatApp.instance.connecte, isTrue);
    // Retour sur l'annonce, puis ouverture du formulaire de candidature.
    expect(find.byType(PostulerScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(DetailAnnonceScreen), findsOneWidget);
  });
}
