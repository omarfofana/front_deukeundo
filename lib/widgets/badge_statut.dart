import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

enum TonBadge { neutre, succes, attente, danger }

/// Petite pastille de statut (candidature, annonce, signalement…), avec un
/// point de couleur devant le libellé.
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
      AppColors.sarcelleVoile,
      AppColors.sarcelle,
      AppColors.sarcelleProfond,
    ),
    TonBadge.attente => (AppColors.jauneVoile, AppColors.jaune, AppColors.or),
    TonBadge.danger => (
      AppColors.orangeVoile,
      AppColors.orange,
      Color(0xFFD9512A),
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
              fontWeight: FontWeight.w700,
              color: texteCouleur,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}
