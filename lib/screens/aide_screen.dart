import 'package:material_ui/material_ui.dart';

import '../navigation.dart';
import '../theme/app_colors.dart';
import '../widgets/surface_premium.dart';
import '../widgets/titre_section.dart';
import 'signalement_screen.dart';

/// Conseils de sécurité et questions fréquentes.
class AideScreen extends StatelessWidget {
  const AideScreen({super.key});

  static const List<(String, String)> _questions = <(String, String)>[
    (
      'Comment postuler à une annonce ?',
      'Ouvrez l’annonce, lisez les règles de vie puis touchez « Postuler ». '
          'Les règles obligatoires doivent être acceptées avant l’envoi.',
    ),
    (
      'Quand mon numéro est-il partagé ?',
      'Uniquement lorsque l’annonceur accepte votre candidature.',
    ),
    (
      'Comment laisser un avis ?',
      'Depuis « Ma cohabitation », une fois la colocation commencée. Un seul '
          'avis est possible par cohabitation.',
    ),
    (
      'Comment publier une annonce ?',
      'Depuis « Mes annonces », touchez « + », décrivez le logement puis '
          'définissez les règles de vie.',
    ),
  ];

  static const List<String> _conseils = <String>[
    'Ne versez jamais d’argent avant d’avoir visité le logement.',
    'Restez dans la messagerie Deukendo tant que la candidature n’est pas '
        'acceptée.',
    'Faites la visite en journée, si possible accompagné.',
    'Signalez toute demande suspecte : l’équipe de modération intervient '
        'sous 24 h.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Aide et sécurité')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.jauneVoile,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: AppColors.jaune.withValues(alpha: 0.35),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Icon(
                      Icons.shield_outlined,
                      color: AppColors.or,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Louez en confiance',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                for (final String conseil in _conseils)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: AppColors.or,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            conseil,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const TitreSection(titre: 'Questions fréquentes'),
          const SizedBox(height: 12),
          SurfacePremium(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                children: <Widget>[
                  for (final (String q, String r) in _questions)
                    Theme(
                      data: Theme.of(context)
                          .copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        title: Text(
                          q,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        childrenPadding: const EdgeInsets.fromLTRB(
                          18,
                          0,
                          18,
                          14,
                        ),
                        children: <Widget>[
                          Text(
                            r,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => ouvrir<void>(
              context,
              const SignalementScreen(cible: 'Problème général'),
              plein: true,
            ),
            icon: const Icon(Icons.outlined_flag_rounded, size: 18),
            label: const Text('Signaler un problème'),
          ),
        ],
      ),
    );
  }
}
