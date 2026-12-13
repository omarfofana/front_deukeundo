import 'package:material_ui/material_ui.dart';

import '../compte.dart';
import '../data/donnees_demo.dart';
import '../data/etat_app.dart';
import '../navigation.dart';
import '../theme/app_colors.dart';
import '../widgets/avatar_utilisateur.dart';
import '../widgets/en_tete.dart';
import '../widgets/etat_vide.dart';
import '../widgets/verre.dart';
import 'actions_en_tete.dart';
import 'conversation_screen.dart';
import '../widgets/animations.dart';

/// Onglet Colocs : profils compatibles, triés par compatibilité.
class ColocsScreen extends StatefulWidget {
  const ColocsScreen({super.key});

  @override
  State<ColocsScreen> createState() => _ColocsScreenState();
}

/// Filtre des profils : tous, ceux qui cherchent, ceux qui proposent.
enum _Filtre { tous, cherchent, proposent }

class _ColocsScreenState extends State<ColocsScreen> {
  _Filtre _filtre = _Filtre.tous;

  @override
  Widget build(BuildContext context) {
    final List<ColocDemo> tous = List<ColocDemo>.of(EtatApp.instance.colocs)
      ..sort((ColocDemo a, ColocDemo b) => b.compatibilite - a.compatibilite);
    final List<ColocDemo> affiches = tous.where((ColocDemo c) {
      return switch (_filtre) {
        _Filtre.tous => true,
        _Filtre.cherchent => !c.proposeUnBien,
        _Filtre.proposent => c.proposeUnBien,
      };
    }).toList();
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: EnTete(
        retour: Navigator.of(context).canPop(),
        actions: actionsEnTete(context),
      ),
      body: ListeVerre(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: <Widget>[
          const TitrePage(
            titre: 'Colocs compatibles',
            accroche:
                'Personnes dont le rythme de vie, le budget et les '
                'habitudes correspondent aux tiens.',
          ),
          const SizedBox(height: 20),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: Row(
              children: <Widget>[
                _puce('Tous (${tous.length})', _Filtre.tous),
                const SizedBox(width: 8),
                _puce('Cherche chambre', _Filtre.cherchent),
                const SizedBox(width: 8),
                _puce('Propose un bien', _Filtre.proposent),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (affiches.isEmpty)
            const EtatVide(
              icone: Icons.group_outlined,
              titre: 'Aucun profil pour le moment',
              message:
                  'Les colocataires compatibles avec toi apparaîtront ici '
                  'dès leur inscription.',
            ),
          for (final (int i, ColocDemo c) in affiches.indexed) ...<Widget>[
            Apparition(
              index: i,
              child: CarteColoc(coloc: c),
            ),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }

  Widget _puce(String libelle, _Filtre filtre) {
    return Puce(
      libelle,
      style: _filtre == filtre ? StylePuce.active : StylePuce.claire,
      onTap: () => setState(() => _filtre = filtre),
    );
  }
}

/// Carte d'un profil compatible : portrait, compatibilité, citation,
/// critères, puis critères communs et bouton « Écrire ».
class CarteColoc extends StatelessWidget {
  const CarteColoc({super.key, required this.coloc});

  final ColocDemo coloc;

  Future<void> _ecrire(BuildContext context) async {
    final bool ok = await exigerCompte(
      context,
      raison: 'Connecte-toi pour écrire à ${coloc.prenom}.',
    );
    if (!ok || !context.mounted) return;
    final ConversationDemo c = EtatApp.instance.conversationAvecPersonne(
      coloc.nom,
      sujet: 'Profil compatible · ${coloc.compatibilite} %',
    );
    await ouvrir<void>(context, ConversationScreen(conversation: c));
  }

  @override
  Widget build(BuildContext context) {
    return Pression(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: Carte.fond(rayon: 16),
        foregroundDecoration: Carte.bord(rayon: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: AppColors.fondRetrait,
                    shape: BoxShape.circle,
                  ),
                  child: AvatarUtilisateur(nom: coloc.nom, taille: 52),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              '${coloc.prenom}, ${coloc.age} ans',
                              style: const TextStyle(
                                fontFamily: 'Lexend',
                                fontSize: 18,
                                height: 24 / 18,
                                fontWeight: FontWeight.w600,
                                color: AppColors.texte,
                              ),
                            ),
                          ),
                          if (coloc.verifie) ...<Widget>[
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.verified_rounded,
                              size: 18,
                              color: AppColors.bleuNuit,
                              semanticLabel: 'Profil vérifié',
                            ),
                          ],
                        ],
                      ),
                      Text(
                        '${coloc.metier} · ${coloc.projet}',
                        style: const TextStyle(
                          fontSize: 14,
                          height: 20 / 14,
                          color: AppColors.texteDoux,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                BadgeCompatibilite(coloc.compatibilite, long: false),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '« ${coloc.citation} »',
              style: const TextStyle(
                fontSize: 14,
                height: 20 / 14,
                color: AppColors.texte,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final String critere in coloc.criteres)
                  Puce(critere, style: StylePuce.douce, petite: true),
              ],
            ),
            const SizedBox(height: 12),
            const Filet(),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    '${coloc.criteresCommuns} critères communs sur 5',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.texteDoux,
                    ),
                  ),
                ),
                _BoutonFavoriColoc(coloc: coloc),
                const SizedBox(width: 8),
                BoutonCompact(
                  'Écrire',
                  icone: Icons.chat_bubble_outline_rounded,
                  onPressed: () => _ecrire(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Cœur pour enregistrer un profil dans « Mes favoris ».
class _BoutonFavoriColoc extends StatelessWidget {
  const _BoutonFavoriColoc({required this.coloc});

  final ColocDemo coloc;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: EtatApp.instance,
      builder: (BuildContext context, _) {
        final bool favori = EtatApp.instance.estColocFavori(coloc);
        return IconButton(
          tooltip: favori ? 'Retirer des favoris' : 'Enregistrer ce profil',
          onPressed: () => EtatApp.instance.basculerColocFavori(coloc),
          icon: IconeRebond(
            child: Icon(
              key: ValueKey<bool>(favori),
              favori ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
              size: 20,
              color: favori ? AppColors.danger : AppColors.texteDoux,
            ),
          ),
        );
      },
    );
  }
}
