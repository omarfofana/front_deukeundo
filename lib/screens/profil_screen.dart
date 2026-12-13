import 'package:material_ui/material_ui.dart';

import '../data/etat_app.dart';
import '../navigation.dart';
import '../theme/app_colors.dart';
import '../widgets/avatar_utilisateur.dart';
import '../widgets/en_tete.dart';
import '../widgets/verre.dart';
import '../widgets/etat_vide.dart';
import '../widgets/surface_premium.dart';
import 'administration_screen.dart';
import 'aide_screen.dart';
import 'avis_screen.dart';
import 'connexion_screen.dart';
import 'candidatures_screen.dart';
import 'cohabitation_screen.dart';
import 'inscription_screen.dart';
import 'mes_annonces_screen.dart';
import 'modifier_profil_screen.dart';
import 'notifications_screen.dart';

/// Mon profil, comme le prototype : identité, « Ma recherche », raccourcis
/// et déconnexion.
class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  Future<void> _deconnecter(BuildContext context) async {
    final bool ok = await confirmer(
      context,
      titre: 'Se déconnecter ?',
      message: 'Tu pourras te reconnecter à tout moment.',
      action: 'Se déconnecter',
    );
    if (!ok || !context.mounted) return;
    EtatApp.instance.deconnecter();
    remplacerTout(context, const ConnexionScreen());
  }

  Future<void> _verifierIdentite(BuildContext context) async {
    final bool ok = await confirmer(
      context,
      titre: 'Vérifier mon identité',
      message:
          'Photographie ta carte d’identité ou ton passeport. Les membres '
          'vérifiés reçoivent davantage de réponses.',
      action: 'Envoyer ma pièce',
    );
    if (!ok || !context.mounted) return;
    EtatApp.instance.verifierIdentite();
    afficherMessage(context, 'Identité vérifiée : ton profil est complet.');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: EtatApp.instance,
      builder: (BuildContext context, _) {
        final bool peutRevenir = Navigator.of(context).canPop();
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: EnTete(
            titre: 'Mon profil',
            retour: peutRevenir,
            actions: <Widget>[
              if (EtatApp.instance.connecte)
                Puce(
                  'Modifier',
                  onTap: () =>
                      ouvrir<void>(context, const ModifierProfilScreen()),
                ),
            ],
          ),
          body: EtatApp.instance.connecte ? _page(context) : _invite(context),
        );
      },
    );
  }

  Widget _invite(BuildContext context) {
    return ListeVerre(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
      children: <Widget>[
        const EtatVide(
          icone: Icons.person_outline_rounded,
          titre: 'Tu navigues en invité',
          message:
              'Crée un compte pour postuler, enregistrer tes favoris et '
              'échanger avec les annonceurs.',
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => ouvrir<void>(
            context,
            const InscriptionScreen(revenirApres: true),
          ),
          child: const Text('Créer un compte'),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: () =>
              ouvrir<void>(context, const ConnexionScreen(revenirApres: true)),
          child: const Text('J’ai déjà un compte'),
        ),
        const SizedBox(height: 10),
        TextButton(
          onPressed: () => ouvrir<void>(context, const AideScreen()),
          child: const Text('Aide et sécurité'),
        ),
      ],
    );
  }

  Widget _page(BuildContext context) {
    return ListeVerre(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      children: <Widget>[
        _identite(context),
        const SizedBox(height: 20),
        _recherche(context),
        const SizedBox(height: 20),
        _raccourcis(context),
        const SizedBox(height: 20),
        _menu(context),
        const SizedBox(height: 20),
        OutlinedButton(
          onPressed: () => _deconnecter(context),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.danger,
            textStyle: const TextStyle(
              fontFamily: 'Lexend',
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          child: const Text('Se déconnecter'),
        ),
      ],
    );
  }

  /// Portrait avec crayon orange, nom, métier et ville, puis l'état de la
  /// vérification d'identité.
  Widget _identite(BuildContext context) {
    final EtatApp etat = EtatApp.instance;
    final Profil profil = etat.profil!;
    final String detail = <String>[
      profil.role,
      if (profil.telephone.isNotEmpty) profil.telephone else profil.email,
    ].where((String s) => s.isNotEmpty).join(' · ');
    return SurfacePremium(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: <Widget>[
          Semantics(
            button: true,
            label: 'Modifier la photo de profil',
            child: GestureDetector(
              onTap: () => ouvrir<void>(context, const ModifierProfilScreen()),
              child: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: AppColors.fondRetrait,
                      shape: BoxShape.circle,
                    ),
                    child: AvatarUtilisateur(
                      nom: profil.nomComplet,
                      taille: 76,
                    ),
                  ),
                  Positioned(
                    right: -4,
                    bottom: -4,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppColors.orange,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.surface, width: 2),
                      ),
                      child: const Icon(
                        Icons.edit_rounded,
                        size: 15,
                        color: AppColors.bleuNuit,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Flexible(
                child: Text(
                  profil.nomComplet,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Lexend',
                    fontSize: 22,
                    height: 30 / 22,
                    fontWeight: FontWeight.w500,
                    color: AppColors.texte,
                  ),
                ),
              ),
              if (etat.identiteVerifiee) ...<Widget>[
                const SizedBox(width: 6),
                const Icon(
                  Icons.verified_rounded,
                  size: 20,
                  color: AppColors.bleuNuit,
                  semanticLabel: 'Profil vérifié',
                ),
              ],
            ],
          ),
          const SizedBox(height: 2),
          Text(
            detail,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: AppColors.texteDoux),
          ),
          const SizedBox(height: 12),
          if (etat.identiteVerifiee)
            const Puce(
              'Identité & dossier vérifiés',
              style: StylePuce.jaune,
              icone: Icons.verified_user_outlined,
            )
          else
            Puce(
              'Vérifier mon identité',
              style: StylePuce.douce,
              icone: Icons.shield_outlined,
              onTap: () => _verifierIdentite(context),
            ),
        ],
      ),
    );
  }

  /// « Je cherche » / « Je propose » et les critères du profil.
  Widget _recherche(BuildContext context) {
    final EtatApp etat = EtatApp.instance;
    final Profil profil = etat.profil!;
    final bool propose = profil.role == 'Propriétaire';
    final List<String> criteres = <String>[
      'Dakar',
      if (profil.nonFumeur) 'Non-fumeur',
      if (profil.animaux) 'Animaux acceptés',
      if (profil.visiteurs) 'Visiteurs bienvenus',
    ];
    return SurfacePremium(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text('Ma recherche', style: _titreCarte),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: BoutonSegment(
                  libelle: 'Je cherche',
                  selectionne: !propose,
                  onTap: () => etat.mettreAJourProfil(
                    profil.copyWith(role: 'Colocataire'),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: BoutonSegment(
                  libelle: 'Je propose',
                  selectionne: propose,
                  onTap: () => etat.mettreAJourProfil(
                    profil.copyWith(role: 'Propriétaire'),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final String c in criteres)
                Puce(c, style: StylePuce.douce, petite: true),
            ],
          ),
        ],
      ),
    );
  }

  /// Les trois raccourcis du prototype.
  Widget _raccourcis(BuildContext context) {
    final EtatApp etat = EtatApp.instance;
    return _Liste(
      entrees: <Widget>[
        _Entree(
          icone: Icons.home_work_outlined,
          libelle: 'Mes annonces publiées',
          onTap: () => ouvrir<void>(context, const MesAnnoncesScreen()),
        ),
        _Entree(
          icone: Icons.favorite_outline_rounded,
          libelle: 'Logements sauvegardés',
          valeur: '${etat.favoris.length}',
          onTap: () => EtatApp.instance.onglet.value = Onglet.favoris,
        ),
        _Entree(
          icone: Icons.notifications_none_rounded,
          libelle: 'Alertes nouvelles colocs',
          fin: Checkbox(
            value: etat.alertesColocs,
            onChanged: (bool? v) => etat.changerAlertesColocs(v ?? false),
          ),
          onTap: () => etat.changerAlertesColocs(!etat.alertesColocs),
        ),
      ],
    );
  }

  /// Le reste de l'espace personnel.
  Widget _menu(BuildContext context) {
    return _Liste(
      entrees: <Widget>[
        _Entree(
          icone: Icons.assignment_outlined,
          libelle: 'Mes candidatures',
          onTap: () => ouvrir<void>(context, const CandidaturesScreen()),
        ),
        _Entree(
          icone: Icons.meeting_room_outlined,
          libelle: 'Ma cohabitation',
          onTap: () => ouvrir<void>(context, const CohabitationScreen()),
        ),
        _Entree(
          icone: Icons.star_outline_rounded,
          libelle: 'Avis reçus',
          onTap: () => ouvrir<void>(context, const AvisScreen()),
        ),
        _Entree(
          icone: Icons.notifications_none_rounded,
          libelle: 'Notifications',
          onTap: () => ouvrir<void>(context, const NotificationsScreen()),
        ),
        _Entree(
          icone: Icons.help_outline_rounded,
          libelle: 'Aide et sécurité',
          onTap: () => ouvrir<void>(context, const AideScreen()),
        ),
        _Entree(
          icone: Icons.admin_panel_settings_outlined,
          libelle: 'Modération',
          onTap: () => ouvrir<void>(context, const AdministrationScreen()),
        ),
      ],
    );
  }
}

