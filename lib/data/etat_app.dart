/// État partagé de l'application, en mémoire.
///
/// Il remplace le serveur tant que l'API Spring Boot n'est pas branchée :
/// favoris, messages, candidatures, annonces publiées, avis et signalements
/// vivent ici le temps de la session. Les écrans l'écoutent avec
/// `ListenableBuilder(listenable: EtatApp.instance, …)`.
library;

import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import 'auth_repository.dart';
import 'donnees_demo.dart';
import 'profil_repository.dart';

/// Annonce publiée par l'utilisateur connecté, avec son statut.
class MonAnnonce {
  const MonAnnonce({
    required this.annonce,
    required this.statut,
    this.vues = 0,
    this.candidatures = 0,
  });

  final AnnonceDemo annonce;
  final String statut;
  final int vues;
  final int candidatures;

  MonAnnonce copyWith({String? statut}) => MonAnnonce(
    annonce: annonce,
    statut: statut ?? this.statut,
    vues: vues,
    candidatures: candidatures,
  );
}

/// Candidature envoyée par l'utilisateur connecté.
class CandidatureEnvoyee {
  const CandidatureEnvoyee({
    required this.annonce,
    required this.date,
    required this.statut,
  });

  final String annonce;
  final String date;
  final String statut;
}

/// Règle de vie attachée à une annonce.
class RegleDeVie {
  const RegleDeVie({
    required this.titre,
    required this.categorie,
    required this.obligatoire,
    this.precision,
  });

  final String titre;
  final String categorie;
  final bool obligatoire;
  final String? precision;
}

/// Signalement en attente de modération.
class SignalementEnAttente {
  const SignalementEnAttente({
    required this.type,
    required this.cible,
    required this.motif,
    required this.quand,
  });

  final String type;
  final String cible;
  final String motif;
  final String quand;
}

/// Profil de l'utilisateur connecté.
class Profil {
  const Profil({
    required this.prenom,
    required this.nom,
    required this.email,
    required this.telephone,
    required this.role,
    this.aPropos = '',
    this.nonFumeur = true,
    this.animaux = false,
    this.visiteurs = true,
    this.visible = true,
  });

  final String prenom;
  final String nom;
  final String email;
  final String telephone;
  final String role;
  final String aPropos;
  final bool nonFumeur;
  final bool animaux;
  final bool visiteurs;
  final bool visible;

  String get nomComplet => '$prenom $nom'.trim();

  Profil copyWith({
    String? prenom,
    String? nom,
    String? email,
    String? telephone,
    String? role,
    String? aPropos,
    bool? nonFumeur,
    bool? animaux,
    bool? visiteurs,
    bool? visible,
  }) {
    return Profil(
      prenom: prenom ?? this.prenom,
      nom: nom ?? this.nom,
      email: email ?? this.email,
      telephone: telephone ?? this.telephone,
      role: role ?? this.role,
      aPropos: aPropos ?? this.aPropos,
      nonFumeur: nonFumeur ?? this.nonFumeur,
      animaux: animaux ?? this.animaux,
      visiteurs: visiteurs ?? this.visiteurs,
      visible: visible ?? this.visible,
    );
  }
}

/// Onglets de la barre de navigation principale.
enum Onglet { accueil, recherche, favoris, messages, profil }

class EtatApp extends ChangeNotifier {
  EtatApp._() {
    reinitialiser();
  }

  static final EtatApp instance = EtatApp._();

  static const Profil _profilDemo = Profil(
    prenom: 'Awa',
    nom: 'Diallo',
    email: 'awa.diallo@exemple.sn',
    telephone: '+221 77 000 00 00',
    role: 'Colocataire',
  );

  // --- Session ------------------------------------------------------------

  Profil? _profil;
  Profil? get profil => _profil;
  bool get connecte => _profil != null;

  /// Nom affiché : celui du profil, ou « Invité » sans compte.
  String get nomAffiche => _profil?.nomComplet ?? 'Invité';
  String get prenomAffiche => _profil?.prenom ?? 'à vous';

  /// Authentification Firebase. Elle est branchée par `main()` ; elle reste
  /// nulle dans les tests, où la session est simulée.
  AuthRepository? auth;

  /// Profils Firestore, branchés par `main()` comme [auth].
  ProfilRepository? profils;

