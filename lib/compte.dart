import 'package:material_ui/material_ui.dart';

import 'data/etat_app.dart';
import 'navigation.dart';
import 'screens/connexion_screen.dart';
import 'screens/inscription_screen.dart';

/// Vérifie qu'un compte est connecté avant une action (postuler, écrire,
/// publier…). Sinon, propose de se connecter ou de créer un compte.
Future<bool> exigerCompte(BuildContext context, {String? raison}) async {
  if (EtatApp.instance.connecte) return true;
  final String? choix = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (BuildContext context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'Un compte est nécessaire',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              raison ??
                  'Connectez-vous pour postuler, écrire aux annonceurs et '
                      'retrouver vos favoris.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 22),
            FilledButton(
              onPressed: () => Navigator.of(context).pop('inscription'),
              child: const Text('Créer un compte'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop('connexion'),
              child: const Text('J’ai déjà un compte'),
            ),
          ],
        ),
      ),
    ),
  );
  if (!context.mounted || choix == null) return false;
  await ouvrir<void>(
    context,
    choix == 'inscription'
        ? const InscriptionScreen(revenirApres: true)
        : const ConnexionScreen(revenirApres: true),
  );
  return EtatApp.instance.connecte;
}
