import 'package:material_ui/material_ui.dart';

import '../data/donnees_demo.dart';
import '../data/etat_app.dart';
import '../theme/app_colors.dart';
import 'avatar_utilisateur.dart';
import 'en_tete.dart';
import 'format.dart';
import 'photo_placeholder.dart';
import 'verre.dart';
import 'animations.dart';

/// Carte d'annonce du prototype : photo avec compatibilité et cœur, titre et
/// prix, puis colocataires et bouton d'action.
///
/// La version compacte (une ligne avec vignette) sert à la recherche
/// avancée.
class CarteAnnonce extends StatelessWidget {
  const CarteAnnonce({
    super.key,
    required this.annonce,
    this.compacte = false,
    this.onTap,
    this.action = 'Voir',
    this.onAction,
    this.pied,
    this.hauteurPhoto = 176,
  });

  final AnnonceDemo annonce;
  final bool compacte;

  /// Toucher la carte (ouvre l'annonce).
  final VoidCallback? onTap;

  /// Libellé du bouton en bas à droite (« Voir », « Contacter »).
  final String action;

  /// Action du bouton ; par défaut, la même que [onTap].
  final VoidCallback? onAction;

  /// Texte en bas à gauche à la place des colocataires
  /// (« Disponible 1er décembre »).
  final String? pied;
  final double hauteurPhoto;

  int get _teinte => annonce.titre.length;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: EtatApp.instance,
      builder: (BuildContext context, _) {
        final bool favori = EtatApp.instance.estFavori(annonce);
        return Pression(
          child: GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: compacte
                ? _versionCompacte(context, favori)
                : _versionComplete(context, favori),
          ),
        );
      },
    );
  }

  Widget _boutonFavori({required bool favori, required Widget enfant}) {
    return Semantics(
      button: true,
      label: favori ? 'Retirer des favoris' : 'Ajouter aux favoris',
      child: GestureDetector(
        onTap: () => EtatApp.instance.basculerFavori(annonce),
        behavior: HitTestBehavior.opaque,
        child: enfant,
      ),
    );
  }

  /// « 14 m² meublée · Coloc de 3 · Libre 1er décembre »
  String get _resume {
    final List<String> morceaux = <String>[
      if (annonce.surface > 0)
        '${annonce.surface} m²${annonce.meuble ? ' meublée' : ''}',
      'Coloc de ${annonce.colocataires.length + 1}',
      annonce.disponibleLe == 'Immédiatement'
          ? 'Libre maintenant'
          : 'Libre ${annonce.disponibleLe}',
    ];
    return morceaux.join(' · ');
  }

  Widget _versionComplete(BuildContext context, bool favori) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: Carte.fond(rayon: 16),
      foregroundDecoration: Carte.bord(rayon: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Stack(
            children: <Widget>[
              PhotoPlaceholder(
                hauteur: hauteurPhoto,
                rayon: 0,
                teinte: _teinte,
                image: annonce.photo(0),
              ),
              if (annonce.compatibilite > 0)
                Positioned(
                  top: 12,
                  left: 12,
                  child: BadgeCompatibilite(annonce.compatibilite),
                ),
              Positioned(
                top: 12,
                right: 12,
                child: _boutonFavori(
                  favori: favori,
                  enfant: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.bordure),
                    ),
                    child: IconeRebond(
                      child: Icon(
                        key: ValueKey<bool>(favori),
                        favori
                            ? Icons.favorite_rounded
                            : Icons.favorite_outline_rounded,
                        size: 18,
                        color: favori ? AppColors.danger : AppColors.texte,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            annonce.titreCarte,
                            style: const TextStyle(
                              fontFamily: 'Lexend',
                              fontSize: 18,
                              height: 24 / 18,
                              fontWeight: FontWeight.w600,
                              color: AppColors.texte,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _resume,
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
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Text(
                          formatFcfa(annonce.prix),
                          style: const TextStyle(
                            fontFamily: 'Lexend',
                            fontSize: 16,
                            height: 24 / 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.texte,
                            fontFeatures: <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                        const Text(
                          'par mois',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.texteDoux,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Filet(),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(child: _basGauche()),
                    const SizedBox(width: 12),
                    BoutonCompact(action, onPressed: onAction ?? onTap),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Avatars des colocataires et leurs prénoms, ou l'annonceur.
  Widget _basGauche() {
    const TextStyle style = TextStyle(fontSize: 13, color: AppColors.texteDoux);
    if (pied != null) {
      return Text(pied!, style: style);
    }
    final List<ColocataireDemo> colocs = annonce.colocataires;
    final List<String> noms = colocs.isEmpty
        ? <String>[annonce.auteur]
        : colocs.map((ColocataireDemo c) => c.prenom).toList();
    final String texte = colocs.isEmpty
        ? 'Publié par ${annonce.auteur.split(' ').first}'
        : colocs.length == 1
        ? 'Avec ${noms.first}'
        : '${noms.take(colocs.length - 1).join(', ')} & ${noms.last}';
    return Row(
      children: <Widget>[
        SizedBox(
          width: 32.0 + (noms.length.clamp(1, 3) - 1) * 24,
          height: 32,
          child: Stack(
            children: <Widget>[
              for (int i = 0; i < noms.length.clamp(1, 3); i++)
                Positioned(
                  left: i * 24.0,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                    ),
                    child: AvatarUtilisateur(nom: noms[i], taille: 28),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            texte,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
      ],
    );
  }

  Widget _versionCompacte(BuildContext context, bool favori) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: Carte.fond(rayon: 20),
      foregroundDecoration: Carte.bord(rayon: 20),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 92,
            height: 92,
            child: PhotoPlaceholder(
              hauteur: 92,
              rayon: 14,
              teinte: _teinte,
              image: annonce.photo(0),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  annonce.titre,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  '${annonce.quartier} · ${annonce.chambres} chambres',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                Text.rich(
                  TextSpan(
                    children: <InlineSpan>[
                      TextSpan(
                        text: formatFcfa(annonce.coutTotal),
                        style: const TextStyle(
                          fontFamily: 'Lexend',
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.texte,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const TextSpan(
                        text: ' / mois',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: AppColors.texteEstompe,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _boutonFavori(
            favori: favori,
            enfant: Padding(
              padding: const EdgeInsets.all(6),
              child: IconeRebond(
                child: Icon(
                  key: ValueKey<bool>(favori),
                  favori
                      ? Icons.favorite_rounded
                      : Icons.favorite_outline_rounded,
                  size: 20,
                  color: favori ? AppColors.danger : AppColors.texteEstompe,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
