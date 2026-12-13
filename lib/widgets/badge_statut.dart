import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

enum TonBadge { neutre, succes, attente, danger }

/// Petite pastille de statut (candidature, annonce, signalement…) : fond
/// neutre, seul le point devant le libellé porte la couleur.
class BadgeStatut extends StatelessWidget {
  const BadgeStatut({
    super.key,
    required this.texte,
    this.ton = TonBadge.neutre,
  });

  final String texte;
  final TonBadge ton;

  factory BadgeStatut.depuisStatut(String statut) {
    final TonBadge ton = switch (statut.toLowerCase()) {
      'acceptée' || 'publiée' || 'disponible' || 'traité' => TonBadge.succes,
      'en attente' || 'en cours' || 'brouillon' => TonBadge.attente,
      'refusée' || 'signalé' || 'masquée' || 'indisponible' => TonBadge.danger,
      _ => TonBadge.neutre,
    };
    return BadgeStatut(texte: statut, ton: ton);
  }

  /// (fond, point, texte)
  (Color, Color, Color) get _couleurs => switch (ton) {
    TonBadge.succes => (
      AppColors.fondRetrait,
      AppColors.succes,
      AppColors.texte,
    ),
    TonBadge.attente => (
      AppColors.fondRetrait,
      AppColors.jaune,
      AppColors.texte,
    ),
    TonBadge.danger => (
      AppColors.fondRetrait,
      AppColors.rouge,
      AppColors.texte,
    ),
    TonBadge.neutre => (
      AppColors.fondRetrait,
      AppColors.texteEstompe,
      AppColors.texteDoux,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final (Color fond, Color point, Color texteCouleur) = _couleurs;
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 5, 10, 5),
      decoration: BoxDecoration(
        color: fond,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: point, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            texte,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: texteCouleur,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}
