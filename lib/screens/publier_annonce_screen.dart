import 'package:material_ui/material_ui.dart';

import '../data/donnees_demo.dart';
import '../data/etat_app.dart';
import '../navigation.dart';
import '../theme/app_colors.dart';
import '../widgets/champ_texte.dart';
import '../widgets/format.dart';
import '../widgets/photo_placeholder.dart';
import '../widgets/titre_section.dart';
import 'regles_de_vie_screen.dart';

/// Formulaire de publication d'une annonce (propriétaire).
class PublierAnnonceScreen extends StatefulWidget {
  const PublierAnnonceScreen({super.key, this.existante});

  /// Annonce à modifier ; `null` pour une nouvelle annonce.
  final MonAnnonce? existante;

  @override
  State<PublierAnnonceScreen> createState() => _PublierAnnonceScreenState();
}

class _PublierAnnonceScreenState extends State<PublierAnnonceScreen> {
  static const List<String> _typesLogement = <String>[
    'Appartement',
    'Studio',
    'Villa',
    'Maison',
  ];

  static const List<String> _listeEquipements = <String>[
    'Meublé',
    'Wi-Fi',
    'Climatisation',
    'Eau incluse',
    'Électricité incluse',
    'Cuisine équipée',
    'Parking',
    'Gardien',
  ];

  final TextEditingController _titre = TextEditingController();
  final TextEditingController _description = TextEditingController();
  final TextEditingController _ville = TextEditingController(text: 'Dakar');
  final TextEditingController _quartier = TextEditingController();
  final TextEditingController _adresse = TextEditingController();
  final TextEditingController _chambres = TextEditingController();
  final TextEditingController _libres = TextEditingController();
  final TextEditingController _loyer = TextEditingController();
  final TextEditingController _charges = TextEditingController();
  final TextEditingController _caution = TextEditingController();

  String _type = 'Appartement';
  DateTime? _disponible;
  int _nbPhotos = 0;
  final Set<String> _equipementsChoisis = <String>{'Meublé', 'Wi-Fi'};
  final Map<String, String> _erreurs = <String, String>{};

  bool get _modification => widget.existante != null;

  @override
  void initState() {
    super.initState();
    final AnnonceDemo? a = widget.existante?.annonce;
    if (a != null) {
      _titre.text = a.titre;
      _ville.text = a.ville;
      _quartier.text = a.quartier;
      _chambres.text = '${a.chambres}';
      _libres.text = '1';
      _loyer.text = '${a.prix}';
      _charges.text = '${a.charges}';
      _type = _typesLogement.contains(a.type) ? a.type : _typesLogement.first;
      _nbPhotos = 3;
    }
  }

