import 'package:material_ui/material_ui.dart';

import '../data/etat_app.dart';
import '../theme/theme_marine.dart';
import '../widgets/logo_deukendo.dart';
import 'connexion_screen.dart';
import 'coquille_screen.dart';

/// Écran de lancement : le logo au centre et un indicateur de chargement en
/// bas, le temps de démarrer Firebase et de reprendre la session.
class LancementScreen extends StatefulWidget {
  const LancementScreen({super.key, required this.demarrage});

  /// Travail de démarrage (Firebase, session…).
  final Future<void> Function() demarrage;

  /// Premier écran une fois l'application prête.
  static Widget ecranDeDepart() => EtatApp.instance.connecte
      ? const CoquilleScreen()
      : const ConnexionScreen();

  @override
  State<LancementScreen> createState() => _LancementScreenState();
}

class _LancementScreenState extends State<LancementScreen> {
  @override
  void initState() {
    super.initState();
    _demarrer();
  }

  Future<void> _demarrer() async {
    try {
      await Future.wait<void>(<Future<void>>[
        widget.demarrage(),
        // Assez long pour voir le logo, sans faire attendre.
        Future<void>.delayed(const Duration(milliseconds: 900)),
      ]);
    } on Object catch (e) {
      // Démarrage incomplet (réseau, Firebase…) : l'application reste
      // utilisable en invité.
      debugPrint('Démarrage incomplet : $e');
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, _, _) => LancementScreen.ecranDeDepart(),
        transitionsBuilder: (
          _,
          Animation<double> animation,
          _,
          Widget enfant,
        ) => FadeTransition(opacity: animation, child: enfant),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const FondMarine(
      child: Scaffold(
        body: SafeArea(
          child: Stack(
            children: <Widget>[
              Align(
                alignment: Alignment(0, -0.12),
                child: LogoDeukendoEmpile(taille: 112),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: EdgeInsets.only(bottom: 48),
                  child: SizedBox(
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: CouleursMarine.estompe,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
