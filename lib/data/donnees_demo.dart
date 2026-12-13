/// Données statiques utilisées pour afficher les maquettes d'écrans.
/// Elles seront remplacées par les appels à l'API Spring Boot.
library;

class AnnonceDemo {
  const AnnonceDemo({
    this.id,
    required this.titre,
    required this.quartier,
    required this.ville,
    required this.prix,
    required this.charges,
    required this.type,
    required this.chambres,
    required this.disponibleLe,
    required this.note,
    required this.nombreAvis,
    required this.auteur,
    this.favori = false,
    this.surface = 0,
    this.compatibilite = 0,
    this.colocataires = const <ColocataireDemo>[],
    this.equipements = const <String>[],
    this.meuble = false,
    this.description = '',
    this.adresse = '',
    this.publieIlYa = '',
    this.photos = const <String>[],
  });

  /// Identifiant du document Firestore (`null` pour les données de démo).
  final String? id;
  final String titre;
  final String quartier;
  final String ville;
  final int prix;
  final int charges;
  final String type;
  final int chambres;
  final String disponibleLe;
  final double note;
  final int nombreAvis;
  final String auteur;
  final bool favori;

  /// Surface de la chambre en m² (0 si inconnue).
  final int surface;

  /// Compatibilité avec l'utilisateur, en % (0 si non calculée).
  final int compatibilite;

  /// Personnes qui vivent déjà dans le logement.
  final List<ColocataireDemo> colocataires;

  /// Équipements et règles mis en avant (« Fibre incluse », « Balcon »…).
  final List<String> equipements;
  final bool meuble;
  final String description;

  /// Repère précis : rue, arrêt de bus…
  final String adresse;

  /// « 2 h », « 3 jours »…
  final String publieIlYa;

  /// Chemins des photos (assets), la première sert de couverture.
  /// Vide : l'illustration de [PhotoPlaceholder] prend le relais.
  final List<String> photos;

  /// Photo n° [index], ou `null` s'il n'y en a pas.
  String? photo(int index) =>
      index >= 0 && index < photos.length ? photos[index] : null;

  int get coutTotal => prix + charges;

  /// Type court pour les cartes : « Chambre », « Studio », « Appart »…
  String get typeCourt {
    final String t = titre.toLowerCase();
    if (t.startsWith('studio')) return 'Studio';
    if (t.contains('chambre') || t.contains('place')) return 'Chambre';
    return type == 'Appartement' ? 'Appart' : type;
  }

  /// « Chambre · Sacré-Cœur 3 »
  String get titreCarte => '$typeCourt · $quartier';

  /// Identifiant stable de l'annonce (ID Firestore ou clé de démo).
  String get cle => id ?? '$titre|$quartier';

  AnnonceDemo avecId(String nouveauId) => AnnonceDemo(
    id: nouveauId,
    titre: titre,
    quartier: quartier,
    ville: ville,
    prix: prix,
    charges: charges,
    type: type,
    chambres: chambres,
    disponibleLe: disponibleLe,
    note: note,
    nombreAvis: nombreAvis,
    auteur: auteur,
    favori: favori,
    surface: surface,
    compatibilite: compatibilite,
    colocataires: colocataires,
    equipements: equipements,
    meuble: meuble,
    description: description,
    adresse: adresse,
    publieIlYa: publieIlYa,
    photos: photos,
  );

  /// Libellé court : « Chambre meublée · Sacré-Cœur 3 ».
  /// Les mots de liaison en fin de libellé sont retirés : « Chambre dans
  /// loft… » donne « Chambre · Almadies ».
  String get libelleCourt {
    const Set<String> liaisons = <String>{'dans', 'avec', 'à', 'en', 'de'};
    final List<String> mots = titre.split(' ');
    final List<String> debut = mots.length > 2 ? mots.take(2).toList() : mots;
    if (debut.length > 1 && liaisons.contains(debut.last.toLowerCase())) {
      debut.removeLast();
    }
    return '${debut.join(' ')} · $quartier';
  }
}

/// Personne qui vit déjà dans un logement.
class ColocataireDemo {
  const ColocataireDemo({
    required this.prenom,
    required this.age,
    required this.detail,
    this.verifie = true,
  });

  final String prenom;
  final int age;

  /// « Étudiante · Cuisine le soir »
  final String detail;
  final bool verifie;
}

