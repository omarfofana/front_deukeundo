import 'package:material_ui/material_ui.dart';

import '../data/donnees_demo.dart';
import '../data/etat_app.dart';
import '../navigation.dart';
import '../theme/app_colors.dart';
import '../widgets/avatar_utilisateur.dart';
import '../widgets/badge_statut.dart';
import '../widgets/titre_section.dart';
import 'conversation_screen.dart';
import 'evaluation_screen.dart';
import '../widgets/verre.dart';

/// Cohabitation en cours : colocataires, règles et clôture.
class CohabitationScreen extends StatelessWidget {
  const CohabitationScreen({super.key});

  static const List<(String, String)> _autres = <(String, String)>[
    ('Aïssatou Diop', 'Propriétaire'),
    ('Moussa Faye', 'Colocataire'),
  ];

  Future<void> _evaluer(BuildContext context) async {
    final String? nom = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                'Qui souhaitez-vous évaluer ?',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            for (final (String nom, String role) in _autres)
              ListTile(
                leading: AvatarUtilisateur(nom: nom, taille: 38),
                title: Text(nom),
                subtitle: Text(
                  EtatApp.instance.aEvalue(nom) ? 'Avis déjà publié' : role,
                ),
                enabled: !EtatApp.instance.aEvalue(nom),
                onTap: () => Navigator.of(context).pop(nom),
              ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
    if (nom == null || !context.mounted) return;
    await ouvrir<void>(context, EvaluationScreen(nom: nom), plein: true);
  }

  Future<void> _terminer(BuildContext context) async {
    final bool ok = await confirmer(
      context,
      titre: 'Terminer la cohabitation ?',
      message:
          'La date de fin sera fixée à aujourd’hui. Vous pourrez ensuite '
          'laisser un avis à vos colocataires.',
      action: 'Terminer',
      dangereux: true,
    );
    if (!ok || !context.mounted) return;
    EtatApp.instance.terminerCohabitation();
    afficherMessage(
      context,
      'Cohabitation terminée. Pensez à laisser un avis.',
    );
  }

  void _ecrire(BuildContext context, String nom) {
    final ConversationDemo c = EtatApp.instance.conversationAvecPersonne(
      nom,
      sujet: 'Chambre meublée · Sacré-Cœur 3',
    );
    ouvrir<void>(context, ConversationScreen(conversation: c));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: EtatApp.instance,
      builder: (BuildContext context, _) => _page(context),
    );
  }

  Widget _page(BuildContext context) {
    final bool enCours = EtatApp.instance.cohabitationEnCours;
    return Scaffold(
      appBar: AppBar(title: const Text('Ma cohabitation')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(18),
            decoration: Carte.fond(rayon: 20),
            foregroundDecoration: Carte.bord(rayon: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Expanded(
                      child: Text(
                        'Chambre meublée · Sacré-Cœur 3',
                        style: TextStyle(
                          fontFamily: 'Lexend',
                          color: AppColors.texte,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    BadgeStatut(
                      texte: enCours ? 'En cours' : 'Terminée',
                      ton: enCours ? TonBadge.attente : TonBadge.neutre,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    _info('Début', '1er mars 2026'),
                    const SizedBox(width: 24),
                    _info(
                      enCours ? 'Fin prévue' : 'Fin',
                      enCours ? 'Non définie' : 'Aujourd’hui',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const TitreSection(titre: 'Colocataires'),
          const SizedBox(height: 12),
          for (final (String nom, String role) in _autres)
            _colocataire(context, nom, role),
          _colocataire(context, EtatApp.instance.nomAffiche, 'Vous'),
          const SizedBox(height: 24),
          const TitreSection(titre: 'Règles acceptées'),
          const SizedBox(height: 12),
          for (final String regle in const <String>[
            'Non-fumeur à l’intérieur du logement',
            'Pas de fête après 22h en semaine',
            'Ménage des parties communes à tour de rôle',
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: <Widget>[
                  const Icon(
                    Icons.check_rounded,
                    size: 17,
                    color: AppColors.bleuNuit,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      regle,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () => _evaluer(context),
            icon: const Icon(Icons.star_outline_rounded, size: 18),
            label: const Text('Évaluer mes colocataires'),
          ),
          if (enCours) ...<Widget>[
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => _terminer(context),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.lien,
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('Terminer la cohabitation'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _info(String libelle, String valeur) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          libelle,
          style: const TextStyle(color: AppColors.texteEstompe, fontSize: 12),
        ),
        const SizedBox(height: 2),
        Text(
          valeur,
          style: const TextStyle(
            fontFamily: 'Lexend',
            color: AppColors.texte,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _colocataire(BuildContext context, String nom, String role) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.bordure)),
      ),
      child: Row(
        children: <Widget>[
          AvatarUtilisateur(nom: nom, taille: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(nom, style: Theme.of(context).textTheme.titleMedium),
                Text(role, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          if (role != 'Vous')
            IconButton(
              tooltip: 'Écrire à $nom',
              onPressed: () => _ecrire(context, nom),
              icon: const Icon(
                Icons.chat_bubble_outline_rounded,
                size: 18,
                color: AppColors.texteEstompe,
              ),
            ),
        ],
      ),
    );
  }
}
