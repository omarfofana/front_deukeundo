import 'package:material_ui/material_ui.dart';

import '../data/donnees_demo.dart';
import '../data/etat_app.dart';
import '../navigation.dart';
import '../theme/app_colors.dart';
import '../widgets/badge_statut.dart';
import '../widgets/etat_vide.dart';
import '../widgets/format.dart';
import '../widgets/photo_placeholder.dart';
import 'candidatures_screen.dart';
import 'detail_annonce_screen.dart';
import 'publier_annonce_screen.dart';
import '../widgets/verre.dart';

/// Annonces publiées par le propriétaire connecté.
class MesAnnoncesScreen extends StatelessWidget {
  const MesAnnoncesScreen({super.key});

  void _nouvelle(BuildContext context) {
    ouvrir<void>(context, const PublierAnnonceScreen(), plein: true);
  }

  Future<void> _supprimer(BuildContext context, MonAnnonce mienne) async {
    final bool ok = await confirmer(
      context,
      titre: 'Supprimer l’annonce ?',
      message:
          '« ${mienne.annonce.titre} » sera retirée définitivement, avec ses '
          'candidatures.',
      action: 'Supprimer',
      dangereux: true,
    );
    if (!ok || !context.mounted) return;
    EtatApp.instance.supprimerAnnonce(mienne);
    afficherMessage(context, 'Annonce supprimée');
  }

  void _basculer(BuildContext context, MonAnnonce mienne) {
    EtatApp.instance.basculerDisponibilite(mienne);
    afficherMessage(
      context,
      mienne.statut == 'Publiée'
          ? 'Annonce marquée indisponible'
          : 'Annonce publiée',
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: EtatApp.instance,
      builder: (BuildContext context, _) => _page(context),
    );
  }

  Widget _page(BuildContext context) {
    final List<MonAnnonce> mesAnnonces = EtatApp.instance.mesAnnonces;
    final int candidatures = mesAnnonces.fold<int>(
      0,
      (int t, MonAnnonce m) => t + m.candidatures,
    );
    final int vues = mesAnnonces.fold<int>(
      0,
      (int t, MonAnnonce m) => t + m.vues,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes annonces'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Nouvelle annonce',
            onPressed: () => _nouvelle(context),
            icon: const Icon(Icons.add_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: mesAnnonces.isEmpty
          ? EtatVide(
              icone: Icons.description_outlined,
              titre: 'Aucune annonce',
              message: 'Publiez votre première annonce en quelques minutes.',
              actionLibelle: 'Publier une annonce',
              onAction: () => _nouvelle(context),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: <Widget>[
                Text(
                  '${mesAnnonces.length} annonces · $candidatures candidatures '
                  '· $vues vues',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                for (final MonAnnonce mienne in mesAnnonces) ...<Widget>[
                  _carte(context, mienne),
                  const SizedBox(height: 12),
                ],
              ],
            ),
    );
  }

  Widget _carte(BuildContext context, MonAnnonce mienne) {
    final AnnonceDemo annonce = mienne.annonce;
    final String statut = mienne.statut;
    return GestureDetector(
      onTap: () => ouvrir<void>(context, DetailAnnonceScreen(annonce: annonce)),
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 10, 4, 10),
        decoration: Carte.fond(rayon: 20),
        foregroundDecoration: Carte.bord(rayon: 20),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 76,
              height: 76,
              child: PhotoPlaceholder(
                hauteur: 76,
                rayon: 14,
                teinte: annonce.titre.length,
                image: annonce.photo(0),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    annonce.titre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${annonce.quartier} · ${formatFcfa(annonce.coutTotal)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      GestureDetector(
                        onTap: () => _basculer(context, mienne),
                        child: Tooltip(
                          message: statut == 'Publiée'
                              ? 'Marquer indisponible'
                              : 'Publier',
                          child: BadgeStatut.depuisStatut(statut),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          '${mienne.vues} vues',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Actions',
              icon: const Icon(
                Icons.more_vert_rounded,
                color: AppColors.texteDoux,
              ),
              onSelected: (String choix) {
                switch (choix) {
                  case 'modifier':
                    ouvrir<void>(
                      context,
                      PublierAnnonceScreen(existante: mienne),
                      plein: true,
                    );
                  case 'candidatures':
                    ouvrir<void>(context, const CandidaturesScreen());
                  case 'supprimer':
                    _supprimer(context, mienne);
                }
              },
              itemBuilder: (BuildContext context) =>
                  const <PopupMenuEntry<String>>[
                    PopupMenuItem<String>(
                      value: 'modifier',
                      child: Text('Modifier'),
                    ),
                    PopupMenuItem<String>(
                      value: 'candidatures',
                      child: Text('Voir les candidatures'),
                    ),
                    PopupMenuItem<String>(
                      value: 'supprimer',
                      child: Text('Supprimer'),
                    ),
                  ],
            ),
          ],
        ),
      ),
    );
  }
}
