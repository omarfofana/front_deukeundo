import 'package:material_ui/material_ui.dart';

import '../data/donnees_demo.dart';
import '../data/etat_app.dart';
import '../navigation.dart';
import '../theme/app_colors.dart';
import '../widgets/carte_annonce.dart';
import '../widgets/en_tete.dart';
import '../widgets/verre.dart';
import '../widgets/etat_vide.dart';
import '../widgets/format.dart';
import 'detail_annonce_screen.dart';
import '../widgets/animations.dart';

/// Page de recherche avec filtres (ville, budget, type, date).
class RechercheScreen extends StatefulWidget {
  const RechercheScreen({super.key});

  @override
  State<RechercheScreen> createState() => _RechercheScreenState();
}

class _RechercheScreenState extends State<RechercheScreen> {
  static const RangeValues _budgetDefaut = RangeValues(0, 300000);

  static const List<String> _filtresRapides = <String>[
    'Meublé',
    'Étudiants',
    'Immédiat',
    'Bien noté',
  ];

  static const List<(IconData, String)> _types = <(IconData, String)>[
    (Icons.bed_outlined, 'Chambre'),
    (Icons.apartment_rounded, 'Appartement'),
    (Icons.home_outlined, 'Villa'),
    (Icons.meeting_room_outlined, 'Studio'),
  ];

  final TextEditingController _requete = TextEditingController();
  final EtatApp _etat = EtatApp.instance;

  RangeValues _budget = _budgetDefaut;
  final Set<String> _rapides = <String>{};
  String? _type;
  DateTime? _date;
  bool _prixCroissant = true;
  bool _filtresOuverts = false;

  /// Nombre de filtres avancés actifs (budget, type, date).
  int get _nbAvances =>
      (_budget != _budgetDefaut ? 1 : 0) +
      (_type != null ? 1 : 0) +
      (_date != null ? 1 : 0);

