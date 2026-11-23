import 'package:material_ui/material_ui.dart';

import '../data/etat_app.dart';
import '../navigation.dart';
import '../theme/app_colors.dart';
import '../widgets/avatar_utilisateur.dart';
import '../widgets/badge_statut.dart';
import '../widgets/etat_vide.dart';
import '../widgets/titre_section.dart';

/// Console de modération de l'administrateur.
class AdministrationScreen extends StatefulWidget {
  const AdministrationScreen({super.key});

  @override
  State<AdministrationScreen> createState() => _AdministrationScreenState();
}

class _AdministrationScreenState extends State<AdministrationScreen> {
  /// Statut de chaque compte récent : Actif, Signalé ou Suspendu.
  final Map<String, String> _comptes = <String, String>{
    'Awa Diallo': 'Actif',
    'Cheikh Ba': 'Actif',
    'Ndèye Fall': 'Signalé',
  };

  static const Map<String, String> _roles = <String, String>{
    'Awa Diallo': 'Colocataire',
    'Cheikh Ba': 'Propriétaire',
    'Ndèye Fall': 'Colocataire',
  };

  void _traiter(SignalementEnAttente s, {required bool masquer}) {
    EtatApp.instance.traiterSignalement(s);
    afficherMessage(
      context,
      masquer ? '« ${s.cible} » a été masqué.' : 'Signalement ignoré',
    );
  }

  void _changerStatut(String nom, String statut) {
    setState(() => _comptes[nom] = statut);
    afficherMessage(context, '$nom : compte ${statut.toLowerCase()}');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: EtatApp.instance,
      builder: (BuildContext context, _) => _page(context),
    );
  }

  Widget _page(BuildContext context) {
    final List<SignalementEnAttente> signalements =
        EtatApp.instance.signalements;
    return Scaffold(
      appBar: AppBar(title: const Text('Administration')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: <Widget>[
          Row(
            children: <Widget>[
              _tuile(
                context,
                '${1244 + EtatApp.instance.annonces.length}',
                'Annonces',
                Icons.description_outlined,
              ),
              const SizedBox(width: 10),
              _tuile(
                context,
                '860',
                'Utilisateurs',
                Icons.people_outline_rounded,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              _tuile(
                context,
                '${signalements.length}',
                'Signalements',
                Icons.flag_outlined,
              ),
              const SizedBox(width: 10),
              _tuile(
                context,
                '14',
                'Avis à vérifier',
                Icons.star_outline_rounded,
              ),
            ],
          ),
          const SizedBox(height: 26),
          const TitreSection(titre: 'Signalements en attente'),
          const SizedBox(height: 12),
          if (signalements.isEmpty)
            const EtatVide(
              icone: Icons.verified_user_outlined,
              titre: 'Rien à modérer',
              message: 'Tous les signalements ont été traités.',
            ),
          for (final SignalementEnAttente s in signalements) ...<Widget>[
            _signalement(context, s),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 16),
          const TitreSection(titre: 'Derniers comptes créés'),
          const SizedBox(height: 12),
          for (final MapEntry<String, String> compte in _comptes.entries)
            _utilisateur(
              context,
              compte.key,
              _roles[compte.key] ?? 'Membre',
              compte.value,
            ),
        ],
      ),
    );
  }

  Widget _tuile(
    BuildContext context,
    String valeur,
    String libelle,
    IconData icone,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.bordure),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icone, size: 20, color: AppColors.sarcelle),
            const SizedBox(height: 12),
            Text(
              valeur,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.bleuNuit,
              ),
            ),
            Text(libelle, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  Widget _signalement(BuildContext context, SignalementEnAttente s) {
    final String type = s.type;
    final String cible = s.cible;
    final String motif = s.motif;
    final String quand = s.quand;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.bordure),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const BadgeStatut(texte: 'Signalé', ton: TonBadge.danger),
              const SizedBox(width: 8),
              Text(type, style: Theme.of(context).textTheme.bodySmall),
              const Spacer(),
              Text(quand, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 10),
          Text(cible, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(motif, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _traiter(s, masquer: false),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(40),
                  ),
                  child: const Text('Ignorer'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: () => _traiter(s, masquer: true),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(40),
                    backgroundColor: AppColors.danger,
                  ),
                  child: const Text('Masquer'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _utilisateur(
    BuildContext context,
    String nom,
    String role,
    String statut,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.bordure)),
      ),
      child: Row(
        children: <Widget>[
          AvatarUtilisateur(nom: nom, taille: 38),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(nom, style: Theme.of(context).textTheme.titleMedium),
                Text(role, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          BadgeStatut(
            texte: statut,
            ton: switch (statut) {
              'Actif' => TonBadge.succes,
              'Suspendu' => TonBadge.neutre,
              _ => TonBadge.danger,
            },
          ),
          PopupMenuButton<String>(
            tooltip: 'Gérer le compte',
            icon: const Icon(
              Icons.more_vert_rounded,
              size: 18,
              color: AppColors.texteEstompe,
            ),
            onSelected: (String v) => _changerStatut(nom, v),
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              if (statut != 'Actif')
                const PopupMenuItem<String>(
                  value: 'Actif',
                  child: Text('Réactiver'),
                ),
              if (statut != 'Suspendu')
                const PopupMenuItem<String>(
                  value: 'Suspendu',
                  child: Text('Suspendre'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
