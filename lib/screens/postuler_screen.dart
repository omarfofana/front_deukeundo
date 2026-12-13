import 'package:material_ui/material_ui.dart';

import '../data/donnees_demo.dart';
import '../data/etat_app.dart';
import '../navigation.dart';
import '../theme/app_colors.dart';
import '../widgets/champ_texte.dart';
import '../widgets/format.dart';
import '../widgets/photo_placeholder.dart';

/// Envoi d'une candidature : acceptation des règles obligatoires + message.
class PostulerScreen extends StatefulWidget {
  const PostulerScreen({super.key, this.annonce});

  final AnnonceDemo? annonce;

  @override
  State<PostulerScreen> createState() => _PostulerScreenState();
}

class _PostulerScreenState extends State<PostulerScreen> {
  final TextEditingController _message = TextEditingController();
  final TextEditingController _date = TextEditingController();
  final Set<int> _acceptees = <int>{};
  String? _erreurMessage;

  AnnonceDemo get _annonce => widget.annonce ?? DonneesDemo.annonces.first;
  List<RegleDeVie> get _regles => EtatApp.instance.regles;

  bool get _obligatoiresAcceptees {
    for (int i = 0; i < _regles.length; i++) {
      if (_regles[i].obligatoire && !_acceptees.contains(i)) return false;
    }
    return true;
  }

  @override
  void dispose() {
    _message.dispose();
    _date.dispose();
    super.dispose();
  }

  Future<void> _choisirDate() async {
    final DateTime maintenant = DateTime.now();
    final DateTime? d = await showDatePicker(
      context: context,
      initialDate: maintenant,
      firstDate: DateTime(maintenant.year, maintenant.month, maintenant.day),
      lastDate: DateTime(maintenant.year + 2),
      cancelText: 'Annuler',
      confirmText: 'Valider',
    );
    if (d != null) setState(() => _date.text = formatDate(d));
  }

  void _envoyer() {
    if (_message.text.trim().length < 10) {
      setState(
        () => _erreurMessage =
            'Présentez-vous en quelques mots (10 caractères '
            'minimum).',
      );
      return;
    }
    EtatApp.instance.postuler(_annonce);
    afficherMessage(
      context,
      'Candidature envoyée à ${_annonce.auteur}. Vous serez prévenu de sa '
      'réponse.',
    );
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final AnnonceDemo annonce = _annonce;

    return Scaffold(
      appBar: AppBar(title: const Text('Postuler')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.fond,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: 60,
                  height: 60,
                  child: PhotoPlaceholder(
                    hauteur: 60,
                    rayon: 10,
                    teinte: annonce.titre.length,
                    image: annonce.photo(0),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        annonce.titre,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${annonce.quartier} · ${formatFcfa(annonce.coutTotal)} / mois',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          Text(
            'Règles à accepter',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            'Votre candidature ne peut pas être envoyée tant que les règles '
            'obligatoires ne sont pas acceptées.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          for (int i = 0; i < _regles.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: _acceptees.contains(i),
                      onChanged: (bool? v) => setState(() {
                        if (v ?? false) {
                          _acceptees.add(i);
                        } else {
                          _acceptees.remove(i);
                        }
                      }),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2, bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            _regles[i].titre,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.texte,
                            ),
                          ),
                          if (_regles[i].obligatoire)
                            Text(
                              'Obligatoire',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 18),
          ChampTexte(
            libelle: 'Message de présentation',
            placeholder:
                'Présentez-vous en quelques lignes : activité, rythme de vie, '
                'date d’entrée souhaitée…',
            lignes: 6,
            controleur: _message,
            erreur: _erreurMessage,
          ),
          const SizedBox(height: 18),
          ChampTexte(
            libelle: 'Date d’entrée souhaitée',
            placeholder: 'Choisir une date',
            icone: Icons.calendar_today_outlined,
            controleur: _date,
            lectureSeule: true,
            onTap: _choisirDate,
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.fondRetrait,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(
                  Icons.visibility_outlined,
                  size: 18,
                  color: AppColors.bleuNuit,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Votre profil et vos avis seront visibles par l’annonceur. '
                    'Votre téléphone ne sera partagé que si votre candidature est '
                    'retenue.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          if (!_obligatoiresAcceptees)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                'Cochez les règles obligatoires pour envoyer votre candidature.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          FilledButton(
            onPressed: _obligatoiresAcceptees ? _envoyer : null,
            child: const Text('Envoyer ma candidature'),
          ),
        ],
      ),
    );
  }
}
