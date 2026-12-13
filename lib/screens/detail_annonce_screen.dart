import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../compte.dart';
import '../data/donnees_demo.dart';
import '../data/etat_app.dart';
import '../navigation.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/animations.dart';
import '../widgets/avatar_utilisateur.dart';
import '../widgets/en_tete.dart';
import '../widgets/verre.dart';
import '../widgets/etoiles_note.dart';
import '../widgets/format.dart';
import '../widgets/photo_placeholder.dart';
import '../widgets/surface_premium.dart';
import 'avis_screen.dart';
import 'conversation_screen.dart';
import 'postuler_screen.dart';
import 'signalement_screen.dart';

/// Détail d'un logement, comme le prototype : photos, compatibilité et
/// repères, description et équipements, colocataires, puis règles de vie,
/// annonceur et candidature. Barre du bas : prix et « Contacter ».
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
      afficherMessage(context, 'Tu as déjà postulé à cette annonce.');
      return;
    }
    await ouvrir<void>(context, PostulerScreen(annonce: _annonce));
  }

  Future<void> _partager(BuildContext context) async {
    await Clipboard.setData(
      ClipboardData(
        text:
            '${_annonce.titreCarte}, ${_annonce.ville} · '
            '${formatFcfa(_annonce.prix)} / mois (Deukeundo)',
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
    final bool favori = EtatApp.instance.estFavori(_annonce);
    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: EnTete(
        titre: 'Détails du logement',
        retour: true,
        actions: <Widget>[
          BoutonRond(
            icone: Icons.share_outlined,
            semantique: 'Partager l’annonce',
            onTap: () => _partager(context),
          ),
          BoutonRond(
            icone: favori
                ? Icons.favorite_rounded
                : Icons.favorite_outline_rounded,
            couleurIcone: favori ? AppColors.danger : AppColors.texte,
            semantique: favori ? 'Retirer des favoris' : 'Ajouter aux favoris',
            onTap: () => EtatApp.instance.basculerFavori(_annonce),
          ),
        ],
      ),
      body: ListeVerre(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: <Widget>[
          _photos(),
          const SizedBox(height: 20),
          _resume(),
          const SizedBox(height: 20),
          _aPropos(),
          if (_annonce.colocataires.isNotEmpty) ...<Widget>[
            const SizedBox(height: 20),
            _colocataires(),
          ],
          const SizedBox(height: 20),
          _regles(),
          const SizedBox(height: 20),
          _annonceur(context),
          const SizedBox(height: 20),
          _candidature(context),
          const SizedBox(height: 4),
          Center(
            child: TextButton.icon(
              onPressed: () => _signaler(context),
              style: TextButton.styleFrom(foregroundColor: AppColors.texteDoux),
              icon: const Icon(Icons.outlined_flag_rounded, size: 18),
              label: const Text('Signaler cette annonce'),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _barreAction(context),
    );
  }

  Widget _photos() =>
      _Galerie(annonce: _annonce, teinte: _annonce.titre.length);

  Widget _resume() {
    final String dispo = _annonce.disponibleLe == 'Immédiatement'
        ? 'Libre'
        : _annonce.disponibleLe;
    return SurfacePremium(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              if (_annonce.compatibilite > 0)
                BadgeCompatibilite(_annonce.compatibilite)
              else
                const Puce('Vérifiée', style: StylePuce.douce),
              const Spacer(),
              if (_annonce.publieIlYa.isNotEmpty)
                Text(
                  'Publié il y a ${_annonce.publieIlYa}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.texteDoux,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(_annonce.titreCarte, style: _titreCarte),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(
                  Icons.location_on_outlined,
                  size: 18,
                  color: AppColors.texteDoux,
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  _annonce.adresse.isNotEmpty
                      ? _annonce.adresse
                      : '${_annonce.quartier}, ${_annonce.ville}',
                  style: _texteDoux,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Filet(),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: _repere(
                  'Chambre',
                  _annonce.surface > 0
                      ? '${_annonce.surface} m²'
                      : '${_annonce.chambres} ch.',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _repere(
                  'Coloc',
                  '${_annonce.colocataires.length + 1} pers.',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(child: _repere('Dispo', dispo)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _repere(String libelle, String valeur) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.fondRetrait,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            libelle,
            style: const TextStyle(fontSize: 13, color: AppColors.texteDoux),
          ),
          const SizedBox(height: 2),
          Text(
            valeur,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Lexend',
              fontSize: 17,
              height: 24 / 17,
              fontWeight: FontWeight.w600,
              color: AppColors.texte,
            ),
          ),
        ],
      ),
    );
  }

  static IconData _iconeEquipement(String e) {
    final String t = e.toLowerCase();
    if (t.contains('wi-fi') || t.contains('fibre')) return Icons.wifi_rounded;
    if (t.contains('linge')) return Icons.local_laundry_service_outlined;
    if (t.contains('balcon')) return Icons.balcony_outlined;
    if (t.contains('fumeur')) return Icons.smoke_free_rounded;
    if (t.contains('bureau')) return Icons.desk_outlined;
    if (t.contains('gardien')) return Icons.security_outlined;
    if (t.contains('clim')) return Icons.ac_unit_rounded;
    if (t.contains('eau')) return Icons.shower_outlined;
    if (t.contains('jardin')) return Icons.yard_outlined;
    if (t.contains('parking')) return Icons.local_parking_rounded;
    return Icons.check_rounded;
  }

  Widget _aPropos() {
    return SurfacePremium(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('À propos du logement', style: _titreSection),
          const SizedBox(height: 12),
          Text(
            _annonce.description.isNotEmpty
                ? _annonce.description
                : _annonce.titre,
            style: const TextStyle(
              fontSize: 16,
              height: 24 / 16,
              color: AppColors.texte,
            ),
          ),
          if (_annonce.equipements.isNotEmpty) ...<Widget>[
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final String e in _annonce.equipements)
                  Puce(e, style: StylePuce.douce, icone: _iconeEquipement(e)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _colocataires() {
    final List<ColocataireDemo> colocs = _annonce.colocataires;
    return SurfacePremium(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              const Expanded(
                child: Text('Les colocataires', style: _titreSection),
              ),
              Text(
                colocs.length == 1
                    ? '1 déjà sur place'
                    : '${colocs.length} déjà sur place',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.texteDoux,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < colocs.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.fondRetrait,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                    ),
                    child: AvatarUtilisateur(nom: colocs[i].prenom, taille: 44),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          '${colocs[i].prenom}, ${colocs[i].age} ans',
                          style: _titreCarteMoyen,
                        ),
                        Text(colocs[i].detail, style: _texteDoux),
                      ],
                    ),
                  ),
                  if (colocs[i].verifie)
                    const Icon(
                      Icons.verified_rounded,
                      size: 20,
                      color: AppColors.bleuNuit,
                      semanticLabel: 'Profil vérifié',
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _regles() {
    final List<RegleDeVie> regles = EtatApp.instance.regles;
    return SurfacePremium(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('Règles de vie', style: _titreSection),
          const SizedBox(height: 12),
          for (final RegleDeVie regle in regles)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 20,
                    color: AppColors.bleuNuit,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      regle.titre,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 20 / 14,
                        color: AppColors.texte,
                      ),
                    ),
                  ),
                  if (regle.obligatoire)
                    const Padding(
                      padding: EdgeInsets.only(left: 8),
                      child: Puce(
                        'Obligatoire',
                        style: StylePuce.douce,
                        petite: true,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _annonceur(BuildContext context) {
    return SurfacePremium(
      child: Row(
        children: <Widget>[
          AvatarUtilisateur(nom: _annonce.auteur, taille: 48, verifie: true),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(_annonce.auteur, style: _titreCarteMoyen),
                const SizedBox(height: 2),
                if (_annonce.nombreAvis > 0)
                  GestureDetector(
                    onTap: () =>
                        ouvrir<void>(context, AvisScreen(nom: _annonce.auteur)),
                    child: EtoilesNote(
                      note: _annonce.note,
                      taille: 14,
                      nombreAvis: _annonce.nombreAvis,
                    ),
                  )
                else
                  const Text('Nouvel annonceur', style: _texteDoux),
              ],
            ),
          ),
          BoutonRond(
            icone: Icons.chat_bubble_outline_rounded,
            semantique: 'Écrire à l’annonceur',
            onTap: () => _ecrire(context),
          ),
        ],
      ),
    );
  }

  Widget _candidature(BuildContext context) {
    final bool envoye = EtatApp.instance.aPostule(_annonce);
    return OutlinedButton.icon(
      onPressed: () => _postuler(context),
      icon: Icon(
        envoye ? Icons.check_rounded : Icons.assignment_outlined,
        size: 20,
      ),
      label: Text(envoye ? 'Candidature envoyée' : 'Postuler'),
    );
  }

  Widget _barreAction(BuildContext context) {
    // Barre d'action flottante en verre liquide.
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
        child: Verre(
          forme: RoundedSuperellipseBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          padding: const EdgeInsets.fromLTRB(18, 10, 10, 10),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '${formatFcfa(_annonce.prix)}/mois',
                      style: const TextStyle(
                        fontFamily: 'Lexend',
                        fontSize: 20,
                        height: 28 / 20,
                        fontWeight: FontWeight.w500,
                        color: AppColors.texte,
                      ),
                    ),
                    Text(
                      _annonce.charges > 0
                          ? '+ ${formatFcfa(_annonce.charges)} de charges'
                          : 'Charges incluses',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.texteDoux,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: () => _ecrire(context),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  textStyle: const TextStyle(
                    fontFamily: 'Lexend',
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: const Text('Contacter'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const TextStyle _titreCarte = TextStyle(
  fontFamily: 'Lexend',
  fontSize: 22,
  height: 30 / 22,
  fontWeight: FontWeight.w500,
  color: AppColors.texte,
);

const TextStyle _titreSection = _titreCarte;

const TextStyle _titreCarteMoyen = TextStyle(
  fontFamily: 'Lexend',
  fontSize: 17,
  height: 24 / 17,
  fontWeight: FontWeight.w600,
  color: AppColors.texte,
);

const TextStyle _texteDoux = TextStyle(
  fontSize: 14,
  height: 20 / 14,
  color: AppColors.texteDoux,
);

/// Galerie du détail : grande photo à faire glisser, compteur, vignettes
/// cliquables. Un appui sur la grande photo l'ouvre en plein écran.
class _Galerie extends StatefulWidget {
  const _Galerie({required this.annonce, required this.teinte});

  final AnnonceDemo annonce;
  final int teinte;

  @override
  State<_Galerie> createState() => _GalerieState();
}

class _GalerieState extends State<_Galerie> {
  static const int _vignettesMax = 4;

  final PageController _pages = PageController();
  int _courante = 0;

  /// Photos réelles, ou trois illustrations si l'annonce n'en a pas.
  List<String?> get _entrees => widget.annonce.photos.isEmpty
      ? const <String?>[null, null, null]
      : widget.annonce.photos;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _aller(int index) {
    _pages.animateToPage(
      index,
      duration: const Duration(milliseconds: 420),
      curve: ressort,
    );
  }

  void _pleinEcran() {
    if (widget.annonce.photos.isEmpty) return;
    Navigator.of(context).push<void>(
      PageRouteBuilder<void>(
        opaque: false,
        barrierColor: AppColors.noir,
        pageBuilder: (_, _, _) => _PhotosPleinEcran(
          photos: widget.annonce.photos,
          depart: _courante,
          onChange: _aller,
        ),
        transitionsBuilder: (_, Animation<double> a, _, Widget enfant) =>
            FadeTransition(opacity: a, child: enfant),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<String?> entrees = _entrees;
    final int n = entrees.length;
    return Column(
      children: <Widget>[
        SizedBox(
          height: 224,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: ShapeDecoration(shape: Carte.forme(rayon: 16)),
            child: ClipRSuperellipse(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  PageView.builder(
                    controller: _pages,
                    itemCount: n,
                    onPageChanged: (int i) => setState(() => _courante = i),
                    itemBuilder: (_, int i) => GestureDetector(
                      onTap: _pleinEcran,
                      child: PhotoPlaceholder(
                        hauteur: 224,
                        rayon: 0,
                        teinte: widget.teinte + i,
                        image: entrees[i],
                      ),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    bottom: 12,
                    child: Puce(
                      '${_courante + 1} / $n photo${n > 1 ? 's' : ''}',
                      style: StylePuce.active,
                    ),
                  ),
                  if (widget.annonce.photos.isNotEmpty)
                    const Positioned(
                      left: 12,
                      bottom: 12,
                      child: IgnorePointer(
                        child: Verre(
                          forme: CircleBorder(),
                          padding: EdgeInsets.all(7),
                          child: Icon(
                            Icons.open_in_full_rounded,
                            size: 16,
                            color: AppColors.texte,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (n > 1) ...<Widget>[
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              for (int i = 0; i < _vignettesMax; i++) ...<Widget>[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: i < n ? _vignette(entrees, i) : const SizedBox(),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }

  Widget _vignette(List<String?> entrees, int i) {
    final int n = entrees.length;
    final bool derniere = i == _vignettesMax - 1 && n > _vignettesMax;
    final bool active =
        i == _courante || (derniere && _courante >= _vignettesMax - 1);
    return Pression(
      echelle: 0.94,
      child: GestureDetector(
        onTap: () => _aller(i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          height: 64,
          foregroundDecoration: ShapeDecoration(
            shape: RoundedSuperellipseBorder(
              borderRadius: BorderRadius.circular(12),
              side: active
                  ? const BorderSide(color: AppColors.bleuNuit, width: 2)
                  : const BorderSide(color: AppColors.bordure),
            ),
          ),
          child: ClipRSuperellipse(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                PhotoPlaceholder(
                  hauteur: 64,
                  rayon: 0,
                  teinte: widget.teinte + i,
                  image: entrees[i],
                ),
                if (derniere)
                  ColoredBox(
                    color: AppColors.bleuNuit.withValues(alpha: 0.55),
                    child: Center(
                      child: Text(
                        '+${n - _vignettesMax + 1}',
                        style: Typo.bouton.copyWith(color: AppColors.blanc),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Visionneuse plein écran : glisser entre les photos, pincer pour zoomer.
class _PhotosPleinEcran extends StatefulWidget {
  const _PhotosPleinEcran({
    required this.photos,
    required this.depart,
    required this.onChange,
  });

  final List<String> photos;
  final int depart;

  /// Synchronise la galerie du détail avec la photo affichée.
  final ValueChanged<int> onChange;

  @override
  State<_PhotosPleinEcran> createState() => _PhotosPleinEcranState();
}

class _PhotosPleinEcranState extends State<_PhotosPleinEcran> {
  late final PageController _pages = PageController(initialPage: widget.depart);
  late int _courante = widget.depart;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int n = widget.photos.length;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Material(
        color: AppColors.noir,
        child: Stack(
          children: <Widget>[
            PageView.builder(
              controller: _pages,
              itemCount: n,
              onPageChanged: (int i) {
                setState(() => _courante = i);
                widget.onChange(i);
              },
              itemBuilder: (_, int i) => InteractiveViewer(
                maxScale: 4,
                child: Center(
                  child: Image.asset(widget.photos[i], fit: BoxFit.contain),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: <Widget>[
                    BoutonRond(
                      icone: Icons.close_rounded,
                      semantique: 'Fermer',
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const Spacer(),
                    Puce('${_courante + 1} / $n', style: StylePuce.claire),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
