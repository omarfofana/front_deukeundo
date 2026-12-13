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

import 'annonce_repository.dart';
import 'auth_repository.dart';
import 'avis_signalement_repository.dart';
import 'candidature_repository.dart';
import 'donnees_demo.dart';
import 'etat_utilisateur_repository.dart';
import 'messagerie_repository.dart';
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
    this.id,
    required this.type,
    required this.cible,
    required this.motif,
    required this.quand,
  });

  final String? id;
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

  /// Vrai sans Firebase (tests, maquettes) : l'app montre les données de
  /// [DonneesDemo]. `main()` le passe à faux : seules les données Firestore
  /// et celles du compte connecté sont alors affichées.
  bool demo = true;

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

  /// Profils et données Firestore, branchés par `main()` comme [auth].
  ProfilRepository? profils;
  AnnonceRepository? annoncesRepo;
  EtatUtilisateurRepository? etatUtilisateurRepo;
  CandidatureRepository? candidaturesRepo;
  MessagerieRepository? messagerieRepo;
  AvisRepository? avisRepo;
  SignalementRepository? signalementsRepo;

  StreamSubscription<List<ConversationDemo>>? _convSub;

  String? get _uid => auth?.currentUser?.uid;

  /// Charge la session de l'utilisateur Firebase connecté et les données
  /// Firestore associées.
  Future<void> chargerSessionFirebase() async {
    await _chargerDonneesPubliques();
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
    } else {
      // Compte créé avec un numéro : l'adresse Firebase est technique, on
      // garde le numéro et pas l'adresse.
      final String email = utilisateur.email ?? '';
      final bool parTelephone = AuthRepository.estAdresseTelephone(email);
      ouvrirSession(
        email: parTelephone ? '' : email,
        nomComplet: utilisateur.displayName,
        telephone: parTelephone
            ? AuthRepository.telephoneDepuisIdentifiant(email.split('@').first)
            : '',
      );
      _sauverEnLigne();
    }
    await chargerDonneesUtilisateur(utilisateur.uid);
  }

  Future<void> _chargerDonneesPubliques() async {
    if (annoncesRepo != null) {
      try {
        final List<AnnonceDemo> publiques = await annoncesRepo!
            .lirePubliques()
            .timeout(const Duration(seconds: 6));
        if (publiques.isNotEmpty || !demo) _annonces = publiques;
      } on Object catch (e) {
        debugPrint('Annonces Firestore non lues : $e');
      }
    }
    if (avisRepo != null) {
      try {
        final List<AvisDemo> enLigne = await avisRepo!.lireTous().timeout(
          const Duration(seconds: 6),
        );
        if (enLigne.isNotEmpty || !demo) _avis = enLigne;
      } on Object catch (e) {
        debugPrint('Avis Firestore non lus : $e');
      }
    }
    notifyListeners();
  }

  /// Charge les données propres à l'utilisateur connecté (annonces, favoris,
  /// candidatures, messagerie, signalements).
  Future<void> chargerDonneesUtilisateur(String uid) async {
    // Rien ne doit passer d'un compte à l'autre (favoris, messages…).
    if (!demo && uid != _uidCharge) {
      _viderDonneesUtilisateur();
      _uidCharge = uid;
      notifyListeners();
    }
    if (etatUtilisateurRepo != null) {
      try {
        final EtatUtilisateurFirestore? etat = await etatUtilisateurRepo!
            .lire(uid)
            .timeout(const Duration(seconds: 6));
        if (etat != null) {
          _favoris = Set<String>.of(etat.favoris);
          _colocsFavoris = Set<String>.of(etat.colocsFavoris);
          alertesColocs = etat.alertesColocs;
          identiteVerifiee = etat.identiteVerifiee;
          cohabitationEnCours = etat.cohabitationEnCours;
          _evalues = Set<String>.of(etat.evalues);
          if (etat.regles.isNotEmpty) {
            _regles = List<RegleDeVie>.of(etat.regles);
          }
        }
      } on Object catch (e) {
        debugPrint('État utilisateur Firestore non lu : $e');
      }
    }

    if (annoncesRepo != null) {
      try {
        final List<MonAnnonce> miennes = await annoncesRepo!
            .lirePourProprietaire(uid)
            .timeout(const Duration(seconds: 6));
        if (miennes.isNotEmpty || !demo) _mesAnnonces = miennes;
      } on Object catch (e) {
        debugPrint('Mes annonces Firestore non lues : $e');
      }
    }

    if (candidaturesRepo != null) {
      try {
        final List<CandidatureEnvoyee> env = await candidaturesRepo!
            .lireEnvoyees(uid)
            .timeout(const Duration(seconds: 6));
        final List<CandidatureDemo> rec = await candidaturesRepo!
            .lireRecues(uid)
            .timeout(const Duration(seconds: 6));
        if (env.isNotEmpty || !demo) _envoyees = env;
        if (rec.isNotEmpty || !demo) _recues = rec;
      } on Object catch (e) {
        debugPrint('Candidatures Firestore non lues : $e');
      }
    }

    if (messagerieRepo != null) {
      await _convSub?.cancel();
      _convSub = messagerieRepo!
          .ecouterConversations(uid)
          .listen(
            (List<ConversationDemo> convs) {
              if (convs.isEmpty && demo) return;
              _conversations = convs;
              for (final ConversationDemo c in convs) {
                if (c.id != null) {
                  unawaited(
                    messagerieRepo!
                        .lireMessages(c.id!, uid)
                        .then((List<MessageDemo> msgs) {
                          _messages[c.interlocuteur] = msgs;
                          notifyListeners();
                        })
                        .catchError((Object e) {
                          debugPrint('Messages Firestore non lus : $e');
                        }),
                  );
                }
              }
              notifyListeners();
            },
            onError: (Object e) {
              debugPrint('Écoute conversations Firestore : $e');
            },
          );
    }

    if (signalementsRepo != null) {
      try {
        final List<SignalementEnAttente> sig = await signalementsRepo!
            .lirePourAuteur(uid)
            .timeout(const Duration(seconds: 6));
        if (sig.isNotEmpty || !demo) _signalements = sig;
      } on Object catch (e) {
        debugPrint('Signalements Firestore non lus : $e');
      }
    }

    notifyListeners();
  }

  /// Enregistre les préférences et l'état privé de l'utilisateur dans Firestore.
  void _sauverEtatUtilisateur() {
    final String? uid = _uid;
    final EtatUtilisateurRepository? repo = etatUtilisateurRepo;
    if (uid == null || repo == null) return;
    unawaited(
      repo
          .enregistrer(
            uid,
            EtatUtilisateurFirestore(
              favoris: _favoris.toList(),
              colocsFavoris: _colocsFavoris.toList(),
              alertesColocs: alertesColocs,
              identiteVerifiee: identiteVerifiee,
              cohabitationEnCours: cohabitationEnCours,
              evalues: _evalues.toList(),
              regles: _regles,
            ),
          )
          .catchError((Object e) {
            debugPrint('État utilisateur Firestore non enregistré : $e');
          }),
    );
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
    _fermerSession();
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
  void ouvrirSession({
    required String email,
    String? nomComplet,
    String telephone = '',
  }) {
    final List<String> morceaux = (nomComplet ?? '').trim().split(' ')
      ..removeWhere((String m) => m.isEmpty);
    // Sans nom affiché, on part de la partie avant « @ » de l'e-mail.
    if (morceaux.isEmpty) morceaux.add(email.split('@').first);
    _profil = Profil(
      prenom: morceaux.first,
      nom: morceaux.skip(1).join(' '),
      email: email,
      telephone: telephone,
      role: 'Colocataire',
    );
    notifyListeners();
    final String? uid = _uid;
    if (uid != null) unawaited(chargerDonneesUtilisateur(uid));
  }

  void inscrire(Profil profil) {
    _profil = profil;
    _sauverEnLigne();
    _sauverEtatUtilisateur();
    notifyListeners();
  }

  void continuerSansCompte() {
    _profil = null;
    notifyListeners();
  }

  void deconnecter() {
    unawaited(auth?.signOut());
    _fermerSession();
    notifyListeners();
  }

  /// Vide la session. En démo, tout est rechargé ; avec Firebase, seules
  /// les annonces et avis publics restent.
  void _fermerSession() {
    if (demo) {
      reinitialiser();
      return;
    }
    _profil = null;
    onglet.value = Onglet.accueil;
    _viderDonneesUtilisateur();
  }

  void mettreAJourProfil(Profil profil) {
    _profil = profil;
    _sauverEnLigne();
    notifyListeners();
  }

  // --- Navigation principale ---------------------------------------------

  final ValueNotifier<Onglet> onglet = ValueNotifier<Onglet>(Onglet.accueil);

  /// Recherche de l'onglet Explorer : texte saisi et type choisi.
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
    _sauverEtatUtilisateur();
    notifyListeners();
  }

  /// Profils de colocs enregistrés, par nom.
  late Set<String> _colocsFavoris;

  bool estColocFavori(ColocDemo c) => _colocsFavoris.contains(c.nom);

  /// Profils proposés dans « Colocs compatibles ». Ils ne viennent que de
  /// la démo : avec Firebase, la liste reste vide tant que les profils
  /// publics ne sont pas en ligne.
  List<ColocDemo> get colocs => demo ? DonneesDemo.colocs : const <ColocDemo>[];

  List<ColocDemo> get colocsFavoris =>
      colocs.where((ColocDemo c) => _colocsFavoris.contains(c.nom)).toList();

  void basculerColocFavori(ColocDemo c) {
    if (!_colocsFavoris.remove(c.nom)) _colocsFavoris.add(c.nom);
    _sauverEtatUtilisateur();
    notifyListeners();
  }

  /// Alerte quand un nouveau profil compatible s'inscrit.
  bool alertesColocs = true;

  void changerAlertesColocs(bool actives) {
    alertesColocs = actives;
    _sauverEtatUtilisateur();
    notifyListeners();
  }

  late List<MonAnnonce> _mesAnnonces;
  List<MonAnnonce> get mesAnnonces =>
      List<MonAnnonce>.unmodifiable(_mesAnnonces);

  void publierAnnonce(AnnonceDemo annonce, {bool brouillon = false}) {
    final String statut = brouillon ? 'Brouillon' : 'Publiée';
    final MonAnnonce item = MonAnnonce(annonce: annonce, statut: statut);
    _mesAnnonces.insert(0, item);
    if (!brouillon) _annonces.insert(0, annonce);
    notifyListeners();

    final String? uid = _uid;
    final AnnonceRepository? repo = annoncesRepo;
    if (uid == null || repo == null) return;
    unawaited(
      repo
          .creer(uid, annonce, statut: statut)
          .then((String id) {
            final AnnonceDemo avecId = annonce.avecId(id);
            final int i = _mesAnnonces.indexOf(item);
            if (i >= 0) {
              _mesAnnonces[i] = MonAnnonce(annonce: avecId, statut: statut);
            }
            final int j = _annonces.indexOf(annonce);
            if (j >= 0) _annonces[j] = avecId;
            notifyListeners();
          })
          .catchError((Object e) {
            debugPrint('Annonce Firestore non créée : $e');
          }),
    );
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

    final String? id = mienne.annonce.id;
    if (id != null && annoncesRepo != null) {
      unawaited(
        annoncesRepo!.changerStatut(id, nouveau).catchError((Object e) {
          debugPrint('Statut annonce Firestore non mis à jour : $e');
        }),
      );
    }
  }

  void supprimerAnnonce(MonAnnonce mienne) {
    _mesAnnonces.remove(mienne);
    _annonces.remove(mienne.annonce);
    _favoris.remove(mienne.annonce.cle);
    notifyListeners();

    final String? id = mienne.annonce.id;
    if (id != null && annoncesRepo != null) {
      unawaited(
        annoncesRepo!.supprimer(id).catchError((Object e) {
          debugPrint('Annonce Firestore non supprimée : $e');
        }),
      );
    }
  }

  void remplacerAnnonce(MonAnnonce ancienne, AnnonceDemo nouvelle) {
    final int i = _mesAnnonces.indexOf(ancienne);
    if (i < 0) return;
    final String? id = ancienne.annonce.id;
    final AnnonceDemo maj = id != null ? nouvelle.avecId(id) : nouvelle;
    final String statut = ancienne.statut == 'Brouillon'
        ? 'Publiée'
        : ancienne.statut;
    _mesAnnonces[i] = MonAnnonce(
      annonce: maj,
      statut: statut,
      vues: ancienne.vues,
      candidatures: ancienne.candidatures,
    );
    final int j = _annonces.indexOf(ancienne.annonce);
    if (j >= 0) {
      _annonces[j] = maj;
    } else if (statut == 'Publiée') {
      _annonces.insert(0, maj);
    }
    if (_favoris.remove(ancienne.annonce.cle)) _favoris.add(maj.cle);
    notifyListeners();

    if (id != null && annoncesRepo != null) {
      unawaited(
        annoncesRepo!.mettreAJour(id, maj, statut: statut).catchError((
          Object e,
        ) {
          debugPrint('Annonce Firestore non modifiée : $e');
        }),
      );
    }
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
    _sauverEtatUtilisateur();
    notifyListeners();
  }

  void modifierRegle(RegleDeVie ancienne, RegleDeVie nouvelle) {
    final int i = _regles.indexOf(ancienne);
    if (i < 0) return;
    _regles[i] = nouvelle;
    _sauverEtatUtilisateur();
    notifyListeners();
  }

  void supprimerRegle(RegleDeVie regle) {
    _regles.remove(regle);
    _sauverEtatUtilisateur();
    notifyListeners();
  }

  // --- Candidatures -------------------------------------------------------

  late List<CandidatureDemo> _recues;
  List<CandidatureDemo> get candidaturesRecues =>
      List<CandidatureDemo>.unmodifiable(_recues);

  void deciderCandidature(CandidatureDemo c, {required bool accepter}) {
    final int i = _recues.indexOf(c);
    if (i < 0) return;
    final String statut = accepter ? 'Acceptée' : 'Refusée';
    _recues[i] = c.copyWith(statut: statut);
    notifyListeners();

    if (c.id != null && candidaturesRepo != null) {
      unawaited(
        candidaturesRepo!.decider(c.id!, statut).catchError((Object e) {
          debugPrint('Décision candidature Firestore non enregistrée : $e');
        }),
      );
    }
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

    final String? uid = _uid;
    if (uid != null && candidaturesRepo != null) {
      unawaited(
        candidaturesRepo!
            .creer(
              candidatUid: uid,
              candidatNom: nomAffiche,
              proprietaireUid: a.auteur,
              annonceLibelle: a.libelleCourt,
              date: 'Aujourd’hui',
            )
            .catchError((Object e) {
              debugPrint('Candidature Firestore non créée : $e');
              return '';
            }),
      );
    }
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
    final ConversationDemo maj = _conversations[i].copyWith(nonLus: 0);
    _conversations[i] = maj;
    notifyListeners();

    if (maj.id != null && messagerieRepo != null) {
      unawaited(
        messagerieRepo!.marquerLu(maj.id!).catchError((Object e) {
          debugPrint('Statut lu Firestore non enregistré : $e');
        }),
      );
    }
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
    ConversationDemo? conv;
    if (i >= 0) {
      conv = _conversations
          .removeAt(i)
          .copyWith(dernierMessage: texte, heure: h, nonLus: 0);
      _conversations.insert(0, conv);
    }
    notifyListeners();

    final String? uid = _uid;
    final MessagerieRepository? repo = messagerieRepo;
    if (uid == null || repo == null) return;
    if (conv?.id != null) {
      unawaited(
        repo
            .envoyerMessage(
              conversationId: conv!.id!,
              auteurUid: uid,
              contenu: texte,
              heure: h,
            )
            .catchError((Object e) {
              debugPrint('Message Firestore non envoyé : $e');
            }),
      );
    } else {
      final String annonce = conv?.annonce ?? '';
      unawaited(
        repo
            .creerConversation(
              uid: uid,
              interlocuteur: interlocuteur,
              annonce: annonce,
              dernierMessage: texte,
              heure: h,
            )
            .then((String convId) {
              final int idx = _conversations.indexWhere(
                (ConversationDemo c) => c.interlocuteur == interlocuteur,
              );
              if (idx >= 0) {
                _conversations[idx] = _conversations[idx].copyWith(id: convId);
              }
              return repo.envoyerMessage(
                conversationId: convId,
                auteurUid: uid,
                contenu: texte,
                heure: h,
              );
            })
            .catchError((Object e) {
              debugPrint('Conversation Firestore non créée : $e');
            }),
      );
    }
  }

  /// Bloque une personne : la conversation disparaît de la messagerie.
  void bloquer(String interlocuteur) {
    final ConversationDemo? conv = conversationAvec(interlocuteur);
    _conversations.removeWhere(
      (ConversationDemo c) => c.interlocuteur == interlocuteur,
    );
    _messages.remove(interlocuteur);
    notifyListeners();

    if (conv?.id != null && messagerieRepo != null) {
      unawaited(
        messagerieRepo!.supprimer(conv!.id!).catchError((Object e) {
          debugPrint('Conversation Firestore non supprimée : $e');
        }),
      );
    }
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
    final String texte = reponse.trim();
    _avis[i] = a.copyWith(reponse: texte);
    notifyListeners();

    if (a.id != null && avisRepo != null) {
      unawaited(
        avisRepo!.repondre(a.id!, texte).catchError((Object e) {
          debugPrint('Réponse avis Firestore non enregistrée : $e');
        }),
      );
    }
  }

  /// Personnes déjà évaluées pendant la session (un seul avis par
  /// cohabitation).
  late Set<String> _evalues;
  bool aEvalue(String nom) => _evalues.contains(nom);

  void publierEvaluation(String nom) {
    _evalues.add(nom);
    _sauverEtatUtilisateur();
    notifyListeners();
  }

  // --- Vérification du profil -------------------------------------------

  bool identiteVerifiee = false;

  void verifierIdentite() {
    identiteVerifiee = true;
    _sauverEtatUtilisateur();
    notifyListeners();
  }

  // --- Cohabitation -------------------------------------------------------

  bool cohabitationEnCours = true;

  void terminerCohabitation() {
    cohabitationEnCours = false;
    _sauverEtatUtilisateur();
    notifyListeners();
  }

  // --- Signalements et modération ----------------------------------------

  late List<SignalementEnAttente> _signalements;
  List<SignalementEnAttente> get signalements =>
      List<SignalementEnAttente>.unmodifiable(_signalements);

  void signaler(SignalementEnAttente s) {
    _signalements.insert(0, s);
    notifyListeners();

    final String? uid = _uid;
    if (uid != null && signalementsRepo != null) {
      unawaited(
        signalementsRepo!
            .creer(uid, s)
            .then((String id) {
              final int i = _signalements.indexOf(s);
              if (i >= 0) {
                _signalements[i] = SignalementEnAttente(
                  id: id,
                  type: s.type,
                  cible: s.cible,
                  motif: s.motif,
                  quand: s.quand,
                );
              }
            })
            .catchError((Object e) {
              debugPrint('Signalement Firestore non créé : $e');
            }),
      );
    }
  }

  void traiterSignalement(SignalementEnAttente s) {
    _signalements.remove(s);
    notifyListeners();

    if (s.id != null && signalementsRepo != null) {
      unawaited(
        signalementsRepo!.supprimer(s.id!).catchError((Object e) {
          debugPrint('Signalement Firestore non supprimé : $e');
        }),
      );
    }
  }

  // --- Remise à zéro ------------------------------------------------------

  /// Compte dont les données sont chargées (null : aucun).
  String? _uidCharge;

  /// Règles de vie proposées par défaut à un nouveau compte.
  static List<RegleDeVie> _reglesParDefaut() {
    const List<String> categories = <String>[
      'Santé',
      'Tranquillité',
      'Propreté',
      'Visites',
      'Finances',
    ];
    return <RegleDeVie>[
      for (int i = 0; i < DonneesDemo.reglesDeVie.length; i++)
        RegleDeVie(
          titre: DonneesDemo.reglesDeVie[i],
          categorie: categories[i],
          obligatoire: i < 3,
        ),
    ];
  }

  /// Données propres à un compte, vides : rien ne reste du compte précédent.
  void _viderDonneesUtilisateur() {
    unawaited(_convSub?.cancel());
    _convSub = null;
    _uidCharge = null;
    _favoris = <String>{};
    _colocsFavoris = <String>{};
    alertesColocs = true;
    _mesAnnonces = <MonAnnonce>[];
    brouillon = null;
    enEdition = null;
    _regles = _reglesParDefaut();
    _recues = <CandidatureDemo>[];
    _envoyees = <CandidatureEnvoyee>[];
    _conversations = <ConversationDemo>[];
    _messages = <String, List<MessageDemo>>{};
    _evalues = <String>{};
    cohabitationEnCours = false;
    identiteVerifiee = false;
    _signalements = <SignalementEnAttente>[];
  }

  /// Remet l'état à zéro : données de démonstration en mode [demo] (et
  /// entre deux tests), état vide avec Firebase.
  void reinitialiser() {
    _profil = null;
    onglet.value = Onglet.accueil;
    requeteRecherche.value = '';
    typeRecherche.value = null;
    _viderDonneesUtilisateur();
    if (!demo) {
      _annonces = <AnnonceDemo>[];
      _avis = <AvisDemo>[];
      return;
    }
    _colocsFavoris = <String>{'Fatou S.'};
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
      for (int i = 0; i < statuts.length; i++)
        MonAnnonce(
          annonce: DonneesDemo.annonces[i],
          statut: statuts[i],
          vues: <int>[86, 124, 0, 108][i],
          candidatures: <int>[3, 5, 0, 4][i],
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