  /// Charge la session de l'utilisateur Firebase connecté : le profil
  /// Firestore s'il existe, sinon l'e-mail et le nom affiché du compte.
  Future<void> chargerSessionFirebase() async {
    final User? utilisateur = auth?.currentUser;
    if (utilisateur == null) return;
    Profil? enLigne;
    try {
      enLigne = await profils
          ?.lire(utilisateur.uid)
          .timeout(const Duration(seconds: 6));
    } on Object catch (e) {
      // Firestore indisponible (réseau, base non créée…) : on continue.
      debugPrint('Profil Firestore non lu : $e');
    }
    if (enLigne != null) {
      _profil = enLigne;
      notifyListeners();
      return;
    }
    ouvrirSession(
      email: utilisateur.email ?? '',
      nomComplet: utilisateur.displayName,
    );
    _sauverEnLigne();
  }

  /// Enregistre le profil courant dans Firestore, sans bloquer l'écran.
  void _sauverEnLigne() {
    final String? uid = auth?.currentUser?.uid;
    final Profil? profil = _profil;
    if (uid == null || profil == null || profils == null) return;
    unawaited(
      profils!.enregistrer(uid, profil).catchError((Object e) {
        debugPrint('Profil Firestore non enregistré : $e');
      }),
    );
  }

  /// Supprime le compte Firebase et son profil Firestore, puis vide la
  /// session. Lève une [FirebaseAuthException] si Firebase refuse
  /// (connexion trop ancienne, réseau…) : la session reste alors ouverte.
  Future<void> supprimerCompte() async {
    final AuthRepository? a = auth;
    final String? uid = a?.currentUser?.uid;
    if (a != null && uid != null) {
      final Profil? sauvegarde = _profil;
      try {
        await profils?.supprimer(uid);
      } on Object catch (e) {
        debugPrint('Profil Firestore non supprimé : $e');
      }
      try {
        await a.deleteAccount();
      } on FirebaseAuthException {
        // Le compte existe toujours : on remet son profil en ligne.
        _profil = sauvegarde;
        _sauverEnLigne();
        rethrow;
      }
    }
    reinitialiser();
    notifyListeners();
  }

  void connecter({String? email}) {
    _profil = email == null || email.isEmpty
        ? _profilDemo
        : _profilDemo.copyWith(email: email);
    notifyListeners();
  }

  /// Ouvre la session à partir de l'utilisateur Firebase (e-mail et nom
  /// affiché « Prénom Nom »).
  void ouvrirSession({required String email, String? nomComplet}) {
    final List<String> morceaux = (nomComplet ?? '').trim().split(' ')
      ..removeWhere((String m) => m.isEmpty);
    // Sans nom affiché, on part de la partie avant « @ » de l'e-mail.
    if (morceaux.isEmpty) morceaux.add(email.split('@').first);
    _profil = Profil(
      prenom: morceaux.first,
      nom: morceaux.skip(1).join(' '),
      email: email,
      telephone: '',
      role: 'Colocataire',
    );
    notifyListeners();
  }

  void inscrire(Profil profil) {
    _profil = profil;
    _sauverEnLigne();
    notifyListeners();
  }

  void continuerSansCompte() {
    _profil = null;
    notifyListeners();
  }

  void deconnecter() {
    unawaited(auth?.signOut());
    reinitialiser();
    notifyListeners();
  }

  void mettreAJourProfil(Profil profil) {
    _profil = profil;
    _sauverEnLigne();
    notifyListeners();
  }

  // --- Navigation principale ---------------------------------------------

  final ValueNotifier<Onglet> onglet = ValueNotifier<Onglet>(Onglet.accueil);

  /// Texte et type pré-remplis à l'ouverture de l'onglet Recherche.
  final ValueNotifier<String> requeteRecherche = ValueNotifier<String>('');
  final ValueNotifier<String?> typeRecherche = ValueNotifier<String?>(null);

  void ouvrirRecherche({String requete = '', String? type}) {
    requeteRecherche.value = requete;
    typeRecherche.value = type;
    onglet.value = Onglet.recherche;
  }

  // --- Annonces et favoris -----------------------------------------------

  late List<AnnonceDemo> _annonces;
  List<AnnonceDemo> get annonces => List<AnnonceDemo>.unmodifiable(_annonces);

  late Set<String> _favoris;

  bool estFavori(AnnonceDemo a) => _favoris.contains(a.cle);

  List<AnnonceDemo> get favoris =>
      _annonces.where((AnnonceDemo a) => _favoris.contains(a.cle)).toList();

