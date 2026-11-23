import 'package:material_ui/material_ui.dart';

import '../data/donnees_demo.dart';
import '../data/etat_app.dart';
import '../theme/app_colors.dart';
import 'format.dart';
import 'photo_placeholder.dart';

/// Carte d'annonce utilisée dans l'accueil, la recherche et les favoris.
class CarteAnnonce extends StatelessWidget {
  const CarteAnnonce({
    super.key,
    required this.annonce,
    this.compacte = false,
    this.onTap,
  });

  final AnnonceDemo annonce;
  final bool compacte;
  final VoidCallback? onTap;

  int get _teinte => annonce.titre.length;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: EtatApp.instance,
      builder: (BuildContext context, _) {
        final bool favori = EtatApp.instance.estFavori(annonce);
        return GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: compacte
              ? _versionCompacte(context, favori)
              : _versionComplete(context, favori),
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

  Widget _versionComplete(BuildContext context, bool favori) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.bordure, width: 0.8),
        boxShadow: AppOmbres.douce,
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Stack(
            children: <Widget>[
              PhotoPlaceholder(hauteur: 176, rayon: 18, teinte: _teinte),
              Positioned(
                top: 12,
                left: 12,
                child: _pastille(
                  icone: Icons.event_available_rounded,
                  texte: 'Dès le ${annonce.disponibleLe}',
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: _boutonFavori(
                  favori: favori,
                  enfant: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.surface.withValues(alpha: 0.92),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      favori
                          ? Icons.favorite_rounded
                          : Icons.favorite_outline_rounded,
                      size: 19,
                      color: favori ? AppColors.danger : AppColors.texte,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 12,
                left: 12,
                child: Row(
                  children: <Widget>[
                    for (int i = 0; i < 4; i++)
                      Container(
                        width: i == 0 ? 16 : 6,
                        height: 6,
                        margin: const EdgeInsets.only(right: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(
                            alpha: i == 0 ? 0.95 : 0.55,
                          ),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 14, 10, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        annonce.titre,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.texte,
                          letterSpacing: -0.4,
                          height: 1.25,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    _note(),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${annonce.quartier}, ${annonce.ville}  ·  ${annonce.type}  ·  '
                  '${annonce.chambres} ch.',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.texteDoux),
                ),
                const SizedBox(height: 14),
                const Divider(),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: <InlineSpan>[
                            TextSpan(
                              text: formatFcfa(annonce.coutTotal),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.texte,
                                letterSpacing: -0.6,
                              ),
                            ),
                            const TextSpan(
                              text: '  / mois',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.texteEstompe,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.sarcelleVoile,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        'Charges incluses',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.sarcelleProfond,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pastille({required IconData icone, required String texte}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icone, size: 13, color: AppColors.sarcelleProfond),
          const SizedBox(width: 5),
          Text(
            texte,
            style: const TextStyle(
              color: AppColors.texte,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _note() {
    if (annonce.nombreAvis == 0) {
      return const Text(
        'Nouveau',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.sarcelleProfond,
        ),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const Icon(Icons.star_rounded, size: 16, color: AppColors.jaune),
        const SizedBox(width: 3),
        Text(
          annonce.note.toStringAsFixed(1),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.texte,
          ),
        ),
        Text(
          ' (${annonce.nombreAvis})',
          style: const TextStyle(fontSize: 12, color: AppColors.texteEstompe),
        ),
      ],
    );
  }

  Widget _versionCompacte(BuildContext context, bool favori) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.bordure, width: 0.8),
        boxShadow: AppOmbres.douce,
      ),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 92,
            height: 92,
            child: PhotoPlaceholder(hauteur: 92, rayon: 14, teinte: _teinte),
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
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.texte,
                          letterSpacing: -0.4,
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
              child: Icon(
                favori
                    ? Icons.favorite_rounded
                    : Icons.favorite_outline_rounded,
                size: 20,
                color: favori ? AppColors.danger : AppColors.texteEstompe,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
