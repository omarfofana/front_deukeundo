import 'package:material_ui/material_ui.dart';

import '../data/donnees_demo.dart';
import '../data/etat_app.dart';
import '../navigation.dart';
import '../theme/app_colors.dart';
import '../widgets/avatar_utilisateur.dart';
import '../widgets/champ_texte.dart';

/// Laisser un avis sur un colocataire ou un propriétaire après cohabitation.
class EvaluationScreen extends StatefulWidget {
  const EvaluationScreen({super.key, this.nom = 'Moussa Faye'});

  /// Personne évaluée.
  final String nom;

  @override
  State<EvaluationScreen> createState() => _EvaluationScreenState();
}

class _EvaluationScreenState extends State<EvaluationScreen> {
  static const List<String> _libellesNote = <String>[
    'Touchez les étoiles',
    'Très décevant',
    'Décevant',
    'Correct',
    'Très bien',
    'Excellent',
  ];

  final TextEditingController _commentaire = TextEditingController();
  int _note = 0;
  final Map<String, int> _criteres = <String, int>{};
  String? _erreur;

  @override
  void dispose() {
    _commentaire.dispose();
    super.dispose();
  }

  void _publier() {
    if (_note == 0) {
      afficherMessage(context, 'Choisissez une note globale.');
      return;
    }
    if (_commentaire.text.trim().length < 10) {
      setState(() => _erreur = 'Décrivez votre expérience en quelques mots.');
      return;
    }
    EtatApp.instance.publierEvaluation(widget.nom);
    afficherMessage(
      context,
      'Merci ! Votre avis sur ${widget.nom} est publié.',
    );
    Navigator.of(context).maybePop();
  }

  Widget _etoiles({
    required int valeur,
    required double taille,
    required ValueChanged<int> onChanged,
    double espace = 4,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 1; i <= 5; i++)
          Semantics(
            button: true,
            label: '$i étoile${i > 1 ? 's' : ''}',
            child: GestureDetector(
              onTap: () => onChanged(i),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: espace),
                child: Icon(
                  i <= valeur ? Icons.star_rounded : Icons.star_outline_rounded,
                  size: taille,
                  color: AppColors.jaune,
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        leading: const CloseButton(),
        title: const Text('Laisser un avis'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: <Widget>[
          Center(
            child: Column(
              children: <Widget>[
                AvatarUtilisateur(nom: widget.nom, taille: 68),
                const SizedBox(height: 12),
                Text(
                  widget.nom,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Colocation à Sacré-Cœur 3 · mars → octobre 2026',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          Center(
            child: Column(
              children: <Widget>[
                Text(
                  'Note globale',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                _etoiles(
                  valeur: _note,
                  taille: 38,
                  onChanged: (int v) => setState(() => _note = v),
                ),
                const SizedBox(height: 6),
                Text(
                  _note == 0
                      ? _libellesNote[0]
                      : '$_note sur 5 · ${_libellesNote[_note]}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Text(
            'Détail par critère',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 14),
          for (final String critere in DonneesDemo.criteresEvaluation)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      critere,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.texte,
                      ),
                    ),
                  ),
                  _etoiles(
                    valeur: _criteres[critere] ?? _note,
                    taille: 20,
                    espace: 1.5,
                    onChanged: (int v) =>
                        setState(() => _criteres[critere] = v),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 10),
          ChampTexte(
            controleur: _commentaire,
            erreur: _erreur,
            libelle: 'Commentaire',
            placeholder:
                'Décrivez votre expérience : respect des règles, communication, '
                'propreté…',
            lignes: 6,
            aide: 'Votre avis sera visible publiquement sur le profil.',
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.fond,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: AppColors.texteEstompe,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Un seul avis est possible par cohabitation. Il ne pourra '
                    'plus être modifié une fois publié.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          FilledButton(
            onPressed: _publier,
            child: const Text('Publier mon avis'),
          ),
        ],
      ),
    );
  }
}
