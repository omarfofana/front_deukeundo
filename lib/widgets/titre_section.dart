import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Titre de section avec action optionnelle à droite.
class TitreSection extends StatelessWidget {
  const TitreSection({
    super.key,
    required this.titre,
    this.action,
    this.sousTitre,
    this.surtitre,
    this.onAction,
  });

  final VoidCallback? onAction;

  final String titre;
  final String? action;
  final String? sousTitre;

  /// Petit libellé en capitales au-dessus du titre.
  final String? surtitre;

  @override
  Widget build(BuildContext context) {
    final TextTheme textes = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (surtitre != null) ...<Widget>[
                Text(surtitre!.toUpperCase(), style: textes.labelSmall),
                const SizedBox(height: 4),
              ],
              Text(titre, style: textes.titleLarge),
              if (sousTitre != null) ...<Widget>[
                const SizedBox(height: 2),
                Text(sousTitre!, style: textes.bodySmall),
              ],
            ],
          ),
        ),
        if (action != null)
          GestureDetector(
            onTap: onAction,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.only(left: 12, bottom: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    action!,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.texte,
                      letterSpacing: -0.1,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 15,
                    color: AppColors.texte,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