/// Profil proposé dans l'onglet « Colocs compatibles ».
class ColocDemo {
  const ColocDemo({
    required this.nom,
    required this.prenom,
    required this.age,
    required this.metier,
    required this.projet,
    required this.citation,
    required this.criteres,
    required this.compatibilite,
    required this.criteresCommuns,
    required this.proposeUnBien,
    this.verifie = true,
  });

  /// Nom utilisé dans la messagerie (« Aïssatou D. »).
  final String nom;
  final String prenom;
  final int age;
  final String metier;

  /// « Propose Sacré-Cœur 3 » ou « Cherche Point E / Mermoz ».
  final String projet;
  final String citation;
  final List<String> criteres;
  final int compatibilite;

  /// Sur 5 critères (budget, quartier, tabac, rythme, animaux).
  final int criteresCommuns;
  final bool proposeUnBien;
  final bool verifie;
}

class ConversationDemo {
  const ConversationDemo({
    this.id,
    required this.interlocuteur,
    required this.annonce,
    required this.dernierMessage,
    required this.heure,
    required this.nonLus,
    this.enLigne = false,
  });

  final String? id;
  final String interlocuteur;
  final String annonce;
  final String dernierMessage;
  final String heure;
  final int nonLus;
  final bool enLigne;

  ConversationDemo copyWith({
    String? id,
    String? dernierMessage,
    String? heure,
    int? nonLus,
  }) {
    return ConversationDemo(
      id: id ?? this.id,
      interlocuteur: interlocuteur,
      annonce: annonce,
      dernierMessage: dernierMessage ?? this.dernierMessage,
      heure: heure ?? this.heure,
      nonLus: nonLus ?? this.nonLus,
      enLigne: enLigne,
    );
  }
}

class MessageDemo {
  const MessageDemo({
    required this.contenu,
    required this.heure,
    required this.deMoi,
  });

  final String contenu;
  final String heure;
  final bool deMoi;
}

class CandidatureDemo {
  const CandidatureDemo({
    this.id,
    required this.candidat,
    required this.annonce,
    required this.date,
    required this.statut,
    required this.exigencesAcceptees,
  });

  final String? id;
  final String candidat;
  final String annonce;
  final String date;
  final String statut;
  final bool exigencesAcceptees;

  CandidatureDemo copyWith({String? statut}) {
    return CandidatureDemo(
      id: id,
      candidat: candidat,
      annonce: annonce,
      date: date,
      statut: statut ?? this.statut,
      exigencesAcceptees: exigencesAcceptees,
    );
  }
}

class AvisDemo {
  const AvisDemo({
    this.id,
    required this.auteur,
    required this.role,
    required this.note,
    required this.date,
    required this.commentaire,
    this.reponse,
  });

  final String? id;
  final String auteur;
  final String role;
  final double note;
  final String date;
  final String commentaire;
  final String? reponse;

  AvisDemo copyWith({String? reponse}) {
    return AvisDemo(
      id: id,
      auteur: auteur,
      role: role,
      note: note,
      date: date,
      commentaire: commentaire,
      reponse: reponse ?? this.reponse,
    );
  }
}

/// Photos d'intérieurs livrées avec l'app (`assets/images/annonces/`).
abstract final class PhotosDemo {
  static const String _dossier = 'assets/images/annonces';

  static const String salonClim = '$_dossier/salon_clim.jpg';
  static const String salonBar = '$_dossier/salon_bar.jpg';
  static const String duplex = '$_dossier/duplex.jpg';
  static const String salleAManger = '$_dossier/salle_a_manger.jpg';
  static const String studioCuisine = '$_dossier/studio_cuisine.jpg';
  static const String salonFauteuils = '$_dossier/salon_fauteuils.jpg';
  static const String salonCuir = '$_dossier/salon_cuir.jpg';
  static const String salonRetro = '$_dossier/salon_retro.jpg';
  static const String salonLoft = '$_dossier/salon_loft.jpg';
  static const String salonBois = '$_dossier/salon_bois.jpg';

  /// Photothèque proposée dans le formulaire de publication.
  static const List<String> toutes = <String>[
    salonClim,
    salonBar,
    duplex,
    salleAManger,
    studioCuisine,
    salonFauteuils,
    salonCuir,
    salonRetro,
    salonLoft,
    salonBois,
  ];
}