  void basculerFavori(AnnonceDemo a) {
    if (!_favoris.remove(a.cle)) _favoris.add(a.cle);
    notifyListeners();
  }

  late List<MonAnnonce> _mesAnnonces;
  List<MonAnnonce> get mesAnnonces =>
      List<MonAnnonce>.unmodifiable(_mesAnnonces);

  void publierAnnonce(AnnonceDemo annonce, {bool brouillon = false}) {
    _mesAnnonces.insert(
      0,
      MonAnnonce(annonce: annonce, statut: brouillon ? 'Brouillon' : 'Publiée'),
    );
    if (!brouillon) _annonces.insert(0, annonce);
    notifyListeners();
  }

  void basculerDisponibilite(MonAnnonce mienne) {
    final int i = _mesAnnonces.indexOf(mienne);
    if (i < 0) return;
    final String nouveau = mienne.statut == 'Publiée'
        ? 'Indisponible'
        : 'Publiée';
    _mesAnnonces[i] = mienne.copyWith(statut: nouveau);
    if (nouveau == 'Publiée') {
      if (!_annonces.contains(mienne.annonce)) {
        _annonces.insert(0, mienne.annonce);
      }
    } else {
      _annonces.remove(mienne.annonce);
    }
    notifyListeners();
  }

  void supprimerAnnonce(MonAnnonce mienne) {
    _mesAnnonces.remove(mienne);
    _annonces.remove(mienne.annonce);
    _favoris.remove(mienne.annonce.cle);
    notifyListeners();
  }

  void remplacerAnnonce(MonAnnonce ancienne, AnnonceDemo nouvelle) {
    final int i = _mesAnnonces.indexOf(ancienne);
    if (i < 0) return;
    _mesAnnonces[i] = MonAnnonce(
      annonce: nouvelle,
      statut: ancienne.statut == 'Brouillon' ? 'Publiée' : ancienne.statut,
      vues: ancienne.vues,
      candidatures: ancienne.candidatures,
    );
    final int j = _annonces.indexOf(ancienne.annonce);
    if (j >= 0) {
      _annonces[j] = nouvelle;
    } else if (_mesAnnonces[i].statut == 'Publiée') {
      _annonces.insert(0, nouvelle);
    }
    if (_favoris.remove(ancienne.annonce.cle)) _favoris.add(nouvelle.cle);
    notifyListeners();
  }

  /// Brouillon de l'annonce en cours de création, entre l'étape « logement »
  /// et l'étape « règles de vie ».
  AnnonceDemo? brouillon;

  /// Annonce existante en cours de modification, le cas échéant.
  MonAnnonce? enEdition;

  /// Termine le parcours de publication commencé dans PublierAnnonceScreen.
  void finaliserPublication() {
    final AnnonceDemo? a = brouillon;
    if (a == null) return;
    final MonAnnonce? ancienne = enEdition;
    brouillon = null;
    enEdition = null;
    if (ancienne != null) {
      remplacerAnnonce(ancienne, a);
    } else {
      publierAnnonce(a);
    }
  }

  // --- Règles de vie ------------------------------------------------------

  late List<RegleDeVie> _regles;
  List<RegleDeVie> get regles => List<RegleDeVie>.unmodifiable(_regles);

  void ajouterRegle(RegleDeVie regle) {
    _regles.add(regle);
    notifyListeners();
  }

  void modifierRegle(RegleDeVie ancienne, RegleDeVie nouvelle) {
    final int i = _regles.indexOf(ancienne);
    if (i < 0) return;
    _regles[i] = nouvelle;
    notifyListeners();
  }

  void supprimerRegle(RegleDeVie regle) {
    _regles.remove(regle);
    notifyListeners();
  }

  // --- Candidatures -------------------------------------------------------

  late List<CandidatureDemo> _recues;
  List<CandidatureDemo> get candidaturesRecues =>
      List<CandidatureDemo>.unmodifiable(_recues);

  void deciderCandidature(CandidatureDemo c, {required bool accepter}) {
    final int i = _recues.indexOf(c);
    if (i < 0) return;
    _recues[i] = c.copyWith(statut: accepter ? 'Acceptée' : 'Refusée');
    notifyListeners();
  }

  late List<CandidatureEnvoyee> _envoyees;
  List<CandidatureEnvoyee> get candidaturesEnvoyees =>
      List<CandidatureEnvoyee>.unmodifiable(_envoyees);

  bool aPostule(AnnonceDemo a) =>
      _envoyees.any((CandidatureEnvoyee c) => c.annonce == a.libelleCourt);