  @override
  void dispose() {
    for (final TextEditingController c in <TextEditingController>[
      _titre,
      _description,
      _ville,
      _quartier,
      _adresse,
      _chambres,
      _libres,
      _loyer,
      _charges,
      _caution,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  int? _entier(TextEditingController c) =>
      int.tryParse(c.text.replaceAll(RegExp(r'[^0-9]'), ''));

  /// Construit l'annonce à partir du formulaire, ou `null` si incomplet.
  AnnonceDemo? _construire({bool strict = true}) {
    final Map<String, String> erreurs = <String, String>{
      if (_titre.text.trim().length < 5)
        'titre': 'Donnez un titre à l’annonce.',
      if (_quartier.text.trim().isEmpty) 'quartier': 'Obligatoire',
      if (_ville.text.trim().isEmpty) 'ville': 'Obligatoire',
      if ((_entier(_chambres) ?? 0) < 1) 'chambres': 'Au moins 1',
      if ((_entier(_loyer) ?? 0) < 1000) 'loyer': 'Indiquez le loyer.',
    };
    if (strict) {
      setState(() {
        _erreurs
          ..clear()
          ..addAll(erreurs);
      });
      if (erreurs.isNotEmpty) {
        afficherMessage(context, 'Complétez les champs signalés.');
        return null;
      }
    }
    final AnnonceDemo? ancienne = widget.existante?.annonce;
    final String auteur = EtatApp.instance.connecte
        ? '${EtatApp.instance.profil!.prenom} '
                  '${EtatApp.instance.profil!.nom.isEmpty ? '' : '${EtatApp.instance.profil!.nom[0]}.'}'
              .trim()
        : 'Vous';
    return AnnonceDemo(
      titre: _titre.text.trim().isEmpty
          ? 'Annonce sans titre'
          : _titre.text.trim(),
      quartier: _quartier.text.trim().isEmpty
          ? 'Quartier à préciser'
          : _quartier.text.trim(),
      ville: _ville.text.trim().isEmpty ? 'Dakar' : _ville.text.trim(),
      prix: _entier(_loyer) ?? 0,
      charges: _entier(_charges) ?? 0,
      type: _type,
      chambres: _entier(_chambres) ?? 1,
      disponibleLe: _disponible == null
          ? (ancienne?.disponibleLe ?? 'Immédiatement')
          : formatDateCourte(_disponible!),
      note: ancienne?.note ?? 0,
      nombreAvis: ancienne?.nombreAvis ?? 0,
      auteur: ancienne?.auteur ?? auteur,
    );
  }

  void _enregistrerBrouillon() {
    final AnnonceDemo? a = _construire(strict: false);
    if (a == null) return;
    final MonAnnonce? existante = widget.existante;
    if (existante != null) {
      EtatApp.instance.remplacerAnnonce(existante, a);
    } else {
      EtatApp.instance.publierAnnonce(a, brouillon: true);
    }
    afficherMessage(context, 'Brouillon enregistré dans « Mes annonces »');
    Navigator.of(context).maybePop();
  }

  void _continuer() {
    final AnnonceDemo? a = _construire();
    if (a == null) return;
    EtatApp.instance
      ..brouillon = a
      ..enEdition = widget.existante;
    ouvrir<void>(context, const ReglesDeVieScreen(publication: true));
  }

  Future<void> _choisirDate() async {
    final DateTime maintenant = DateTime.now();
    final DateTime? d = await showDatePicker(
      context: context,
      initialDate: _disponible ?? maintenant,
      firstDate: DateTime(maintenant.year, maintenant.month, maintenant.day),
      lastDate: DateTime(maintenant.year + 2),
      cancelText: 'Annuler',
      confirmText: 'Valider',
    );
    if (d != null) setState(() => _disponible = d);
  }

  Future<void> _choisirType() async {
    final String? choix = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final String t in _typesLogement)
              ListTile(
                title: Text(t),
                trailing: t == _type
                    ? const Icon(Icons.check_rounded, color: AppColors.sarcelle)
                    : null,
                onTap: () => Navigator.of(context).pop(t),
              ),
          ],
        ),
      ),
    );
    if (choix != null) setState(() => _type = choix);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        leading: const CloseButton(),
        title: Text(
          _modification ? 'Modifier l’annonce' : 'Publier une annonce',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: _enregistrerBrouillon,
            child: const Text('Brouillon'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: <Widget>[
          _progression(context),
          const SizedBox(height: 24),
          const TitreSection(titre: 'Photos du logement'),
          const SizedBox(height: 12),
          _photos(),
          const SizedBox(height: 24),
          const TitreSection(titre: 'Informations principales'),
          const SizedBox(height: 14),
          ChampTexte(
            libelle: 'Titre de l’annonce',
            placeholder: 'Chambre meublée dans appartement partagé',
            controleur: _titre,
            erreur: _erreurs['titre'],
          ),
          const SizedBox(height: 18),
          ChampTexte(
            libelle: 'Description',
            placeholder: 'Décrivez le logement, l’ambiance, le quartier…',
            lignes: 5,
            controleur: _description,
          ),
          const SizedBox(height: 24),
          const TitreSection(titre: 'Localisation'),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: ChampTexte(
                  libelle: 'Ville',
                  placeholder: 'Dakar',
                  controleur: _ville,
                  erreur: _erreurs['ville'],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ChampTexte(
                  libelle: 'Quartier',
                  placeholder: 'Sacré-Cœur 3',
                  controleur: _quartier,
                  erreur: _erreurs['quartier'],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ChampTexte(
            libelle: 'Adresse',
            placeholder: 'Rue, repère proche',
            icone: Icons.place_outlined,
            aide: 'Seule une adresse approximative est montrée aux visiteurs.',
            controleur: _adresse,
          ),
          const SizedBox(height: 24),
          const TitreSection(titre: 'Logement'),
          const SizedBox(height: 14),
          _selecteur(context, 'Type de logement', _type, _choisirType),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: ChampTexte(
                  libelle: 'Nombre de chambres',
                  placeholder: '3',
                  clavier: TextInputType.number,
                  controleur: _chambres,
                  erreur: _erreurs['chambres'],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ChampTexte(
                  libelle: 'Chambres libres',
                  placeholder: '1',
                  clavier: TextInputType.number,
                  controleur: _libres,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const TitreSection(titre: 'Conditions financières'),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: ChampTexte(
                  libelle: 'Loyer mensuel (FCFA)',
                  placeholder: '95 000',
                  clavier: TextInputType.number,
                  controleur: _loyer,
                  erreur: _erreurs['loyer'],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ChampTexte(
                  libelle: 'Charges (FCFA)',
                  placeholder: '15 000',
                  clavier: TextInputType.number,
                  controleur: _charges,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ChampTexte(
            libelle: 'Caution demandée',
            placeholder: '2 mois de loyer',
            icone: Icons.account_balance_wallet_outlined,
            controleur: _caution,
          ),
          const SizedBox(height: 18),
          _selecteur(
            context,
            'Disponible à partir du',
            _disponible == null ? 'Immédiatement' : formatDate(_disponible!),
            _choisirDate,
          ),
          const SizedBox(height: 24),
          const TitreSection(titre: 'Équipements'),
          const SizedBox(height: 12),
          _equipements(),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: _continuer,
            child: const Text('Continuer vers les règles de vie'),
          ),
        ],
      ),
    );
  }

  Widget _progression(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Text('Étape 1 sur 3', style: Theme.of(context).textTheme.bodySmall),
            const Spacer(),
            const Text(
              'Le logement',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.sarcelle,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: const LinearProgressIndicator(
            value: 1 / 3,
            minHeight: 6,
            backgroundColor: AppColors.bordure,
            color: AppColors.sarcelle,
          ),
        ),
      ],
    );
  }

  Widget _photos() {
    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _nbPhotos + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (BuildContext context, int index) {
          if (index == 0) {
            return GestureDetector(
              onTap: () => setState(() => _nbPhotos++),
              child: Container(
                width: 96,
                decoration: BoxDecoration(
                  color: AppColors.sarcelleVoile,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.sarcelle),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(Icons.add_a_photo_outlined, color: AppColors.sarcelle),
                    SizedBox(height: 6),
                    Text(
                      'Ajouter',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.sarcelle,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          return Stack(
            children: <Widget>[
              SizedBox(
                width: 96,
                child: PhotoPlaceholder(hauteur: 96, rayon: 14, teinte: index),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: GestureDetector(
                  onTap: () => setState(() => _nbPhotos--),
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: AppColors.encre.withValues(alpha: 0.6),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _selecteur(
    BuildContext context,
    String libelle,
    String valeur,
    VoidCallback onTap,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          libelle,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.texte,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.bordure),
            ),
            child: Row(
              children: <Widget>[
                Text(
                  valeur,
                  style: const TextStyle(fontSize: 14, color: AppColors.texte),
                ),
                const Spacer(),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.texteEstompe,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _equipements() {
    const List<String> equipements = _listeEquipements;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: <Widget>[
        for (int i = 0; i < equipements.length; i++)
          GestureDetector(
            onTap: () => setState(() {
              if (!_equipementsChoisis.remove(equipements[i])) {
                _equipementsChoisis.add(equipements[i]);
              }
            }),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: _equipementsChoisis.contains(equipements[i])
                    ? AppColors.sarcelleVoile
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: _equipementsChoisis.contains(equipements[i])
                      ? AppColors.sarcelle
                      : AppColors.bordure,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (_equipementsChoisis.contains(equipements[i])) ...<Widget>[
                    const Icon(
                      Icons.check_rounded,
                      size: 15,
                      color: AppColors.sarcelle,
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    equipements[i],
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _equipementsChoisis.contains(equipements[i])
                          ? AppColors.sarcelle
                          : AppColors.texteDoux,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