abstract final class DonneesDemo {
  static const List<AnnonceDemo> annonces = <AnnonceDemo>[
    AnnonceDemo(
      titre: 'Chambre meublée dans appartement partagé',
      quartier: 'Sacré-Cœur 3',
      ville: 'Dakar',
      prix: 95000,
      charges: 15000,
      type: 'Appartement',
      chambres: 3,
      disponibleLe: '1er décembre',
      note: 4.6,
      nombreAvis: 12,
      auteur: 'Aïssatou D.',
      favori: true,
      surface: 14,
      compatibilite: 94,
      meuble: true,
      publieIlYa: '2 h',
      photos: <String>[
        PhotosDemo.salonClim,
        PhotosDemo.salonBar,
        PhotosDemo.salleAManger,
      ],
      adresse: 'Près de la VDN, Sacré-Cœur 3 · Arrêt Dakar Dem Dikk (3 min)',
      description:
          'Appartement traversant au 2e étage avec grand salon lumineux et '
          'cuisine équipée. La chambre donne sur une cour calme, avec lit '
          'double, bureau et grand placard.',
      equipements: <String>[
        'Wi-Fi inclus',
        'Lave-linge',
        'Balcon',
        'Non-fumeur',
      ],
      colocataires: <ColocataireDemo>[
        ColocataireDemo(
          prenom: 'Aïssatou',
          age: 26,
          detail: 'Architecte · Cuisine le soir',
        ),
        ColocataireDemo(
          prenom: 'Cheikh',
          age: 28,
          detail: 'Développeur · Calme en semaine',
        ),
      ],
    ),
    AnnonceDemo(
      titre: 'Place libre en colocation étudiante',
      quartier: 'Point E',
      ville: 'Dakar',
      prix: 70000,
      charges: 10000,
      type: 'Appartement',
      chambres: 4,
      disponibleLe: '15 décembre',
      note: 4.2,
      nombreAvis: 7,
      auteur: 'Moussa F.',
      surface: 12,
      compatibilite: 89,
      meuble: true,
      publieIlYa: '1 jour',
      photos: <String>[PhotosDemo.duplex, PhotosDemo.salonFauteuils],
      adresse: 'Rue de Kaolack, Point E · 5 min de l’UCAD',
      description:
          'Grande colocation étudiante de quatre chambres, à deux pas de '
          'l’université. Cuisine partagée et salon avec espace de travail.',
      equipements: <String>['Wi-Fi inclus', 'Bureau', 'Gardien'],
      colocataires: <ColocataireDemo>[
        ColocataireDemo(
          prenom: 'Moussa',
          age: 23,
          detail: 'Étudiant en droit · Lève-tôt',
        ),
      ],
    ),
    AnnonceDemo(
      titre: 'Studio partagé proche université',
      quartier: 'Mermoz',
      ville: 'Dakar',
      prix: 60000,
      charges: 8000,
      type: 'Studio',
      chambres: 2,
      disponibleLe: 'Immédiatement',
      note: 4.8,
      nombreAvis: 23,
      auteur: 'Fatou S.',
      surface: 28,
      compatibilite: 84,
      publieIlYa: '3 jours',
      photos: <String>[PhotosDemo.studioCuisine, PhotosDemo.salonBar],
      adresse: 'Mermoz Pyrotechnie · Proche université',
      description:
          'Studio partagé à deux, avec coin cuisine et salle d’eau. Idéal '
          'pour un étudiant ou une jeune active.',
      equipements: <String>['Climatisation', 'Balcon'],
    ),
    AnnonceDemo(
      titre: 'Grande chambre dans villa calme',
      quartier: 'Ouakam',
      ville: 'Dakar',
      prix: 120000,
      charges: 20000,
      type: 'Villa',
      chambres: 5,
      disponibleLe: '1er janvier',
      note: 4.4,
      nombreAvis: 9,
      auteur: 'Ibrahima N.',
      favori: true,
      surface: 18,
      compatibilite: 78,
      meuble: true,
      publieIlYa: '1 semaine',
      photos: <String>[
        PhotosDemo.salonCuir,
        PhotosDemo.salonRetro,
        PhotosDemo.salonBois,
        PhotosDemo.salleAManger,
        PhotosDemo.salonLoft,
      ],
      adresse: 'Ouakam, près du Monument de la Renaissance',
      description:
          'Grande chambre dans une villa calme avec jardin. Salle d’eau '
          'privée et accès à la terrasse.',
      equipements: <String>['Salle d’eau privée', 'Jardin', 'Parking'],
      colocataires: <ColocataireDemo>[
        ColocataireDemo(
          prenom: 'Ibrahima',
          age: 34,
          detail: 'Enseignant · Calme',
        ),
        ColocataireDemo(
          prenom: 'Mariama',
          age: 27,
          detail: 'Infirmière · Horaires décalés',
        ),
      ],
    ),
    AnnonceDemo(
      titre: 'Chambre dans loft avec vue sur mer',
      quartier: 'Almadies',
      ville: 'Dakar',
      prix: 175000,
      charges: 25000,
      type: 'Appartement',
      chambres: 3,
      disponibleLe: '1er janvier',
      note: 4.9,
      nombreAvis: 18,
      auteur: 'Khady N.',
      favori: true,
      surface: 20,
      compatibilite: 91,
      meuble: true,
      publieIlYa: '5 h',
      photos: <String>[
        PhotosDemo.salonLoft,
        PhotosDemo.salonBois,
        PhotosDemo.salleAManger,
        PhotosDemo.salonCuir,
      ],
      adresse: 'Route des Almadies · 2 min de la plage de Ngor',
      description:
          'Loft lumineux au dernier étage d’une résidence sécurisée, avec '
          'grande baie vitrée sur l’océan. Salon double, bibliothèque et '
          'cuisine ouverte. La chambre a sa propre salle d’eau.',
      equipements: <String>[
        'Climatisation',
        'Fibre incluse',
        'Salle d’eau privée',
        'Gardien',
        'Groupe électrogène',
      ],
      colocataires: <ColocataireDemo>[
        ColocataireDemo(
          prenom: 'Khady',
          age: 30,
          detail: 'Consultante · Télétravail le lundi',
        ),
        ColocataireDemo(
          prenom: 'Léa',
          age: 27,
          detail: 'Volontaire ONG · Sportive',
          verifie: false,
        ),
      ],
    ),
    AnnonceDemo(
      titre: 'Chambre dans duplex avec terrasse',
      quartier: 'Fann Résidence',
      ville: 'Dakar',
      prix: 130000,
      charges: 20000,
      type: 'Duplex',
      chambres: 4,
      disponibleLe: '15 décembre',
      note: 4.7,
      nombreAvis: 14,
      auteur: 'Ousmane D.',
      surface: 16,
      compatibilite: 88,
      meuble: true,
      publieIlYa: '1 jour',
      photos: <String>[
        PhotosDemo.duplex,
        PhotosDemo.salleAManger,
        PhotosDemo.studioCuisine,
      ],
      adresse: 'Fann Résidence, près de l’hôpital de Fann · Bus 7 et 8',
      description:
          'Duplex de quatre chambres avec escalier en bois, grande table de '
          'repas et terrasse sur le toit pour les soirées. À 10 min à pied '
          'de l’UCAD.',
      equipements: <String>[
        'Wi-Fi inclus',
        'Terrasse',
        'Lave-linge',
        'Cuisine équipée',
      ],
      colocataires: <ColocataireDemo>[
        ColocataireDemo(
          prenom: 'Ousmane',
          age: 29,
          detail: 'Ingénieur réseaux · Joue de la kora',
        ),
        ColocataireDemo(
          prenom: 'Binta',
          age: 24,
          detail: 'Doctorante · Bibliothèque le soir',
        ),
        ColocataireDemo(
          prenom: 'Pape',
          age: 26,
          detail: 'Photographe · Horaires variables',
        ),
      ],
    ),
    AnnonceDemo(
      titre: 'Chambre dans appartement rétro',
      quartier: 'Plateau',
      ville: 'Dakar',
      prix: 110000,
      charges: 15000,
      type: 'Appartement',
      chambres: 3,
      disponibleLe: 'Immédiatement',
      note: 4.5,
      nombreAvis: 6,
      auteur: 'Marie-Claire S.',
      surface: 15,
      compatibilite: 86,
      meuble: true,
      publieIlYa: '2 jours',
      photos: <String>[PhotosDemo.salonRetro, PhotosDemo.salonFauteuils],
      adresse: 'Rue Carnot, Plateau · 5 min de la place de l’Indépendance',
      description:
          'Appartement de caractère de 75 m² : parquet, moulures et grandes '
          'fenêtres. Idéal pour travailler au Plateau sans les embouteillages.',
      equipements: <String>['Wi-Fi inclus', 'Ascenseur', 'Non-fumeur'],
      colocataires: <ColocataireDemo>[
        ColocataireDemo(
          prenom: 'Marie-Claire',
          age: 31,
          detail: 'Avocate · Calme en semaine',
        ),
      ],
    ),
    AnnonceDemo(
      titre: 'Appartement moderne à partager à deux',
      quartier: 'Ngor',
      ville: 'Dakar',
      prix: 150000,
      charges: 20000,
      type: 'Appartement',
      chambres: 2,
      disponibleLe: '1er février',
      note: 4.3,
      nombreAvis: 4,
      auteur: 'Babacar T.',
      surface: 22,
      compatibilite: 80,
      meuble: true,
      publieIlYa: '4 jours',
      photos: <String>[
        PhotosDemo.salonBar,
        PhotosDemo.salonClim,
        PhotosDemo.studioCuisine,
      ],
      adresse: 'Ngor village, près de l’embarcadère',
      description:
          'Deux chambres, salon avec bar et cuisine américaine. Je cherche une '
          'personne pour partager l’appartement et les charges à parts égales.',
      equipements: <String>['Climatisation', 'Wi-Fi inclus', 'Parking'],
      colocataires: <ColocataireDemo>[
        ColocataireDemo(
          prenom: 'Babacar',
          age: 32,
          detail: 'Chef cuisinier · Rentre tard',
        ),
      ],
    ),
  ];