  bool get _filtreActif =>
      _nbAvances > 0 || _rapides.isNotEmpty || _requete.text.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _requete.text = _etat.requeteRecherche.value;
    _type = _etat.typeRecherche.value;
    _etat.requeteRecherche.addListener(_appliquerDemande);
    _etat.typeRecherche.addListener(_appliquerDemande);
  }

  @override
  void dispose() {
    _etat.requeteRecherche.removeListener(_appliquerDemande);
    _etat.typeRecherche.removeListener(_appliquerDemande);
    _requete.dispose();
    super.dispose();
  }

  /// Reprend la requête envoyée par l'accueil (quartier touché, etc.).
  void _appliquerDemande() {
    setState(() {
      _requete.text = _etat.requeteRecherche.value;
      _type = _etat.typeRecherche.value ?? _type;
    });
  }

  void _reinitialiser() {
    setState(() {
      _requete.clear();
      _budget = _budgetDefaut;
      _rapides.clear();
      _type = null;
      _date = null;
      _prixCroissant = true;
    });
  }

  bool _correspond(AnnonceDemo a) {
    final String q = _requete.text.trim().toLowerCase();
    final String titre = a.titre.toLowerCase();
    if (q.isNotEmpty &&
        !'${a.titre} ${a.quartier} ${a.ville} ${a.type}'.toLowerCase().contains(
          q,
        )) {
      return false;
    }
    if (a.coutTotal < _budget.start || a.coutTotal > _budget.end) return false;
    if (_type != null) {
      final bool ok = _type == 'Chambre'
          ? titre.contains('chambre')
          : a.type == _type;
      if (!ok) return false;
    }
    if (_rapides.contains('Meublé') && !titre.contains('meublé')) return false;
    if (_rapides.contains('Étudiants') &&
        !(titre.contains('étudiant') || titre.contains('université'))) {
      return false;
    }
    if (_rapides.contains('Immédiat') && a.disponibleLe != 'Immédiatement') {
      return false;
    }
    if (_rapides.contains('Bien noté') && a.note < 4.5) return false;
    return true;
  }

  Future<void> _choisirDate() async {
    final DateTime maintenant = DateTime.now();
    final DateTime? choisie = await showDatePicker(
      context: context,
      initialDate: _date ?? maintenant,
      firstDate: DateTime(maintenant.year, maintenant.month, maintenant.day),
      lastDate: DateTime(maintenant.year + 2),
      helpText: 'Date d’entrée souhaitée',
      cancelText: 'Annuler',
      confirmText: 'Valider',
    );
    if (choisie != null) setState(() => _date = choisie);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _etat,
      builder: (BuildContext context, _) {
        final List<AnnonceDemo> resultats =
            _etat.annonces.where(_correspond).toList()..sort(
              (AnnonceDemo a, AnnonceDemo b) => _prixCroissant
                  ? a.coutTotal.compareTo(b.coutTotal)
                  : b.coutTotal.compareTo(a.coutTotal),
            );
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: EnTete(
            titre: 'Rechercher',
            retour: Navigator.of(context).canPop(),
            actions: <Widget>[
              if (_filtreActif)
                TextButton(
                  onPressed: _reinitialiser,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.texteDoux,
                  ),
                  child: const Text('Réinitialiser'),
                ),
            ],
          ),
          body: ListeVerre(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: <Widget>[
              TextField(
                controller: _requete,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Quartier, ville ou type…',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: _requete.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Effacer',
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () => setState(_requete.clear),
                        ),
                ),
              ),
              const SizedBox(height: 14),
              _filtresRapidesBarre(),
              const SizedBox(height: 6),
              _filtresAvances(context),
              const SizedBox(height: 18),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      '${resultats.length} résultat'
                      '${resultats.length > 1 ? 's' : ''}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  GestureDetector(
                    onTap: () =>
                        setState(() => _prixCroissant = !_prixCroissant),
                    child: Row(
                      children: <Widget>[
                        const Icon(
                          Icons.swap_vert_rounded,
                          size: 18,
                          color: AppColors.texteDoux,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _prixCroissant
                              ? 'Prix croissant'
                              : 'Prix décroissant',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.texteDoux,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (resultats.isEmpty)
                EtatVide(
                  icone: Icons.search_off_rounded,
                  titre: 'Aucun résultat',
                  message: 'Élargissez votre budget ou retirez un filtre.',
                  actionLibelle: 'Réinitialiser',
                  onAction: _reinitialiser,
                ),
              for (final (int i, AnnonceDemo annonce)
                  in resultats.indexed) ...<Widget>[
                Apparition(
                  index: i,
                  child: CarteAnnonce(
                    annonce: annonce,
                    compacte: true,
                    onTap: () => ouvrir<void>(
                      context,
                      DetailAnnonceScreen(annonce: annonce),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _filtresRapidesBarre() {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _filtresRapides.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int index) {
          final String filtre = _filtresRapides[index];
          final bool actif = _rapides.contains(filtre);
          return GestureDetector(
            onTap: () => setState(() {
              if (!_rapides.remove(filtre)) _rapides.add(filtre);
            }),
            child: _puce(filtre, actif),
          );
        },
      ),
    );
  }

  /// Puce de filtre : grise au repos, marine quand elle est active.
  Widget _puce(String libelle, bool actif) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: actif ? AppColors.bleuNuit : AppColors.fondRetrait,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        libelle,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: actif ? Colors.white : AppColors.texte,
        ),
      ),
    );
  }

  /// Budget, type et date, repliés par défaut pour garder l'écran léger.
  Widget _filtresAvances(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        GestureDetector(
          onTap: () => setState(() => _filtresOuverts = !_filtresOuverts),
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: <Widget>[
                const Icon(
                  Icons.tune_rounded,
                  size: 18,
                  color: AppColors.texte,
                ),
                const SizedBox(width: 8),
                Text(
                  _nbAvances == 0
                      ? 'Plus de filtres'
                      : 'Plus de filtres ($_nbAvances)',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.texte,
                  ),
                ),
                const Spacer(),
                AnimatedRotation(
                  turns: _filtresOuverts ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppColors.texteDoux,
                  ),
                ),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: !_filtresOuverts
              ? const SizedBox(width: double.infinity)
              : Container(
                  margin: const EdgeInsets.only(top: 6),
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                  decoration: Carte.fond(rayon: 20),
                  foregroundDecoration: Carte.bord(rayon: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _budgetBloc(context),
                      const SizedBox(height: 14),
                      _typeLogement(context),
                      const SizedBox(height: 20),
                      _dateEntree(context),
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  Widget _budgetBloc(BuildContext context) {
    String court(double v) => formatFcfa(v.round()).replaceAll(' FCFA', '');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                'Budget mensuel',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Text(
              '${court(_budget.start)} – ${court(_budget.end)} FCFA',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.texteDoux,
              ),
            ),
          ],
        ),
        RangeSlider(
          values: _budget,
          min: 0,
          max: 300000,
          divisions: 30,
          onChanged: (RangeValues v) => setState(() => _budget = v),
        ),
      ],
    );
  }

  Widget _typeLogement(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Type de logement',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final (IconData _, String libelle) in _types)
              GestureDetector(
                onTap: () =>
                    setState(() => _type = _type == libelle ? null : libelle),
                child: _puce(libelle, _type == libelle),
              ),
          ],
        ),
      ],
    );
  }

  Widget _dateEntree(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Date d’entrée souhaitée',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: _choisirDate,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.fondRetrait,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: <Widget>[
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 18,
                  color: AppColors.texteEstompe,
                ),
                const SizedBox(width: 10),
                Text(
                  _date == null ? 'Peu importe' : formatDate(_date!),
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
}
