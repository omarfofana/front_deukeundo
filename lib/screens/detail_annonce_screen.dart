import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../compte.dart';
import '../data/donnees_demo.dart';
import '../data/etat_app.dart';
import '../navigation.dart';
import '../theme/app_colors.dart';
import '../widgets/avatar_utilisateur.dart';
import '../widgets/etoiles_note.dart';
import '../widgets/format.dart';
import '../widgets/photo_placeholder.dart';
import '../widgets/surface_premium.dart';
import '../widgets/titre_section.dart';
import 'avis_screen.dart';
import 'conversation_screen.dart';
import 'postuler_screen.dart';
import 'signalement_screen.dart';

/// Détail d'une annonce : photos, coût, logement, règles de vie, annonceur.
class DetailAnnonceScreen extends StatelessWidget {
  const DetailAnnonceScreen({super.key, this.annonce});

  /// Annonce affichée ; la première annonce de démonstration par défaut.
  final AnnonceDemo? annonce;

  AnnonceDemo get _annonce => annonce ?? DonneesDemo.annonces.first;

  Future<void> _ecrire(BuildContext context) async {
    if (!await exigerCompte(context)) return;
    if (!context.mounted) return;
    final ConversationDemo c = EtatApp.instance.conversationPour(_annonce);
    await ouvrir<void>(context, ConversationScreen(conversation: c));
  }

  Future<void> _postuler(BuildContext context) async {
    if (!await exigerCompte(context)) return;
    if (!context.mounted) return;
    if (EtatApp.instance.aPostule(_annonce)) {
      afficherMessage(context, 'Vous avez déjà postulé à cette annonce.');
      return;
    }
    await ouvrir<void>(context, PostulerScreen(annonce: _annonce));
  }

  Future<void> _partager(BuildContext context) async {
    await Clipboard.setData(
      ClipboardData(
        text:
            '${_annonce.titre} — ${_annonce.quartier}, ${_annonce.ville} · '
            '${formatFcfa(_annonce.coutTotal)} / mois (Deukendo)',
      ),
    );
    if (context.mounted) {
      afficherMessage(context, 'Annonce copiée, prête à être partagée');
    }
  }

  void _signaler(BuildContext context) {
    ouvrir<void>(
      context,
      SignalementScreen(type: 'Annonce', cible: _annonce.libelleCourt),
      plein: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: EtatApp.instance,
      builder: (BuildContext context, _) => _page(context),
    );
  }

