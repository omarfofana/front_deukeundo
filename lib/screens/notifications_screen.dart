import 'package:material_ui/material_ui.dart';

import '../data/etat_app.dart';
import '../theme/app_colors.dart';
import '../widgets/etat_vide.dart';
import '../widgets/surface_premium.dart';
import 'candidatures_screen.dart';
import 'conversation_screen.dart';

/// Notifications récentes : messages non lus et suivi des candidatures.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ListenableBuilder(
        listenable: EtatApp.instance,
        builder: (BuildContext context, _) {
          final EtatApp etat = EtatApp.instance;
          final List<_Notification> items = <_Notification>[
            for (final c in etat.conversations)
              if (c.nonLus > 0)
                _Notification(
                  icone: Icons.chat_bubble_outline_rounded,
                  couleur: AppColors.sarcelle,
                  titre: 'Nouveau message de ${c.interlocuteur}',
                  texte: c.dernierMessage,
                  quand: c.heure,
                  ouvrir: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ConversationScreen(conversation: c),
                    ),
                  ),
                ),
            for (final c in etat.candidaturesEnvoyees)
              if (c.statut != 'En attente')
                _Notification(
                  icone: c.statut == 'Acceptée'
                      ? Icons.check_circle_outline_rounded
                      : Icons.cancel_outlined,
                  couleur: c.statut == 'Acceptée'
                      ? AppColors.sarcelle
                      : AppColors.danger,
                  titre: 'Candidature ${c.statut.toLowerCase()}',
                  texte: c.annonce,
                  quand: c.date,
                  ouvrir: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          const CandidaturesScreen(ongletInitial: 1),
                    ),
                  ),
                ),
            for (final c in etat.candidaturesRecues)
              if (c.statut == 'En attente')
                _Notification(
                  icone: Icons.assignment_outlined,
                  couleur: AppColors.or,
                  titre: 'Nouvelle candidature de ${c.candidat}',
                  texte: c.annonce,
                  quand: c.date,
                  ouvrir: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const CandidaturesScreen(),
                    ),
                  ),
                ),
          ];
          if (items.isEmpty) {
            return const EtatVide(
              icone: Icons.notifications_none_rounded,
              titre: 'Tout est à jour',
              message: 'Vous n’avez aucune nouvelle notification.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (BuildContext context, int i) {
              final _Notification n = items[i];
              return GestureDetector(
                onTap: n.ouvrir,
                child: SurfacePremium(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: <Widget>[
                      PastilleIcone(
                        icone: n.icone,
                        couleur: n.couleur,
                        fond: n.couleur.withValues(alpha: 0.12),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              n.titre,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              n.texte,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        n.quand,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _Notification {
  const _Notification({
    required this.icone,
    required this.couleur,
    required this.titre,
    required this.texte,
    required this.quand,
    required this.ouvrir,
  });

  final IconData icone;
  final Color couleur;
  final String titre;
  final String texte;
  final String quand;
  final VoidCallback ouvrir;
}
