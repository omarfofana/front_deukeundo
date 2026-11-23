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
                Row(
                  children: <Widget>[
                    _statistique(context, '${mesAnnonces.length}', 'annonces'),
                    const SizedBox(width: 10),
                    _statistique(context, '$candidatures', 'candidatures'),
                    const SizedBox(width: 10),
                    _statistique(context, '$vues', 'vues'),
                  ],
                ),
                const SizedBox(height: 22),
                for (final MonAnnonce mienne in mesAnnonces) ...<Widget>[
                  _carte(context, mienne),
                  const SizedBox(height: 12),
                ],
              ],
            ),
    );
  }

  Widget _statistique(BuildContext context, String valeur, String libelle) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.bordure),
        ),
        child: Column(
          children: <Widget>[
            Text(
              valeur,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.bleuNuit,
              ),
            ),
            Text(libelle, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  Widget _carte(BuildContext context, MonAnnonce mienne) {
    final AnnonceDemo annonce = mienne.annonce;
    final String statut = mienne.statut;
    return GestureDetector(
      onTap: () => ouvrir<void>(context, DetailAnnonceScreen(annonce: annonce)),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.bordure),
        ),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                SizedBox(
                  width: 72,
                  height: 72,
                  child: PhotoPlaceholder(
                    hauteur: 72,
                    rayon: 12,
                    teinte: annonce.titre.length,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              annonce.titre,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => _basculer(context, mienne),
                            child: Tooltip(
                              message: statut == 'Publiée'
                                  ? 'Marquer indisponible'
                                  : 'Publier',
                              child: BadgeStatut.depuisStatut(statut),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${annonce.quartier} · ${formatFcfa(annonce.coutTotal)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: <Widget>[
                          const Icon(
                            Icons.visibility_outlined,
                            size: 14,
                            color: AppColors.texteEstompe,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${mienne.vues} vues',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(width: 12),
                          const Icon(
                            Icons.description_outlined,
                            size: 14,
                            color: AppColors.texteEstompe,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              '${mienne.candidatures} candidature'
                              '${mienne.candidatures > 1 ? 's' : ''}',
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
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(),
            ),
            Row(
              children: <Widget>[
                _action(
                  Icons.edit_outlined,
                  'Modifier',
                  () => ouvrir<void>(
                    context,
                    PublierAnnonceScreen(existante: mienne),
                    plein: true,
                  ),
                ),
                _action(
                  Icons.people_outline_rounded,
                  'Candidatures',
                  () => ouvrir<void>(context, const CandidaturesScreen()),
                ),
                _action(
                  Icons.delete_outline_rounded,
                  'Supprimer',
                  () => _supprimer(context, mienne),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _action(IconData icone, String libelle, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icone, size: 16, color: AppColors.texteDoux),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  libelle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.texteDoux,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