  Widget _page(BuildContext context) {
    final TextTheme textes = Theme.of(context).textTheme;
    final bool favori = EtatApp.instance.estFavori(_annonce);
    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            backgroundColor: AppColors.fond,
            leadingWidth: 64,
            leading: Center(
              child: BoutonRond(
                icone: Icons.arrow_back_ios_new_rounded,
                semantique: 'Retour',
                onTap: () => Navigator.of(context).maybePop(),
              ),
            ),
            actions: <Widget>[
              Center(
                child: BoutonRond(
                  icone: Icons.ios_share_rounded,
                  semantique: 'Partager',
                  onTap: () => _partager(context),
                ),
              ),
              const SizedBox(width: 10),
              Center(
                child: BoutonRond(
                  icone: favori
                      ? Icons.favorite_rounded
                      : Icons.favorite_outline_rounded,
                  couleurIcone: favori ? AppColors.danger : AppColors.texte,
                  semantique: favori
                      ? 'Retirer des favoris'
                      : 'Ajouter aux favoris',
                  onTap: () => EtatApp.instance.basculerFavori(_annonce),
                ),
              ),
              const SizedBox(width: 16),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  PhotoPlaceholder(
                    hauteur: 320,
                    rayon: 0,
                    icone: Icons.photo_library_outlined,
                    teinte: _annonce.titre.length,
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(gradient: AppColors.voilePhoto),
                  ),
                  Positioned(
                    right: 20,
                    bottom: 36,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.encre.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.photo_outlined,
                            size: 14,
                            color: Colors.white,
                          ),
                          SizedBox(width: 6),
                          Text(
                            '1 / 5',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              transform: Matrix4.translationValues(0, -20, 0),
              decoration: const BoxDecoration(
                color: AppColors.fond,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 26, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      _etiquette(
                        _annonce.type.toUpperCase(),
                        AppColors.fondRetrait,
                        AppColors.texteDoux,
                      ),
                      const SizedBox(width: 8),
                      _etiquette(
                        'VÉRIFIÉE',
                        AppColors.jauneVoile,
                        AppColors.or,
                        icone: Icons.verified_rounded,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(_annonce.titre, style: textes.headlineSmall),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      const Icon(
                        Icons.place_outlined,
                        size: 16,
                        color: AppColors.texteDoux,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${_annonce.quartier}, ${_annonce.ville}',
                          style: textes.bodyMedium,
                        ),
                      ),
                      const Icon(
                        Icons.star_rounded,
                        size: 17,
                        color: AppColors.jaune,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        _annonce.nombreAvis == 0
                            ? 'Nouvelle annonce'
                            : '${_annonce.note.toStringAsFixed(1)} '
                                  '· ${_annonce.nombreAvis} avis',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.texte,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  _caracteristiques(),
                  const SizedBox(height: 22),
                  _blocCout(context),
                  const SizedBox(height: 30),
                  const TitreSection(titre: 'Description'),
                  const SizedBox(height: 10),
                  Text(
                    '${_annonce.titre} à ${_annonce.quartier}, dans un '
                    '${_annonce.type.toLowerCase()} de ${_annonce.chambres} '
                    'chambres, calme et bien desservi. Salon et cuisine '
                    'communs, eau et électricité stables, Wi-Fi inclus. '
                    'Disponible ${_annonce.disponibleLe == 'Immédiatement' ? 'immédiatement' : 'dès le ${_annonce.disponibleLe}'}.',
                    style: textes.bodyMedium,
                  ),
                  const SizedBox(height: 30),
                  const TitreSection(
                    titre: 'Règles de vie',
                    sousTitre: 'À accepter avant de postuler',
                  ),
                  const SizedBox(height: 14),
                  SurfacePremium(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                    child: Column(
                      children: <Widget>[
                        for (
                          int i = 0;
                          i < EtatApp.instance.regles.length;
                          i++
                        ) ...<Widget>[
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Container(
                                  width: 22,
                                  height: 22,
                                  decoration: const BoxDecoration(
                                    color: AppColors.sarcelleVoile,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check_rounded,
                                    size: 14,
                                    color: AppColors.sarcelleProfond,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    EtatApp.instance.regles[i].titre,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: AppColors.texte,
                                      height: 1.45,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (i != EtatApp.instance.regles.length - 1)
                            const Divider(),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  const TitreSection(titre: 'L’annonceur'),
                  const SizedBox(height: 14),
                  _annonceur(context),
                  const SizedBox(height: 22),
                  GestureDetector(
                    onTap: () => _signaler(context),
                    child: _avertissement(context),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _barreAction(context),
    );
  }

  Widget _etiquette(
    String texte,
    Color fond,
    Color couleur, {
    IconData? icone,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: fond,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icone != null) ...<Widget>[
            Icon(icone, size: 12, color: couleur),
            const SizedBox(width: 4),
          ],
          Text(
            texte,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: couleur,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _blocCout(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.degradeNuit,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppOmbres.elevee,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'COÛT MENSUEL TOTAL',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              color: AppColors.bleuBrume.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            formatFcfa(_annonce.coutTotal),
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -1.2,
            ),
          ),
          const SizedBox(height: 16),
          Container(height: 0.8, color: Colors.white.withValues(alpha: 0.12)),
          const SizedBox(height: 14),
          _ligneCout('Loyer', formatFcfa(_annonce.prix)),
          const SizedBox(height: 8),
          _ligneCout(
            'Charges (eau, électricité, Wi-Fi)',
            formatFcfa(_annonce.charges),
          ),
        ],
      ),
    );
  }

  Widget _ligneCout(String libelle, String valeur) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            libelle,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.bleuBrume.withValues(alpha: 0.85),
            ),
          ),
        ),
        Text(
          valeur,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _caracteristiques() {
    final List<(IconData, String, String)> items = <(IconData, String, String)>[
      (Icons.bed_outlined, '${_annonce.chambres}', 'chambres'),
      (Icons.group_outlined, '${_annonce.chambres - 1}', 'colocs'),
      (Icons.weekend_outlined, 'Oui', 'meublé'),
      (Icons.wifi_rounded, 'Fibre', 'Wi-Fi'),
    ];
    return Row(
      children: <Widget>[
        for (int i = 0; i < items.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.bordure, width: 0.8),
              ),
              child: Column(
                children: <Widget>[
                  Icon(items[i].$1, size: 20, color: AppColors.sarcelle),
                  const SizedBox(height: 8),
                  Text(
                    items[i].$2,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.texte,
                    ),
                  ),
                  Text(
                    items[i].$3,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.texteEstompe,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _annonceur(BuildContext context) {
    return GestureDetector(
      onTap: () => ouvrir<void>(context, AvisScreen(nom: _annonce.auteur)),
      child: _carteAnnonceur(context),
    );
  }

  Widget _carteAnnonceur(BuildContext context) {
    return SurfacePremium(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: <Widget>[
          AvatarUtilisateur(nom: _annonce.auteur, taille: 52, verifie: true),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  _annonce.auteur,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  'Propriétaire · membre depuis 2025',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 6),
                EtoilesNote(
                  note: _annonce.note,
                  taille: 13,
                  nombreAvis: _annonce.nombreAvis,
                ),
              ],
            ),
          ),
          BoutonRond(
            icone: Icons.chat_bubble_outline_rounded,
            taille: 40,
            fond: AppColors.fondRetrait,
            semantique: 'Écrire à l’annonceur',
            onTap: () => _ecrire(context),
          ),
        ],
      ),
    );
  }

  Widget _avertissement(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.fondRetrait,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(
            Icons.outlined_flag_rounded,
            size: 18,
            color: AppColors.texteDoux,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Une information vous semble fausse ? Signalez cette annonce, elle '
              'sera examinée par la modération.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.texteDoux),
            ),
          ),
        ],
      ),
    );
  }

  Widget _barreAction(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Color(0x140F2234),
            blurRadius: 30,
            offset: Offset(0, -8),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    formatFcfa(_annonce.coutTotal),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.texte,
                      letterSpacing: -0.6,
                    ),
                  ),
                  Text(
                    'par mois, tout compris',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: AppOmbres.bouton,
              ),
              child: FilledButton(
                onPressed: () => _postuler(context),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 56),
                  padding: const EdgeInsets.symmetric(horizontal: 26),
                ),
                child: Text(
                  EtatApp.instance.aPostule(_annonce)
                      ? 'Candidature envoyée'
                      : 'Postuler',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