  static const List<ColocDemo> colocs = <ColocDemo>[
    ColocDemo(
      nom: 'Aïssatou D.',
      prenom: 'Aïssatou',
      age: 26,
      metier: 'Architecte',
      projet: 'Propose Sacré-Cœur 3',
      citation:
          'J’aime cuisiner le soir, marcher sur la corniche le dimanche et '
          'garder des espaces communs propres.',
      criteres: <String>['Non-fumeuse', 'Calme en semaine', '95 000 FCFA'],
      compatibilite: 94,
      criteresCommuns: 4,
      proposeUnBien: true,
    ),
    ColocDemo(
      nom: 'Khady N.',
      prenom: 'Khady',
      age: 30,
      metier: 'Consultante',
      projet: 'Propose Almadies',
      citation:
          'Je télétravaille le lundi et je nage le matin. Je cherche une '
          'personne ordonnée qui aime les repas partagés du dimanche.',
      criteres: <String>['Non-fumeuse', 'Télétravail', '175 000 FCFA'],
      compatibilite: 91,
      criteresCommuns: 4,
      proposeUnBien: true,
    ),
    ColocDemo(
      nom: 'Fatou S.',
      prenom: 'Fatou',
      age: 25,
      metier: 'Cheffe de projet',
      projet: 'Cherche Mermoz / Point E',
      citation:
          'En télétravail deux jours par semaine, partante pour des dîners '
          'en coloc de temps en temps.',
      criteres: <String>['Télétravail', 'Lève-tôt', 'Budget 80 000 FCFA'],
      compatibilite: 89,
      criteresCommuns: 3,
      proposeUnBien: false,
    ),
    ColocDemo(
      nom: 'Ousmane D.',
      prenom: 'Ousmane',
      age: 29,
      metier: 'Ingénieur réseaux',
      projet: 'Propose Fann Résidence',
      citation:
          'Ambiance détendue mais respect du calme après 22h. On se retrouve '
          'souvent sur la terrasse le vendredi soir.',
      criteres: <String>['Calme après 22h', 'Musique', '130 000 FCFA'],
      compatibilite: 88,
      criteresCommuns: 4,
      proposeUnBien: true,
    ),
    ColocDemo(
      nom: 'Moussa F.',
      prenom: 'Moussa',
      age: 23,
      metier: 'Étudiant en droit',
      projet: 'Propose Point E',
      citation:
          'Discret et respectueux des horaires, je cherche des colocs '
          'sérieux pour la rentrée.',
      criteres: <String>['Non-fumeur', 'Étudiant', '70 000 FCFA'],
      compatibilite: 84,
      criteresCommuns: 3,
      proposeUnBien: true,
    ),
    ColocDemo(
      nom: 'Ndèye F.',
      prenom: 'Ndèye',
      age: 29,
      metier: 'Comptable',
      projet: 'Cherche Ouakam / Ngor',
      citation:
          'Organisée et calme, j’aime les colocations où l’on partage un '
          'repas de temps en temps.',
      criteres: <String>['Calme', 'Animaux acceptés', 'Budget 110 000 FCFA'],
      compatibilite: 81,
      criteresCommuns: 3,
      proposeUnBien: false,
      verifie: false,
    ),
  ];

