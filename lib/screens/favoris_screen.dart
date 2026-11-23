import 'package:material_ui/material_ui.dart';

import '../data/donnees_demo.dart';
import '../data/etat_app.dart';
import '../navigation.dart';
import '../widgets/carte_annonce.dart';
import '../widgets/etat_vide.dart';
import 'detail_annonce_screen.dart';

/// Annonces mises en favori par l'utilisateur.
class FavorisScreen extends StatelessWidget {
  const FavorisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final EtatApp etat = EtatApp.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Mes favoris')),
      body: ListenableBuilder(
        listenable: etat,
        builder: (BuildContext context, _) {
          final List<AnnonceDemo> favoris = etat.favoris;
          if (favoris.isEmpty) {
            return EtatVide(
              icone: Icons.favorite_outline_rounded,
              titre: 'Aucun favori',
              message: 'Touchez le cœur d’une annonce pour la retrouver ici.',
              actionLibelle: 'Parcourir les annonces',
              onAction: () => etat.ouvrirRecherche(),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: <Widget>[
              Text(
                '${favoris.length} annonce${favoris.length > 1 ? 's' : ''} '
                'enregistrée${favoris.length > 1 ? 's' : ''}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              for (final AnnonceDemo annonce in favoris) ...<Widget>[
                CarteAnnonce(
                  annonce: annonce,
                  onTap: () => ouvrir<void>(
                    context,
                    DetailAnnonceScreen(annonce: annonce),
                  ),
                ),
                const SizedBox(height: 14),
              ],
            ],
          );
        },
      ),
    );
  }
}
