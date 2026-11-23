import 'package:material_ui/material_ui.dart';

import '../data/donnees_demo.dart';
import '../data/etat_app.dart';
import '../navigation.dart';
import '../theme/app_colors.dart';
import '../widgets/avatar_utilisateur.dart';
import '../widgets/badge_statut.dart';
import '../widgets/etat_vide.dart';
import 'conversation_screen.dart';

/// Candidatures : celles reçues (propriétaire) et celles envoyées (colocataire).
class CandidaturesScreen extends StatelessWidget {
  const CandidaturesScreen({super.key, this.ongletInitial = 0});

  /// 0 : reçues, 1 : envoyées.
  final int ongletInitial;

  Future<void> _decider(
    BuildContext context,
    CandidatureDemo c, {
    required bool accepter,
  }) async {
    if (!accepter) {
      final bool ok = await confirmer(
        context,
        titre: 'Refuser la candidature ?',
        message:
            '${c.candidat} sera prévenu(e) que sa candidature n’a pas '
            'été retenue.',
        action: 'Refuser',
        dangereux: true,
      );
      if (!ok || !context.mounted) return;
    }
    EtatApp.instance.deciderCandidature(c, accepter: accepter);
    afficherMessage(
      context,
      accepter
          ? 'Candidature de ${c.candidat} acceptée. Son numéro est désormais '
                'visible.'
          : 'Candidature refusée',
    );
  }

  void _ecrire(BuildContext context, String nom, String sujet) {
    final ConversationDemo conv = EtatApp.instance.conversationAvecPersonne(
      nom,
      sujet: sujet,
    );
    ouvrir<void>(context, ConversationScreen(conversation: conv));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: EtatApp.instance,
      builder: (BuildContext context, _) => _page(context),
    );
  }

  Widget _page(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: ongletInitial,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Candidatures'),
          bottom: const TabBar(
            labelColor: AppColors.bleuNuit,
            unselectedLabelColor: AppColors.texteEstompe,
            indicatorColor: AppColors.sarcelle,
            indicatorSize: TabBarIndicatorSize.tab,
            labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            tabs: <Widget>[
              Tab(text: 'Reçues'),
              Tab(text: 'Envoyées'),
            ],
          ),
        ),
        body: TabBarView(
          children: <Widget>[_recues(context), _envoyees(context)],
        ),
      ),
    );
  }

  Widget _recues(BuildContext context) {
    final List<CandidatureDemo> recues = EtatApp.instance.candidaturesRecues;
    if (recues.isEmpty) {
      return const EtatVide(
        icone: Icons.inbox_outlined,
        titre: 'Aucune candidature reçue',
        message: 'Les candidatures à vos annonces apparaîtront ici.',
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
      children: <Widget>[
        for (final CandidatureDemo c in recues) ...<Widget>[
          _carteRecue(context, c),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _carteRecue(BuildContext context, CandidatureDemo c) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.bordure),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              AvatarUtilisateur(nom: c.candidat, taille: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      c.candidat,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      c.annonce,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              BadgeStatut.depuisStatut(c.statut),
              IconButton(
                tooltip: 'Écrire à ${c.candidat}',
                visualDensity: VisualDensity.compact,
                onPressed: () => _ecrire(context, c.candidat, c.annonce),
                icon: const Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: 18,
                  color: AppColors.texteEstompe,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Icon(
                c.exigencesAcceptees
                    ? Icons.verified_outlined
                    : Icons.error_outline_rounded,
                size: 15,
                color: c.exigencesAcceptees
                    ? AppColors.succes
                    : AppColors.danger,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  c.exigencesAcceptees
                      ? 'Règles de vie acceptées'
                      : 'Règles obligatoires non acceptées',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              Text(c.date, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
          if (c.statut == 'En attente') ...<Widget>[
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _decider(context, c, accepter: false),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(42),
                      foregroundColor: AppColors.danger,
                    ),
                    child: const Text('Refuser'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: c.exigencesAcceptees
                        ? () => _decider(context, c, accepter: true)
                        : null,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(42),
                    ),
                    child: const Text('Accepter'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _envoyees(BuildContext context) {
    final List<CandidatureEnvoyee> envoyees =
        EtatApp.instance.candidaturesEnvoyees;
    if (envoyees.isEmpty) {
      return EtatVide(
        icone: Icons.send_outlined,
        titre: 'Aucune candidature envoyée',
        message: 'Postulez depuis une annonce qui vous plaît.',
        actionLibelle: 'Voir les annonces',
        onAction: () {
          EtatApp.instance.ouvrirRecherche();
          Navigator.of(context).popUntil((Route<dynamic> r) => r.isFirst);
        },
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
      children: <Widget>[
        for (final CandidatureEnvoyee(
              annonce: String titre,
              date: String date,
              statut: String statut,
            )
            in envoyees)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.bordure),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        titre,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        date == 'Aujourd’hui'
                            ? 'Envoyée aujourd’hui'
                            : 'Envoyée le $date',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                BadgeStatut.depuisStatut(statut),
              ],
            ),
          ),
      ],
    );
  }
}
