import 'package:material_ui/material_ui.dart';

import '../data/etat_app.dart';
import '../navigation.dart';
import '../theme/app_colors.dart';
import '../widgets/champ_texte.dart';

/// Définition des exigences comportementales attachées à une annonce.
class ReglesDeVieScreen extends StatefulWidget {
  const ReglesDeVieScreen({super.key, this.publication = false});

  /// Vrai quand l'écran est la 2e étape de la publication d'une annonce.
  final bool publication;

  @override
  State<ReglesDeVieScreen> createState() => _ReglesDeVieScreenState();
}

class _ReglesDeVieScreenState extends State<ReglesDeVieScreen> {
  static const List<String> _categories = <String>[
    'Santé',
    'Tranquillité',
    'Propreté',
    'Visites',
    'Finances',
    'Autre',
  ];

  final TextEditingController _intitule = TextEditingController();
  final TextEditingController _precision = TextEditingController();
  bool _obligatoire = true;
  String _categorie = 'Autre';
  String? _erreur;

  /// Règle en cours de modification dans le formulaire du bas.
  RegleDeVie? _enEdition;

  @override
  void dispose() {
    _intitule.dispose();
    _precision.dispose();
    super.dispose();
  }

  void _modifier(RegleDeVie regle) {
    setState(() {
      _enEdition = regle;
      _intitule.text = regle.titre;
      _precision.text = regle.precision ?? '';
      _obligatoire = regle.obligatoire;
      _categorie = _categories.contains(regle.categorie)
          ? regle.categorie
          : 'Autre';
    });
  }

  Future<void> _supprimer(RegleDeVie regle) async {
    final bool ok = await confirmer(
      context,
      titre: 'Supprimer la règle ?',
      message: '« ${regle.titre} » ne sera plus demandée aux candidats.',
      action: 'Supprimer',
      dangereux: true,
    );
    if (!ok) return;
    EtatApp.instance.supprimerRegle(regle);
    if (_enEdition == regle) _vider();
  }

  void _vider() {
    setState(() {
      _enEdition = null;
      _intitule.clear();
      _precision.clear();
      _obligatoire = true;
      _categorie = 'Autre';
      _erreur = null;
    });
  }

  void _enregistrerRegle() {
    final String titre = _intitule.text.trim();
    if (titre.length < 3) {
      setState(() => _erreur = 'Saisissez l’intitulé de la règle.');
      return;
    }
    final RegleDeVie regle = RegleDeVie(
      titre: titre,
      categorie: _categorie,
      obligatoire: _obligatoire,
      precision: _precision.text.trim().isEmpty ? null : _precision.text.trim(),
    );
    final RegleDeVie? ancienne = _enEdition;
    if (ancienne != null) {
      EtatApp.instance.modifierRegle(ancienne, regle);
    } else {
      EtatApp.instance.ajouterRegle(regle);
    }
    _vider();
    FocusScope.of(context).unfocus();
  }

  void _terminer() {
    if (!widget.publication) {
      afficherMessage(context, 'Règles de vie enregistrées');
      Navigator.of(context).maybePop();
      return;
    }
    final bool modification = EtatApp.instance.enEdition != null;
    EtatApp.instance.finaliserPublication();
    afficherMessage(
      context,
      modification ? 'Annonce mise à jour' : 'Votre annonce est en ligne !',
    );
    // Referme les deux étapes : règles de vie, puis formulaire du logement.
    int fermes = 0;
    Navigator.of(context)
        .popUntil((Route<dynamic> r) => fermes++ >= 2 || r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: EtatApp.instance,
      builder: (BuildContext context, _) => _page(context),
    );
  }

  Widget _page(BuildContext context) {
    final List<RegleDeVie> regles = EtatApp.instance.regles;
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: Text(
          widget.publication ? 'Étape 2 · Règles de vie' : 'Règles de vie',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.jauneVoile,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: AppColors.jaune,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Les règles marquées obligatoires doivent être acceptées par '
                    'le candidat avant qu’il puisse envoyer sa candidature.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Règles définies',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          if (regles.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                'Aucune règle pour l’instant.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          for (final RegleDeVie regle in regles) ...<Widget>[
            _CarteRegle(
              titre: regle.titre,
              categorie: regle.categorie,
              obligatoire: regle.obligatoire,
              enEdition: regle == _enEdition,
              onModifier: () => _modifier(regle),
              onSupprimer: () => _supprimer(regle),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  _enEdition == null
                      ? 'Ajouter une règle'
                      : 'Modifier la règle',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (_enEdition != null)
                TextButton(onPressed: _vider, child: const Text('Annuler')),
            ],
          ),
          const SizedBox(height: 14),
          ChampTexte(
            libelle: 'Intitulé',
            placeholder: 'Ex. : pas d’animaux domestiques',
            controleur: _intitule,
            erreur: _erreur,
          ),
          const SizedBox(height: 18),
          ChampTexte(
            libelle: 'Précision (facultatif)',
            placeholder: 'Expliquez la règle en une ou deux phrases',
            lignes: 3,
            controleur: _precision,
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final String c in _categories)
                ChoiceChip(
                  label: Text(c),
                  selected: _categorie == c,
                  onSelected: (_) => setState(() => _categorie = c),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Switch(
                value: _obligatoire,
                onChanged: (bool v) => setState(() => _obligatoire = v),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Règle obligatoire',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: _enregistrerRegle,
            icon: Icon(
              _enEdition == null ? Icons.add_rounded : Icons.check_rounded,
              size: 18,
            ),
            label: Text(
              _enEdition == null ? 'Ajouter la règle' : 'Enregistrer la règle',
            ),
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: _terminer,
            child: Text(
              widget.publication
                  ? (EtatApp.instance.enEdition != null
                        ? 'Enregistrer l’annonce'
                        : 'Publier l’annonce')
                  : 'Enregistrer les règles',
            ),
          ),
        ],
      ),
    );
  }
}

class _CarteRegle extends StatelessWidget {
  const _CarteRegle({
    required this.titre,
    required this.categorie,
    required this.obligatoire,
    required this.onModifier,
    required this.onSupprimer,
    this.enEdition = false,
  });

  final String titre;
  final String categorie;
  final bool obligatoire;
  final bool enEdition;
  final VoidCallback onModifier;
  final VoidCallback onSupprimer;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: enEdition ? AppColors.sarcelle : AppColors.bordure,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  titre,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.texte,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        categorie,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    if (obligatoire) ...<Widget>[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.jauneVoile,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'Obligatoire',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.bleuNuit,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Modifier',
            visualDensity: VisualDensity.compact,
            onPressed: onModifier,
            icon: const Icon(
              Icons.edit_outlined,
              size: 18,
              color: AppColors.texteEstompe,
            ),
          ),
          IconButton(
            tooltip: 'Supprimer',
            visualDensity: VisualDensity.compact,
            onPressed: onSupprimer,
            icon: const Icon(
              Icons.delete_outline_rounded,
              size: 18,
              color: AppColors.texteEstompe,
            ),
          ),
        ],
      ),
    );
  }
}
