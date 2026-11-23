import 'package:material_ui/material_ui.dart';

import '../data/donnees_demo.dart';
import '../data/etat_app.dart';
import '../navigation.dart';
import '../theme/app_colors.dart';
import '../widgets/avatar_utilisateur.dart';
import '../widgets/carte_annonce.dart';
import '../widgets/etat_vide.dart';
import '../widgets/photo_placeholder.dart';
import '../widgets/titre_section.dart';
import 'detail_annonce_screen.dart';
import 'notifications_screen.dart';

/// Page d'accueil : recherche rapide, quartiers populaires et annonces.
class AccueilScreen extends StatefulWidget {
  const AccueilScreen({super.key});

  @override
  State<AccueilScreen> createState() => _AccueilScreenState();
}

class _AccueilScreenState extends State<AccueilScreen> {
  static const List<(IconData, String)> _listeFiltres = <(IconData, String)>[
    (Icons.auto_awesome_rounded, 'Tout'),
    (Icons.bed_outlined, 'Chambre'),
    (Icons.apartment_rounded, 'Appartement'),
    (Icons.school_outlined, 'Étudiants'),
    (Icons.weekend_outlined, 'Meublé'),
  ];

  int _filtre = 0;

  bool _correspond(AnnonceDemo a) {
    final String titre = a.titre.toLowerCase();
    return switch (_filtre) {
      1 => titre.contains('chambre'),
      2 => a.type == 'Appartement',
      3 => titre.contains('étudiant') || titre.contains('université'),
      4 => titre.contains('meublé'),
      _ => true,
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: EtatApp.instance,
      builder: (BuildContext context, _) => _page(context),
    );
  }

  Widget _page(BuildContext context) {
    final EtatApp etat = EtatApp.instance;
    final List<AnnonceDemo> annonces = etat.annonces
        .where(_correspond)
        .toList();
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 40),
          children: <Widget>[
            _enTete(context),
            const SizedBox(height: 22),
            _recherche(),
            const SizedBox(height: 18),
            _filtres(),
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TitreSection(
                surtitre: 'À la une',
                titre: 'Quartiers recherchés',
                action: 'Tout voir',
                onAction: () => etat.ouvrirRecherche(),
              ),
            ),
            const SizedBox(height: 14),
            _quartiers(),
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  TitreSection(
                    surtitre: 'Mis à jour aujourd’hui',
                    titre: 'Annonces récentes',
                    action: 'Tout voir',
                    onAction: () => etat.ouvrirRecherche(),
                  ),
                  const SizedBox(height: 14),
                  if (annonces.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 18),
                      child: EtatVide(
                        icone: Icons.search_off_rounded,
                        titre: 'Aucune annonce',
                        message: 'Aucune annonce ne correspond à ce filtre.',
                      ),
                    ),
                  for (final AnnonceDemo annonce in annonces) ...<Widget>[
                    CarteAnnonce(
                      annonce: annonce,
                      onTap: () => ouvrir<void>(
                        context,
                        DetailAnnonceScreen(annonce: annonce),
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],
                  const SizedBox(height: 8),
                  _blocConfiance(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _enTete(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Row(
        children: <Widget>[
          GestureDetector(
            onTap: () => EtatApp.instance.onglet.value = Onglet.profil,
            child: AvatarUtilisateur(
              nom: EtatApp.instance.nomAffiche,
              taille: 46,
              anneau: true,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  EtatApp.instance.connecte
                      ? 'Bonjour ${EtatApp.instance.prenomAffiche}'
                      : 'Bienvenue',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.texteEstompe,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                const Row(
                  children: <Widget>[
                    Icon(
                      Icons.place_rounded,
                      size: 16,
                      color: AppColors.sarcelle,
                    ),
                    SizedBox(width: 3),
                    Text(
                      'Dakar, Sénégal',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.texte,
                        letterSpacing: -0.4,
                      ),
                    ),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: AppColors.texte,
                    ),
                  ],
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => ouvrir<void>(context, const NotificationsScreen()),
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.bordure),
                    boxShadow: AppOmbres.douce,
                  ),
                  child: const Icon(
                    Icons.notifications_none_rounded,
                    color: AppColors.texte,
                    size: 22,
                  ),
                ),
                Positioned(
                  top: 11,
                  right: 12,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: AppColors.orange,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.surface, width: 1.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _recherche() {
    final EtatApp etat = EtatApp.instance;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'Trouvez votre\nprochain chez-vous.',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: AppColors.texte,
              letterSpacing: -1.2,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: <Widget>[
              Expanded(
                child: GestureDetector(
                  onTap: () => etat.ouvrirRecherche(),
                  child: Container(
                    height: 56,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.bordure),
                      boxShadow: AppOmbres.douce,
                    ),
                    child: const Row(
                      children: <Widget>[
                        Icon(
                          Icons.search_rounded,
                          color: AppColors.texte,
                          size: 22,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Quartier, ville ou budget…',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.texteEstompe,
                              fontSize: 14.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: () => etat.ouvrirRecherche(),
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: AppColors.degradeNuit,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: AppOmbres.bouton,
                  ),
                  child: const Icon(
                    Icons.tune_rounded,
                    color: AppColors.creme,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _filtres() {
    const List<(IconData, String)> filtres = _listeFiltres;
    return SizedBox(
      height: 42,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: filtres.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int i) {
          final bool actif = i == _filtre;
          final (IconData icone, String libelle) = filtres[i];
          return GestureDetector(
            onTap: () => setState(() => _filtre = i),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: actif ? AppColors.bleuNuit : AppColors.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: actif ? AppColors.bleuNuit : AppColors.bordure,
                ),
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    icone,
                    size: 16,
                    color: actif ? AppColors.jaune : AppColors.texteDoux,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    libelle,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: actif ? AppColors.creme : AppColors.texte,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _quartiers() {
    const List<(String, String)> quartiers = <(String, String)>[
      ('Sacré-Cœur', '184 annonces'),
      ('Point E', '126 annonces'),
      ('Mermoz', '98 annonces'),
      ('Ouakam', '71 annonces'),
    ];
    return SizedBox(
      height: 168,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: quartiers.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (BuildContext context, int index) {
          final (String nom, String compte) = quartiers[index];
          return GestureDetector(
            onTap: () => EtatApp.instance.ouvrirRecherche(requete: nom),
            child: SizedBox(
              width: 136,
              child: Stack(
                children: <Widget>[
                  PhotoPlaceholder(
                    hauteur: 168,
                    rayon: 22,
                    teinte: index,
                    icone: Icons.location_city_rounded,
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        gradient: AppColors.voilePhoto,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 14,
                    right: 14,
                    bottom: 14,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          nom,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          compte,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _blocConfiance(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.degradeNuit,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppOmbres.elevee,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.jaune.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.verified_user_outlined,
              color: AppColors.jaune,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Louez en confiance',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Ne versez jamais d’argent avant la visite. Signalez toute '
                  'annonce suspecte depuis la conversation.',
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.5,
                    color: AppColors.bleuBrume.withValues(alpha: 0.9),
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
