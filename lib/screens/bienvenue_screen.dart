import 'package:material_ui/material_ui.dart';

import '../data/etat_app.dart';
import '../navigation.dart';
import '../theme/app_colors.dart';
import '../widgets/logo_deukendo.dart';
import 'connexion_screen.dart';
import 'coquille_screen.dart';
import 'inscription_screen.dart';

/// Premier écran avant connexion : présentation et accès au compte.
class BienvenueScreen extends StatelessWidget {
  const BienvenueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.encre,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.degradeNuit),
        child: Stack(
          children: <Widget>[
            // Halo lumineux et toit géant en filigrane.
            Positioned(
              top: -120,
              right: -120,
              child: Container(
                width: 340,
                height: 340,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: <Color>[
                      AppColors.sarcelle.withValues(alpha: 0.35),
                      AppColors.sarcelle.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 70,
              right: -60,
              child: Opacity(
                opacity: 0.07,
                child: const LogoDeukendo(
                  taille: 300,
                  variante: VarianteLogo.symboleClair,
                ),
              ),
            ),
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(28, 20, 28, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const LogoDeukendoComplet(taille: 34, surFondSombre: true),
                    const SizedBox(height: 72),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: AppColors.jaune.withValues(alpha: 0.5),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.verified_rounded,
                            size: 14,
                            color: AppColors.jaune,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Colocation vérifiée à Dakar',
                            style: TextStyle(
                              color: AppColors.jaune,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Vivre ensemble,\nen toute confiance.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 38,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.6,
                        height: 1.08,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Trouvez une chambre, choisissez vos colocataires et '
                      'accordez-vous sur les règles avant d’emménager.',
                      style: TextStyle(
                        color: AppColors.bleuBrume.withValues(alpha: 0.9),
                        fontSize: 15.5,
                        height: 1.55,
                      ),
                    ),
                    const SizedBox(height: 36),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                      child: Column(
                        children: <Widget>[
                          _argument(
                            Icons.search_rounded,
                            'Trouvez une chambre',
                            'Par quartier, budget et date d’entrée.',
                            AppColors.bleuBrume,
                          ),
                          _argument(
                            Icons.groups_2_outlined,
                            'Choisissez vos colocataires',
                            'Règles de vie annoncées dès le départ.',
                            AppColors.sarcelle,
                          ),
                          _argument(
                            Icons.shield_outlined,
                            'Échangez en confiance',
                            'Avis, modération et signalement.',
                            AppColors.jaune,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 36),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: FilledButton(
                        onPressed: () =>
                            ouvrir<void>(context, const InscriptionScreen()),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.creme,
                          foregroundColor: AppColors.encre,
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Text('Créer un compte'),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward_rounded, size: 18),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () =>
                          ouvrir<void>(context, const ConnexionScreen()),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.white.withValues(alpha: 0.04),
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.22),
                        ),
                      ),
                      child: const Text('J’ai déjà un compte'),
                    ),
                    const SizedBox(height: 10),
                    Center(
                      child: TextButton(
                        onPressed: () {
                          EtatApp.instance.continuerSansCompte();
                          remplacerTout(context, const CoquilleScreen());
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.bleuBrume,
                        ),
                        child: const Text('Continuer sans compte'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _argument(IconData icone, String titre, String texte, Color accent) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icone, size: 20, color: accent),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  titre,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  texte,
                  style: TextStyle(
                    color: AppColors.bleuBrume.withValues(alpha: 0.8),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
