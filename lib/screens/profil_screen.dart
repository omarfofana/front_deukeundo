import 'package:material_ui/material_ui.dart';

import '../data/etat_app.dart';
import '../navigation.dart';
import '../theme/app_colors.dart';
import '../widgets/avatar_utilisateur.dart';
import '../widgets/etat_vide.dart';
import '../widgets/surface_premium.dart';
import '../widgets/titre_section.dart';
import 'administration_screen.dart';
import 'aide_screen.dart';
import 'avis_screen.dart';
import 'bienvenue_screen.dart';
import 'candidatures_screen.dart';
import 'cohabitation_screen.dart';
import 'connexion_screen.dart';
import 'inscription_screen.dart';
import 'mes_annonces_screen.dart';
import 'modifier_profil_screen.dart';
import 'notifications_screen.dart';

/// Profil de l'utilisateur connecté.
class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  Future<void> _deconnecter(BuildContext context) async {
    final bool ok = await confirmer(
      context,
      titre: 'Se déconnecter ?',
      message: 'Vous pourrez vous reconnecter à tout moment.',
      action: 'Se déconnecter',
    );
    if (!ok || !context.mounted) return;
    EtatApp.instance.deconnecter();
    remplacerTout(context, const BienvenueScreen());
  }

  Future<void> _completerVerification(BuildContext context) async {
    if (EtatApp.instance.identiteVerifiee) return;
    final bool ok = await confirmer(
      context,
      titre: 'Vérifier mon identité',
      message:
          'Photographiez votre carte d’identité ou votre passeport. Les '
          'membres vérifiés reçoivent davantage de réponses.',
      action: 'Envoyer ma pièce',
    );
    if (!ok || !context.mounted) return;
    EtatApp.instance.verifierIdentite();
    afficherMessage(context, 'Identité vérifiée : votre profil est complet.');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: EtatApp.instance,
      builder: (BuildContext context, _) {
        if (!EtatApp.instance.connecte) return _invite(context);
        return _page(context);
      },
    );
  }

  Widget _invite(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mon profil')),
      body: Column(
        children: <Widget>[
          const Expanded(
            child: EtatVide(
              icone: Icons.person_outline_rounded,
              titre: 'Vous naviguez en invité',
              message:
                  'Créez un compte pour postuler, enregistrer vos favoris et '
                  'échanger avec les annonceurs.',
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                FilledButton(
                  onPressed: () => ouvrir<void>(
                    context,
                    const InscriptionScreen(revenirApres: true),
                  ),
                  child: const Text('Créer un compte'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () => ouvrir<void>(
                    context,
                    const ConnexionScreen(revenirApres: true),
                  ),
                  child: const Text('J’ai déjà un compte'),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () => ouvrir<void>(context, const AideScreen()),
                  child: const Text('Aide et sécurité'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _page(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          _enTete(context),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Transform.translate(
                  offset: const Offset(0, -36),
                  child: _statistiques(),
                ),
                _verifications(context),
                const SizedBox(height: 28),
                TitreSection(
                  titre: 'Préférences de vie',
                  sousTitre: 'Pour vous proposer des colocataires compatibles',
                  action: 'Modifier',
                  onAction: () =>
                      ouvrir<void>(context, const ModifierProfilScreen()),
                ),
                const SizedBox(height: 14),
                _preferences(),
                const SizedBox(height: 28),
                const TitreSection(titre: 'Mon espace'),
                const SizedBox(height: 14),
                _menu(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _enTete(BuildContext context) {
    final Profil profil = EtatApp.instance.profil!;
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.degradeNuit,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 64),
          child: Column(
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Expanded(
                    child: Text(
                      'Mon profil',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  BoutonRond(
                    icone: Icons.settings_outlined,
                    fond: Colors.white.withValues(alpha: 0.1),
                    couleurIcone: Colors.white,
                    semantique: 'Paramètres',
                    onTap: () =>
                        ouvrir<void>(context, const ModifierProfilScreen()),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              AvatarUtilisateur(
                nom: profil.nomComplet,
                taille: 88,
                anneau: true,
                verifie: EtatApp.instance.identiteVerifiee,
              ),
              const SizedBox(height: 14),
              Text(
                profil.nomComplet,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${profil.role} · Dakar · membre depuis 2026',
                style: TextStyle(
                  color: AppColors.bleuBrume.withValues(alpha: 0.85),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () =>
                    ouvrir<void>(context, const ModifierProfilScreen()),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.white.withValues(alpha: 0.06),
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
                  shape: const StadiumBorder(),
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text('Modifier mon profil'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statistiques() {
    const List<(String, String)> stats = <(String, String)>[
      ('4,7', 'Note moyenne'),
      ('8', 'Avis reçus'),
      ('2', 'Colocations'),
    ];
    return SurfacePremium(
      padding: const EdgeInsets.symmetric(vertical: 18),
      ombre: AppOmbres.elevee,
      child: Row(
        children: <Widget>[
          for (int i = 0; i < stats.length; i++) ...<Widget>[
            if (i > 0)
              Container(width: 0.8, height: 34, color: AppColors.bordure),
            Expanded(
              child: Column(
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      if (i == 0) ...<Widget>[
                        const Icon(
                          Icons.star_rounded,
                          size: 18,
                          color: AppColors.jaune,
                        ),
                        const SizedBox(width: 3),
                      ],
                      Text(
                        stats[i].$1,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.texte,
                          letterSpacing: -0.6,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    stats[i].$2,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.texteEstompe,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _verifications(BuildContext context) {
    final bool identite = EtatApp.instance.identiteVerifiee;
    final List<(IconData, String, bool)> items = <(IconData, String, bool)>[
      (Icons.mail_outline_rounded, 'E-mail', true),
      (Icons.phone_outlined, 'Téléphone', true),
      (Icons.badge_outlined, 'Identité', identite),
    ];
    final int faits = items.where(((IconData, String, bool) i) => i.$3).length;
    return GestureDetector(
      onTap: () => _completerVerification(context),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.jauneVoile,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.jaune.withValues(alpha: 0.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(
                  Icons.verified_rounded,
                  color: AppColors.or,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    faits == items.length
                        ? 'Profil entièrement vérifié'
                        : 'Profil vérifié à $faits/${items.length}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (faits < items.length)
                  const Text(
                    'Compléter',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.or,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: faits / items.length,
                minHeight: 6,
                color: AppColors.jaune,
                backgroundColor: const Color(0x33FFC13B),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                for (final (IconData icone, String libelle, bool ok) in items)
                  Expanded(
                    child: Row(
                      children: <Widget>[
                        Icon(
                          ok ? Icons.check_circle_rounded : icone,
                          size: 16,
                          color: ok
                              ? AppColors.sarcelle
                              : AppColors.texteEstompe,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            libelle,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: ok
                                  ? AppColors.texte
                                  : AppColors.texteEstompe,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _preferences() {
    final Profil profil = EtatApp.instance.profil!;
    final List<(IconData, String)> preferences = <(IconData, String)>[
      if (profil.nonFumeur) (Icons.smoke_free_rounded, 'Non-fumeur'),
      profil.animaux
          ? (Icons.pets_outlined, 'Accepte les animaux')
          : (Icons.pets_outlined, 'Sans animaux'),
      if (profil.visiteurs)
        (Icons.people_outline_rounded, 'Visiteurs bienvenus'),
      (Icons.payments_outlined, 'Budget 80–120k'),
      if (!profil.visible) (Icons.visibility_off_outlined, 'Profil masqué'),
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        for (final (IconData icone, String libelle) in preferences)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.bordure),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(icone, size: 15, color: AppColors.sarcelle),
                const SizedBox(width: 6),
                Text(
                  libelle,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.texte,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _menu(BuildContext context) {
    final List<(IconData, String, Color, Color, VoidCallback)> entrees =
        <(IconData, String, Color, Color, VoidCallback)>[
          (
            Icons.description_outlined,
            'Mes annonces',
            AppColors.bleuNuit,
            AppColors.bleuBrumeVoile,
            () => ouvrir<void>(context, const MesAnnoncesScreen()),
          ),
          (
            Icons.favorite_outline_rounded,
            'Mes favoris',
            AppColors.danger,
            AppColors.orangeVoile,
            () => EtatApp.instance.onglet.value = Onglet.favoris,
          ),
          (
            Icons.assignment_outlined,
            'Mes candidatures',
            AppColors.sarcelleProfond,
            AppColors.sarcelleVoile,
            () => ouvrir<void>(
              context,
              const CandidaturesScreen(ongletInitial: 1),
            ),
          ),
          (
            Icons.home_work_outlined,
            'Ma cohabitation',
            AppColors.sarcelleProfond,
            AppColors.sarcelleVoile,
            () => ouvrir<void>(context, const CohabitationScreen()),
          ),
          (
            Icons.star_outline_rounded,
            'Avis reçus',
            AppColors.or,
            AppColors.jauneVoile,
            () => ouvrir<void>(context, const AvisScreen()),
          ),
          (
            Icons.notifications_none_rounded,
            'Notifications',
            AppColors.bleuNuit,
            AppColors.bleuBrumeVoile,
            () => ouvrir<void>(context, const NotificationsScreen()),
          ),
          (
            Icons.help_outline_rounded,
            'Aide et sécurité',
            AppColors.texteDoux,
            AppColors.fondRetrait,
            () => ouvrir<void>(context, const AideScreen()),
          ),
          (
            Icons.admin_panel_settings_outlined,
            'Modération',
            AppColors.texteDoux,
            AppColors.fondRetrait,
            () => ouvrir<void>(context, const AdministrationScreen()),
          ),
        ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SurfacePremium(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: <Widget>[
              for (int i = 0; i < entrees.length; i++) ...<Widget>[
                InkWell(
                  onTap: entrees[i].$5,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Row(
                      children: <Widget>[
                        PastilleIcone(
                          icone: entrees[i].$1,
                          couleur: entrees[i].$3,
                          fond: entrees[i].$4,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            entrees[i].$2,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.texte,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.texteEstompe,
                        ),
                      ],
                    ),
                  ),
                ),
                if (i != entrees.length - 1)
                  const Divider(indent: 66, endIndent: 14),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        TextButton.icon(
          onPressed: () => _deconnecter(context),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.danger,
            minimumSize: const Size.fromHeight(52),
          ),
          icon: const Icon(Icons.logout_rounded, size: 18),
          label: const Text('Se déconnecter'),
        ),
      ],
    );
  }
}