const TextStyle _titreCarte = TextStyle(
  fontFamily: 'Lexend',
  fontSize: 18,
  height: 24 / 18,
  fontWeight: FontWeight.w600,
  color: AppColors.texte,
);

/// Carte blanche de lignes séparées par un filet bleu pâle.
class _Liste extends StatelessWidget {
  const _Liste({required this.entrees});

  final List<Widget> entrees;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: Carte.fond(rayon: 16),
      foregroundDecoration: Carte.bord(rayon: 16),
      child: Column(
        children: <Widget>[
          for (int i = 0; i < entrees.length; i++) ...<Widget>[
            if (i > 0) const Filet(),
            entrees[i],
          ],
        ],
      ),
    );
  }
}

/// Ligne de menu : icône marine, libellé, puis valeur, case ou chevron.
class _Entree extends StatelessWidget {
  const _Entree({
    required this.icone,
    required this.libelle,
    required this.onTap,
    this.valeur,
    this.fin,
  });

  final IconData icone;
  final String libelle;
  final VoidCallback onTap;
  final String? valeur;
  final Widget? fin;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 16,
            vertical: fin == null ? 16 : 6,
          ),
          child: Row(
            children: <Widget>[
              Icon(icone, size: 22, color: AppColors.bleuNuit),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  libelle,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 24 / 16,
                    color: AppColors.texte,
                  ),
                ),
              ),
              if (fin != null)
                fin!
              else if (valeur != null)
                Text(
                  valeur!,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.texteDoux,
                  ),
                )
              else
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: AppColors.texteDoux,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
