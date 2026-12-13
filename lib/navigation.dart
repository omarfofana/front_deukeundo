import 'package:material_ui/material_ui.dart';

import 'theme/app_colors.dart';

/// Ouvre un écran par-dessus l'écran courant.
Future<T?> ouvrir<T>(BuildContext context, Widget ecran, {bool plein = false}) {
  return Navigator.of(context).push<T>(
    MaterialPageRoute<T>(builder: (_) => ecran, fullscreenDialog: plein),
  );
}

/// Remplace toute la pile par un écran (connexion, déconnexion).
void remplacerTout(BuildContext context, Widget ecran) {
  Navigator.of(context).pushAndRemoveUntil<void>(
    MaterialPageRoute<void>(builder: (_) => ecran),
    (_) => false,
  );
}

/// Petit message de confirmation en bas de l'écran.
void afficherMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Demande une confirmation avant une action irréversible.
Future<bool> confirmer(
  BuildContext context, {
  required String titre,
  required String message,
  String action = 'Confirmer',
  bool dangereux = false,
}) async {
  final bool? reponse = await showDialog<bool>(
    context: context,
    builder: (BuildContext context) => AlertDialog(
      title: Text(titre),
      content: Text(message),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Annuler'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: dangereux
              ? TextButton.styleFrom(foregroundColor: AppColors.danger)
              : null,
          child: Text(action),
        ),
      ],
    ),
  );
  return reponse ?? false;
}

/// Demande un texte court dans une boîte de dialogue.
Future<String?> demanderTexte(
  BuildContext context, {
  required String titre,
  String indice = '',
  String action = 'Envoyer',
  bool masquer = false,
}) {
  final TextEditingController controleur = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (BuildContext context) => AlertDialog(
      title: Text(titre),
      content: TextField(
        controller: controleur,
        autofocus: true,
        obscureText: masquer,
        maxLines: masquer ? 1 : 3,
        decoration: InputDecoration(hintText: indice),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(controleur.text.trim()),
          child: Text(action),
        ),
      ],
    ),
  );
}