  void postuler(AnnonceDemo a) {
    _envoyees.insert(
      0,
      CandidatureEnvoyee(
        annonce: a.libelleCourt,
        date: 'Aujourd’hui',
        statut: 'En attente',
      ),
    );
    notifyListeners();
  }

  // --- Messagerie ---------------------------------------------------------

  late List<ConversationDemo> _conversations;
  List<ConversationDemo> get conversations =>
      List<ConversationDemo>.unmodifiable(_conversations);

  late Map<String, List<MessageDemo>> _messages;

  int get nonLusTotal => _conversations.fold<int>(
    0,
    (int total, ConversationDemo c) => total + c.nonLus,
  );

  ConversationDemo? conversationAvec(String interlocuteur) {
    for (final ConversationDemo c in _conversations) {
      if (c.interlocuteur == interlocuteur) return c;
    }
    return null;
  }

  /// Retrouve la conversation liée à une annonce, ou en crée une vide.
  ConversationDemo conversationPour(AnnonceDemo a) {
    final ConversationDemo? existante = conversationAvec(a.auteur);
    if (existante != null) return existante;
    final ConversationDemo nouvelle = ConversationDemo(
      interlocuteur: a.auteur,
      annonce: a.libelleCourt,
      dernierMessage: 'Nouvelle conversation',
      heure: 'Maintenant',
      nonLus: 0,
    );
    _conversations.insert(0, nouvelle);
    _messages[a.auteur] = <MessageDemo>[];
    return nouvelle;
  }

  /// Ouvre une conversation avec une personne, même sans annonce liée.
  ConversationDemo conversationAvecPersonne(String nom, {String sujet = ''}) {
    final ConversationDemo? existante = conversationAvec(nom);
    if (existante != null) return existante;
    final ConversationDemo nouvelle = ConversationDemo(
      interlocuteur: nom,
      annonce: sujet,
      dernierMessage: 'Nouvelle conversation',
      heure: 'Maintenant',
      nonLus: 0,
    );
    _conversations.insert(0, nouvelle);
    _messages[nom] = <MessageDemo>[];
    return nouvelle;
  }

  List<MessageDemo> messagesAvec(String interlocuteur) =>
      List<MessageDemo>.unmodifiable(
        _messages[interlocuteur] ?? const <MessageDemo>[],
      );

  void marquerLu(String interlocuteur) {
    final int i = _conversations.indexWhere(
      (ConversationDemo c) => c.interlocuteur == interlocuteur,
    );
    if (i < 0 || _conversations[i].nonLus == 0) return;
    _conversations[i] = _conversations[i].copyWith(nonLus: 0);
    notifyListeners();
  }

  void envoyerMessage(String interlocuteur, String contenu, {String? heure}) {
    final String texte = contenu.trim();
    if (texte.isEmpty) return;
    final String h = heure ?? _heureCourante();
    (_messages[interlocuteur] ??= <MessageDemo>[]).add(
      MessageDemo(contenu: texte, heure: h, deMoi: true),
    );
    final int i = _conversations.indexWhere(
      (ConversationDemo c) => c.interlocuteur == interlocuteur,
    );
    if (i >= 0) {
      final ConversationDemo c = _conversations
          .removeAt(i)
          .copyWith(dernierMessage: texte, heure: h, nonLus: 0);
      _conversations.insert(0, c);
    }
    notifyListeners();
  }

  /// Bloque une personne : la conversation disparaît de la messagerie.
  void bloquer(String interlocuteur) {
    _conversations.removeWhere(
      (ConversationDemo c) => c.interlocuteur == interlocuteur,
    );
    _messages.remove(interlocuteur);
    notifyListeners();
  }

  static String _heureCourante() {
    final DateTime d = DateTime.now();
    return '${d.hour.toString().padLeft(2, '0')}:'
        '${d.minute.toString().padLeft(2, '0')}';
  }

  // --- Avis ---------------------------------------------------------------

  late List<AvisDemo> _avis;
  List<AvisDemo> get avis => List<AvisDemo>.unmodifiable(_avis);

  void repondreAvis(AvisDemo a, String reponse) {
    final int i = _avis.indexOf(a);
    if (i < 0 || reponse.trim().isEmpty) return;
    _avis[i] = a.copyWith(reponse: reponse.trim());
    notifyListeners();
  }