  static const List<String> reglesDeVie = <String>[
    'Non-fumeur à l’intérieur du logement',
    'Pas de fête après 22h en semaine',
    'Ménage des parties communes à tour de rôle',
    'Visiteurs annoncés au moins 24h à l’avance',
    'Participation aux charges le 5 de chaque mois',
  ];

  static const List<ConversationDemo> conversations = <ConversationDemo>[
    ConversationDemo(
      interlocuteur: 'Khady N.',
      annonce: 'Chambre · Almadies',
      dernierMessage: 'La vue est encore plus belle au coucher du soleil 🌅',
      heure: '16:05',
      nonLus: 1,
      enLigne: true,
    ),
    ConversationDemo(
      interlocuteur: 'Aïssatou D.',
      annonce: 'Chambre meublée · Sacré-Cœur 3',
      dernierMessage: 'Bonjour, la chambre est toujours disponible ?',
      heure: '14:32',
      nonLus: 2,
      enLigne: true,
    ),
    ConversationDemo(
      interlocuteur: 'Moussa F.',
      annonce: 'Place libre · Point E',
      dernierMessage: 'On peut faire la visite samedi matin.',
      heure: 'Hier',
      nonLus: 0,
    ),
    ConversationDemo(
      interlocuteur: 'Fatou S.',
      annonce: 'Studio partagé · Mermoz',
      dernierMessage: 'Merci pour votre candidature.',
      heure: 'Lun',
      nonLus: 0,
    ),
    ConversationDemo(
      interlocuteur: 'Ousmane D.',
      annonce: 'Chambre · Fann Résidence',
      dernierMessage: 'Tu peux passer voir le duplex jeudi après 18h.',
      heure: 'Dim',
      nonLus: 0,
    ),
  ];

