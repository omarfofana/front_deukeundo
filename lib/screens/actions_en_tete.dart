import 'package:material_ui/material_ui.dart';

import '../navigation.dart';
import '../widgets/surface_premium.dart';
import 'notifications_screen.dart';

/// Bouton de l'en-tête des onglets : les notifications. Favoris et profil
/// ont leur propre onglet dans la barre du bas.
List<Widget> actionsEnTete(BuildContext context) {
  return <Widget>[
    BoutonRond(
      icone: Icons.notifications_none_rounded,
      semantique: 'Notifications',
      onTap: () => ouvrir<void>(context, const NotificationsScreen()),
    ),
  ];
}
