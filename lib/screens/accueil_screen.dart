import 'package:material_ui/material_ui.dart';

import '../compte.dart';
import '../data/donnees_demo.dart';
import '../data/etat_app.dart';
import '../navigation.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/carte_annonce.dart';
import '../widgets/en_tete.dart';
import '../widgets/verre.dart';
import '../widgets/etat_vide.dart';
import 'actions_en_tete.dart';
import 'detail_annonce_screen.dart';
import 'publier_annonce_screen.dart';
import 'colocs_screen.dart';
import '../widgets/animations.dart';

/// Onglet Accueil : « Trouve ta coloc », accès aux colocs compatibles et à
/// « Proposer une chambre », puis chambres disponibles.
/// La recherche a son propre onglet.
class AccueilScreen extends StatefulWidget {
  const AccueilScreen({super.key});

  @override
  State<AccueilScreen> createState() => _AccueilScreenState();
}

class _AccueilScreenState extends State<AccueilScreen> {
  final EtatApp _etat = EtatApp.instance;

  Future<void> _publier() async {
    final bool ok = await exigerCompte(
      context,
      raison:
          'Connecte-toi pour publier ta chambre et recevoir des '
          'candidatures.',
    );
    if (!ok || !mounted) return;
    await ouvrir<void>(context, const PublierAnnonceScreen(), plein: true);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _etat,
      builder: (BuildContext context, _) => _page(context),
    );
  }

  Widget _page(BuildContext context) {
    final List<AnnonceDemo> annonces = _etat.annonces;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: EnTete(actions: actionsEnTete(context)),
      body: ListeVerre(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: <Widget>[
          const TitrePage(
            titre: 'Trouve ta coloc',
            accroche:
                'Chambres vérifiées et colocataires compatibles près '
                'de chez toi.',
          ),
          const SizedBox(height: 24),
          _raccourci(
            icone: Icons.group_outlined,
            fondIcone: AppColors.jaune,
            titre: 'Colocs compatibles',
            texte: 'Les profils qui te ressemblent',
            onTap: () => ouvrir<void>(context, const ColocsScreen()),
          ),
          const SizedBox(height: 12),
          _raccourci(
            icone: Icons.add_home_outlined,
            fondIcone: AppColors.orange,
            titre: 'Proposer une chambre',
            texte: 'Publie ton annonce et trouve ton coloc',
            onTap: _publier,
          ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              const Expanded(
                child: Text('Chambres disponibles', style: Typo.titre2),
              ),
              Text(
                '${annonces.length} annonce'
                '${annonces.length > 1 ? 's' : ''}',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.texteDoux,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (annonces.isEmpty)
            const EtatVide(
              icone: Icons.bed_outlined,
              titre: 'Aucune chambre pour le moment',
              message: 'Les nouvelles annonces apparaîtront ici.',
            ),
          for (final (int i, AnnonceDemo annonce)
              in annonces.indexed) ...<Widget>[
            Apparition(
              index: i,
              child: CarteAnnonce(
                annonce: annonce,
                onTap: () => ouvrir<void>(
                  context,
                  DetailAnnonceScreen(annonce: annonce),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }

  /// Carte d'accès rapide : pastille colorée, titre et phrase.
  Widget _raccourci({
    required IconData icone,
    required Color fondIcone,
    required String titre,
    required String texte,
    required VoidCallback onTap,
  }) {
    return Pression(
      child: Material(
        color: AppColors.surface,
        shape: Carte.forme(rayon: 16),
        child: InkWell(
          onTap: onTap,
          customBorder: Carte.contour(rayon: 16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: <Widget>[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: fondIcone,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icone, size: 22, color: AppColors.bleuNuit),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        titre,
                        style: const TextStyle(
                          fontFamily: 'Lexend',
                          fontSize: 18,
                          height: 24 / 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.texte,
                        ),
                      ),
                      Text(
                        texte,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 20 / 14,
                          color: AppColors.texteDoux,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: AppColors.texteDoux,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