  /// Personnes déjà évaluées pendant la session (un seul avis par
  /// cohabitation).
  late Set<String> _evalues;
  bool aEvalue(String nom) => _evalues.contains(nom);

  void publierEvaluation(String nom) {
    _evalues.add(nom);
    notifyListeners();
  }

  // --- Vérification du profil -------------------------------------------

  bool identiteVerifiee = false;

  void verifierIdentite() {
    identiteVerifiee = true;
    notifyListeners();
  }

  // --- Cohabitation -------------------------------------------------------

  bool cohabitationEnCours = true;

  void terminerCohabitation() {
    cohabitationEnCours = false;
    notifyListeners();
  }

  // --- Signalements et modération ----------------------------------------

  late List<SignalementEnAttente> _signalements;
  List<SignalementEnAttente> get signalements =>
      List<SignalementEnAttente>.unmodifiable(_signalements);

  void signaler(SignalementEnAttente s) {
    _signalements.insert(0, s);
    notifyListeners();
  }

  void traiterSignalement(SignalementEnAttente s) {
    _signalements.remove(s);
    notifyListeners();
  }

  // --- Remise à zéro ------------------------------------------------------

  /// Recharge les données de démonstration. Sert aussi entre deux tests.
  void reinitialiser() {
    _profil = null;
    onglet.value = Onglet.accueil;
    requeteRecherche.value = '';
    typeRecherche.value = null;
    _annonces = List<AnnonceDemo>.of(DonneesDemo.annonces);
    _favoris = <String>{
      for (final AnnonceDemo a in DonneesDemo.annonces)
        if (a.favori) a.cle,
    };
    const List<String> statuts = <String>[
      'Publiée',
      'Publiée',
      'Brouillon',
      'Indisponible',
    ];
    _mesAnnonces = <MonAnnonce>[
      for (int i = 0; i < DonneesDemo.annonces.length; i++)
        MonAnnonce(
          annonce: DonneesDemo.annonces[i],
          statut: statuts[i],
          vues: <int>[86, 124, 0, 108][i],
          candidatures: <int>[3, 5, 0, 4][i],
        ),
    ];
    brouillon = null;
    enEdition = null;
    const List<String> categories = <String>[
      'Santé',
      'Tranquillité',
      'Propreté',
      'Visites',
      'Finances',
    ];
    _regles = <RegleDeVie>[
      for (int i = 0; i < DonneesDemo.reglesDeVie.length; i++)
        RegleDeVie(
          titre: DonneesDemo.reglesDeVie[i],
          categorie: categories[i],
          obligatoire: i < 3,
        ),
    ];
    _recues = List<CandidatureDemo>.of(DonneesDemo.candidatures);
    _envoyees = <CandidatureEnvoyee>[
      const CandidatureEnvoyee(
        annonce: 'Studio partagé · Mermoz',
        date: '5 novembre 2026',
        statut: 'Acceptée',
      ),
      const CandidatureEnvoyee(
        annonce: 'Grande chambre · Ouakam',
        date: '28 octobre 2026',
        statut: 'Refusée',
      ),
    ];
    _conversations = List<ConversationDemo>.of(DonneesDemo.conversations);
    _messages = <String, List<MessageDemo>>{
      'Aïssatou D.': List<MessageDemo>.of(DonneesDemo.messages),
      'Moussa F.': <MessageDemo>[
        const MessageDemo(
          contenu: 'Bonjour, je suis intéressée par la place à Point E.',
          heure: '18:02',
          deMoi: true,
        ),
        const MessageDemo(
          contenu: 'On peut faire la visite samedi matin.',
          heure: '18:40',
          deMoi: false,
        ),
      ],
      'Fatou S.': <MessageDemo>[
        const MessageDemo(
          contenu: 'Merci pour votre candidature.',
          heure: '09:15',
          deMoi: false,
        ),
      ],
    };
    _avis = List<AvisDemo>.of(DonneesDemo.avis);
    _evalues = <String>{};
    cohabitationEnCours = true;
    identiteVerifiee = false;
    _signalements = <SignalementEnAttente>[
      const SignalementEnAttente(
        type: 'Annonce',
        cible: 'Studio partagé · Mermoz',
        motif: 'Demande d’argent avant visite',
        quand: 'Il y a 2 h',
      ),
      const SignalementEnAttente(
        type: 'Avis',
        cible: 'Avis sur Ibrahima N.',
        motif: 'Propos déplacés',
        quand: 'Hier',
      ),
    ];
  }
}