  static const List<MessageDemo> messages = <MessageDemo>[
    MessageDemo(
      contenu: 'Bonjour, la chambre est toujours disponible ?',
      heure: '14:20',
      deMoi: true,
    ),
    MessageDemo(
      contenu: 'Bonjour ! Oui, elle est libre à partir du 1er décembre.',
      heure: '14:25',
      deMoi: false,
    ),
    MessageDemo(
      contenu: 'Le prix de 95 000 FCFA inclut-il les charges ?',
      heure: '14:28',
      deMoi: true,
    ),
    MessageDemo(
      contenu:
          'Non, comptez 15 000 FCFA de charges en plus (eau, électricité).',
      heure: '14:30',
      deMoi: false,
    ),
    MessageDemo(
      contenu: 'Parfait. Une visite serait possible ce week-end ?',
      heure: '14:32',
      deMoi: true,
    ),
  ];

  static const List<CandidatureDemo> candidatures = <CandidatureDemo>[
    CandidatureDemo(
      candidat: 'Awa Diallo',
      annonce: 'Chambre meublée · Sacré-Cœur 3',
      date: '12 novembre 2026',
      statut: 'En attente',
      exigencesAcceptees: true,
    ),
    CandidatureDemo(
      candidat: 'Cheikh Ba',
      annonce: 'Chambre meublée · Sacré-Cœur 3',
      date: '10 novembre 2026',
      statut: 'Acceptée',
      exigencesAcceptees: true,
    ),
    CandidatureDemo(
      candidat: 'Léa Martin',
      annonce: 'Place libre · Point E',
      date: '11 novembre 2026',
      statut: 'En attente',
      exigencesAcceptees: true,
    ),
    CandidatureDemo(
      candidat: 'Ndèye Fall',
      annonce: 'Place libre · Point E',
      date: '8 novembre 2026',
      statut: 'Refusée',
      exigencesAcceptees: false,
    ),
  ];

  static const List<AvisDemo> avis = <AvisDemo>[
    AvisDemo(
      auteur: 'Moussa F.',
      role: 'Ancien colocataire',
      note: 5,
      date: 'Octobre 2026',
      commentaire:
          'Colocataire très respectueux des règles communes, paiement toujours à '
          'l’heure. Je recommande sans hésiter.',
      reponse: 'Merci beaucoup Moussa, ce fut une très bonne colocation.',
    ),
    AvisDemo(
      auteur: 'Fatou S.',
      role: 'Propriétaire',
      note: 4,
      date: 'Août 2026',
      commentaire:
          'Logement conforme à l’annonce et bonne communication pendant toute '
          'la durée du séjour.',
    ),
    AvisDemo(
      auteur: 'Ousmane D.',
      role: 'Colocataire',
      note: 4.5,
      date: 'Juin 2026',
      commentaire:
          'Toujours partant pour aider et très soigneux dans la cuisine. '
          'Une colocation agréable à Fann.',
    ),
  ];

  static const List<String> criteresEvaluation = <String>[
    'Respect des règles de vie',
    'Propreté',
    'Communication',
    'Ponctualité des paiements',
    'Convivialité',
  ];
}
