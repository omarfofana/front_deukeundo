import 'package:material_ui/material_ui.dart';

import '../data/etat_app.dart';
import '../navigation.dart';
import '../theme/app_colors.dart';
import '../widgets/champ_texte.dart';

/// Signalement d'une annonce, d'un avis ou d'un utilisateur.
class SignalementScreen extends StatefulWidget {
  const SignalementScreen({
    super.key,
    this.type = 'Annonce',
    this.cible = 'Chambre meublée · Sacré-Cœur 3',
  });

  /// Nature de l'élément signalé : Annonce, Avis, Utilisateur…
  final String type;

  /// Libellé de l'élément signalé.
  final String cible;

  @override
  State<SignalementScreen> createState() => _SignalementScreenState();
}

class _SignalementScreenState extends State<SignalementScreen> {
  static const List<String> motifs = <String>[
    'Annonce frauduleuse ou fausse',
    'Logement déjà occupé',
    'Demande d’argent avant visite',
    'Propos déplacés ou harcèlement',
    'Discrimination',
    'Autre',
  ];

  final TextEditingController _precisions = TextEditingController();
  int _motif = 0;
  bool _capture = false;
  String? _erreur;

  @override
  void dispose() {
    _precisions.dispose();
    super.dispose();
  }

  void _envoyer() {
    if (motifs[_motif] == 'Autre' && _precisions.text.trim().isEmpty) {
      setState(() => _erreur = 'Précisez le motif du signalement.');
      return;
    }
    EtatApp.instance.signaler(
      SignalementEnAttente(
        type: widget.type,
        cible: widget.cible,
        motif: motifs[_motif],
        quand: 'À l’instant',
      ),
    );
    afficherMessage(
      context,
      'Merci. Votre signalement sera examiné sous 24 h.',
    );
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        leading: const CloseButton(),
        title: const Text('Signaler'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: <Widget>[
          Text(
            'Que souhaitez-vous signaler ?',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            'Votre signalement est confidentiel. Il sera examiné par l’équipe '
            'de modération.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.fond,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${widget.type} · ${widget.cible}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 18),
          RadioGroup<int>(
            groupValue: _motif,
            onChanged: (int? v) => setState(() => _motif = v ?? 0),
            child: Column(
              children: <Widget>[
                for (int i = 0; i < motifs.length; i++)
                  GestureDetector(
                    onTap: () => setState(() => _motif = i),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: i == _motif
                            ? AppColors.sarcelleVoile
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: i == _motif
                              ? AppColors.sarcelle
                              : AppColors.bordure,
                        ),
                      ),
                      child: Row(
                        children: <Widget>[
                          Radio<int>(value: i),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              motifs[i],
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: i == 0
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: AppColors.texte,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ChampTexte(
            libelle: 'Précisions',
            placeholder: 'Décrivez ce qui s’est passé…',
            lignes: 5,
            controleur: _precisions,
            erreur: _erreur,
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () => setState(() => _capture = !_capture),
            icon: Icon(
              _capture ? Icons.check_circle_rounded : Icons.attach_file_rounded,
              size: 18,
            ),
            label: Text(
              _capture
                  ? 'Capture d’écran jointe (retirer)'
                  : 'Joindre une capture d’écran',
            ),
          ),
          const SizedBox(height: 26),
          FilledButton(
            onPressed: _envoyer,
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Envoyer le signalement'),
          ),
        ],
      ),
    );
  }
}
