import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Message affiché quand une liste est vide.
class EtatVide extends StatelessWidget {
  const EtatVide({
    super.key,
    required this.icone,
    required this.titre,
    required this.message,
    this.actionLibelle,
    this.onAction,
  });

  final VoidCallback? onAction;

  final IconData icone;
  final String titre;
  final String message;
  final String? actionLibelle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            // Trois cercles concentriques, du plus pâle au plus franc.
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.sarcelleVoile.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Container(
                width: 84,
                height: 84,
                decoration: const BoxDecoration(
                  color: AppColors.sarcelleVoile,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                    boxShadow: AppOmbres.douce,
                  ),
                  child: Icon(icone, size: 24, color: AppColors.sarcelle),
                ),
              ),
            ),
            const SizedBox(height: 22),
            Text(titre, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (actionLibelle != null) ...<Widget>[
              const SizedBox(height: 24),
              SizedBox(
                width: 230,
                child: FilledButton(
                  onPressed: onAction,
                  child: Text(actionLibelle!),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
