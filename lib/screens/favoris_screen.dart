import 'package:material_ui/material_ui.dart';

import '../compte.dart';
import '../data/donnees_demo.dart';
import '../data/etat_app.dart';
import '../navigation.dart';
import '../theme/app_colors.dart';
import '../widgets/carte_annonce.dart';
import '../widgets/en_tete.dart';
import '../widgets/verre.dart';
import '../widgets/etat_vide.dart';
import 'colocs_screen.dart';
import 'conversation_screen.dart';
import 'detail_annonce_screen.dart';
import '../widgets/animations.dart';

/// Mes favoris : logements et profils de colocs enregistrés.
class FavorisScreen extends StatefulWidget {
  const FavorisScreen({super.key});

  @override
  State<FavorisScreen> createState() => _FavorisScreenState();
}

class _FavorisScreenState extends State<FavorisScreen> {
  bool _colocs = false;

  Future<void> _contacter(AnnonceDemo annonce) async {
    if (!await exigerCompte(context)) return;
    if (!mounted) return;
    final ConversationDemo c = EtatApp.instance.conversationPour(annonce);
    await ouvrir<void>(context, ConversationScreen(conversation: c));
  }

  @override
  Widget build(BuildContext context) {
    final EtatApp etat = EtatApp.instance;
    return ListenableBuilder(
      listenable: etat,
      builder: (BuildContext context, _) {
        final List<AnnonceDemo> logements = etat.favoris;
        final List<ColocDemo> colocs = etat.colocsFavoris;
        final int total = logements.length + colocs.length;
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: EnTete(
            titre: 'Mes favoris',
            retour: Navigator.of(context).canPop(),
            actions: <Widget>[
              Text(
                '$total enregistré${total > 1 ? 's' : ''}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          body: ListeVerre(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: _onglet(
                      'Logements (${logements.length})',
                      !_colocs,
                      () => setState(() => _colocs = false),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _onglet(
                      'Colocs (${colocs.length})',
                      _colocs,
                      () => setState(() => _colocs = true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (!_colocs && logements.isEmpty)
                EtatVide(
                  icone: Icons.favorite_outline_rounded,
                  titre: 'Aucun logement enregistré',
                  message:
                      'Touche le cœur d’une annonce pour la retrouver '
                      'ici.',
                  actionLibelle: 'Parcourir les annonces',
                  onAction: () {
                    etat.ouvrirRecherche();
                    Navigator.of(context).maybePop();
                  },
                ),
              if (_colocs && colocs.isEmpty)
                const EtatVide(
                  icone: Icons.group_outlined,
                  titre: 'Aucun profil enregistré',
                  message:
                      'Touche le cœur d’un profil compatible pour le '
                      'retrouver ici.',
                ),
              if (!_colocs)
                for (final (int i, AnnonceDemo annonce)
                    in logements.indexed) ...<Widget>[
                  Apparition(
                    index: i,
                    child: CarteAnnonce(
                      annonce: annonce,
                      hauteurPhoto: 160,
                      action: 'Contacter',
                      pied: annonce.disponibleLe == 'Immédiatement'
                          ? 'Disponible immédiatement'
                          : 'Disponible ${annonce.disponibleLe}',
                      onTap: () => ouvrir<void>(
                        context,
                        DetailAnnonceScreen(annonce: annonce),
                      ),
                      onAction: () => _contacter(annonce),
                    ),
                  ),
                  const SizedBox(height: 16),
                ]
              else
                for (final (int i, ColocDemo c) in colocs.indexed) ...<Widget>[
                  Apparition(
                    index: i,
                    child: CarteColoc(coloc: c),
                  ),
                  const SizedBox(height: 16),
                ],
            ],
          ),
        );
      },
    );
  }

  /// Onglet en pilule pleine largeur : marine s'il est actif.
  Widget _onglet(String libelle, bool actif, VoidCallback onTap) {
    return Semantics(
      button: true,
      selected: actif,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: actif ? AppColors.bleuNuit : AppColors.surface,
            borderRadius: BorderRadius.circular(999),
            border: actif ? null : Border.all(color: AppColors.bordure),
          ),
          child: Text(
            libelle,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: actif ? AppColors.blanc : AppColors.texte,
            ),
          ),
        ),
      ),
    );
  }
}
