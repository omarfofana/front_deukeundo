import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../data/donnees_demo.dart';
import '../data/etat_app.dart';
import '../navigation.dart';
import '../theme/app_colors.dart';
import '../widgets/champ_texte.dart';
import '../widgets/en_tete.dart';
import '../widgets/verre.dart';
import '../widgets/format.dart';
import '../widgets/photo_placeholder.dart';
import 'regles_de_vie_screen.dart';

/// Publication d'une annonce, étape 1 sur 2 : le logement (type, quartier,
/// loyer, surface, photos et ambiance). L'étape 2 fixe les règles de vie.
class PublierAnnonceScreen extends StatefulWidget {
  const PublierAnnonceScreen({super.key, this.existante});

  /// Annonce à modifier ; `null` pour une nouvelle annonce.
  final MonAnnonce? existante;

  @override
  State<PublierAnnonceScreen> createState() => _PublierAnnonceScreenState();
}

/// Type de bien proposé, comme dans le prototype.
enum _TypeBien {
  chambre('Chambre', 'Appartement', 'Chambre en colocation'),
  studio('Studio', 'Studio', 'Studio'),
  appart('Appart', 'Appartement', 'Appartement en colocation');

  const _TypeBien(this.libelle, this.type, this.titre);

  final String libelle;

  /// Valeur enregistrée dans [AnnonceDemo.type].
  final String type;

  /// Titre donné à l'annonce.
  final String titre;
}

class _PublierAnnonceScreenState extends State<PublierAnnonceScreen> {
  static const int _maxPhotos = 6;

  static const List<String> _ambiances = <String>[
    'Calme en semaine',
    'Non-fumeur',
    'Télétravail OK',
    'Animaux acceptés',
  ];

  static const List<String> _listeEquipements = <String>[
    'Meublé',
    'Wi-Fi',
    'Climatisation',
    'Cuisine équipée',
    'Parking',
    'Gardien',
  ];

  final TextEditingController _lieu = TextEditingController();
  final TextEditingController _loyer = TextEditingController();
  final TextEditingController _surface = TextEditingController();
  final TextEditingController _charges = TextEditingController();
  final TextEditingController _chambres = TextEditingController();
  final TextEditingController _description = TextEditingController();

  _TypeBien _typeBien = _TypeBien.chambre;
  bool _chargesIncluses = true;
  DateTime? _disponible;

  /// Photos choisies (simulées : tirées de la photothèque de démo, en
  /// attendant le sélecteur d'images et le stockage).
  final List<String> _photos = <String>[PhotosDemo.toutes.first];
  final Set<String> _ambianceChoisie = <String>{
    'Calme en semaine',
    'Non-fumeur',
  };
  final Set<String> _equipementsChoisis = <String>{'Meublé', 'Wi-Fi'};
  final Map<String, String> _erreurs = <String, String>{};

  bool get _modification => widget.existante != null;

  @override
  void initState() {
    super.initState();
    final AnnonceDemo? a = widget.existante?.annonce;
    if (a == null) return;
    _lieu.text = '${a.quartier}, ${a.ville}';
    _loyer.text = '${a.prix}';
    if (a.surface > 0) _surface.text = '${a.surface}';
    _chambres.text = '${a.chambres}';
    _description.text = a.description;
    _chargesIncluses = a.charges == 0;
    if (a.charges > 0) _charges.text = '${a.charges}';
    _typeBien = switch (a.typeCourt) {
      'Chambre' => _TypeBien.chambre,
      'Studio' => _TypeBien.studio,
      _ => _TypeBien.appart,
    };
    _photos
      ..clear()
      ..addAll(a.photos.isNotEmpty ? a.photos : PhotosDemo.toutes.take(3));
    _ambianceChoisie
      ..clear()
      ..addAll(a.equipements.where(_ambiances.contains));
    _equipementsChoisis
      ..clear()
      ..addAll(a.equipements.where(_listeEquipements.contains));
    if (a.meuble) _equipementsChoisis.add('Meublé');
  }

  @override
  void dispose() {
    for (final TextEditingController c in <TextEditingController>[
      _lieu,
      _loyer,
      _surface,
      _charges,
      _chambres,
      _description,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  int? _entier(TextEditingController c) =>
      int.tryParse(c.text.replaceAll(RegExp(r'[^0-9]'), ''));

  /// « Sacré-Cœur 3, Dakar » → (« Sacré-Cœur 3 », « Dakar »).
  (String, String) get _quartierVille {
    final List<String> parties = _lieu.text
        .split(',')
        .map((String p) => p.trim())
        .where((String p) => p.isNotEmpty)
        .toList();
    if (parties.isEmpty) return ('', 'Dakar');
    if (parties.length == 1) return (parties.first, 'Dakar');
    return (parties.sublist(0, parties.length - 1).join(', '), parties.last);
  }

  /// Construit l'annonce à partir du formulaire, ou `null` si incomplet.
  AnnonceDemo? _construire({bool strict = true}) {
    final (String quartier, String ville) = _quartierVille;
    final Map<String, String> erreurs = <String, String>{
      if (quartier.isEmpty) 'lieu': 'Indique le quartier.',
      if ((_entier(_loyer) ?? 0) < 1000) 'loyer': 'Indique le loyer.',
    };
    if (strict) {
      setState(() {
        _erreurs
          ..clear()
          ..addAll(erreurs);
      });
      if (erreurs.isNotEmpty) {
        afficherMessage(context, 'Complète les champs signalés.');
        return null;
      }
    }
    final AnnonceDemo? ancienne = widget.existante?.annonce;
    final EtatApp etat = EtatApp.instance;
    final String auteur = etat.connecte
        ? '${etat.profil!.prenom} '
                  '${etat.profil!.nom.isEmpty ? '' : '${etat.profil!.nom[0]}.'}'
              .trim()
        : 'Vous';
    return AnnonceDemo(
      titre: _typeBien.titre,
      quartier: quartier.isEmpty ? 'Quartier à préciser' : quartier,
      ville: ville,
      prix: _entier(_loyer) ?? 0,
      charges: _chargesIncluses ? 0 : (_entier(_charges) ?? 0),
      type: _typeBien.type,
      chambres: _entier(_chambres) ?? ancienne?.chambres ?? 1,
      disponibleLe: _disponible == null
          ? (ancienne?.disponibleLe ?? 'Immédiatement')
          : formatDateCourte(_disponible!),
      note: ancienne?.note ?? 0,
      nombreAvis: ancienne?.nombreAvis ?? 0,
      auteur: ancienne?.auteur ?? auteur,
      surface: _entier(_surface) ?? 0,
      meuble: _equipementsChoisis.contains('Meublé'),
      description: _description.text.trim(),
      equipements: <String>[
        ..._listeEquipements.where(_equipementsChoisis.contains),
        ..._ambiances.where(_ambianceChoisie.contains),
      ],
      colocataires: ancienne?.colocataires ?? const <ColocataireDemo>[],
      compatibilite: ancienne?.compatibilite ?? 0,
      adresse: ancienne?.adresse ?? '',
      publieIlYa: ancienne?.publieIlYa ?? 'à l’instant',
      photos: List<String>.unmodifiable(_photos),
    );
  }

  void _enregistrerBrouillon() {
    final AnnonceDemo? a = _construire(strict: false);
    if (a == null) return;
    final MonAnnonce? existante = widget.existante;
    if (existante != null) {
      EtatApp.instance.remplacerAnnonce(existante, a);
    } else {
      EtatApp.instance.publierAnnonce(a, brouillon: true);
    }
    afficherMessage(context, 'Brouillon enregistré dans « Mes annonces »');
    Navigator.of(context).maybePop();
  }

  void _continuer() {
    final AnnonceDemo? a = _construire();
    if (a == null) return;
    EtatApp.instance
      ..brouillon = a
      ..enEdition = widget.existante;
    ouvrir<void>(context, const ReglesDeVieScreen(publication: true));
  }

  Future<void> _choisirDate() async {
    final DateTime maintenant = DateTime.now();
    final DateTime? d = await showDatePicker(
      context: context,
      initialDate: _disponible ?? maintenant,
      firstDate: DateTime(maintenant.year, maintenant.month, maintenant.day),
      lastDate: DateTime(maintenant.year + 2),
      cancelText: 'Annuler',
      confirmText: 'Valider',
    );
    if (d != null) setState(() => _disponible = d);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(84),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            EnTete(
              titre: _modification
                  ? 'Modifier l’annonce'
                  : 'Publier une annonce',
              sousTitre: 'Étape 1 sur 2 · Le logement',
              retour: true,
              actions: const <Widget>[Puce('50 %', style: StylePuce.douce)],
            ),
            const _Progression(valeur: 0.5),
          ],
        ),
      ),
      body: ListeVerre(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
        children: <Widget>[
          const TitrePage(
            titre: 'Présente ton logement',
            accroche:
                'Décris ton logement, fixe le loyer et choisis tes '
                'futurs colocataires.',
          ),
          const SizedBox(height: 24),
          _carteLogement(),
          const SizedBox(height: 16),
          _cartePhotos(),
          const SizedBox(height: 16),
          _carteDetails(),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: _enregistrerBrouillon,
              child: const Text('Enregistrer comme brouillon'),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _BarreContinuer(onPressed: _continuer),
    );
  }

  Widget _carteLogement() {
    return _Carte(
      children: <Widget>[
        const _Libelle('Type de bien'),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            for (final _TypeBien t in _TypeBien.values) ...<Widget>[
              if (t != _TypeBien.values.first) const SizedBox(width: 8),
              Expanded(
                child: BoutonSegment(
                  libelle: t.libelle,
                  selectionne: _typeBien == t,
                  onTap: () => setState(() => _typeBien = t),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 20),
        ChampTexte(
          libelle: 'Quartier et ville',
          placeholder: 'Sacré-Cœur 3, Dakar',
          icone: Icons.place_outlined,
          controleur: _lieu,
          erreur: _erreurs['lieu'],
        ),
        const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: ChampTexte(
                libelle: 'Loyer (FCFA/mois)',
                placeholder: '95 000',
                clavier: TextInputType.number,
                controleur: _loyer,
                erreur: _erreurs['loyer'],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ChampTexte(
                libelle: 'Surface (m²)',
                placeholder: '14',
                clavier: TextInputType.number,
                controleur: _surface,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _CaseACocher(
          libelle: 'Charges et internet inclus',
          valeur: _chargesIncluses,
          onChanged: (bool v) => setState(() => _chargesIncluses = v),
        ),
        if (!_chargesIncluses) ...<Widget>[
          const SizedBox(height: 8),
          ChampTexte(
            libelle: 'Charges (FCFA/mois)',
            placeholder: '15 000',
            clavier: TextInputType.number,
            controleur: _charges,
          ),
        ],
      ],
    );
  }

  Widget _cartePhotos() {
    return _Carte(
      children: <Widget>[
        Row(
          children: <Widget>[
            const Expanded(child: _Libelle('Photos du bien')),
            Text(
              '${_photos.length} / $_maxPhotos '
              'ajoutée${_photos.length > 1 ? 's' : ''}',
              style: const TextStyle(fontSize: 13, color: AppColors.texteDoux),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (int i = 0; i < _photos.length; i++) _photo(i),
            if (_photos.length < _maxPhotos) _TuileAjout(onTap: _ajouterPhoto),
          ],
        ),
        const SizedBox(height: 20),
        const _Libelle('Ambiance de la colocation'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final String a in _ambiances)
              _PuceBascule(
                libelle: a,
                choisie: _ambianceChoisie.contains(a),
                onTap: () => setState(() {
                  if (!_ambianceChoisie.remove(a)) _ambianceChoisie.add(a);
                }),
              ),
          ],
        ),
      ],
    );
  }

  /// Ajoute la prochaine photo de la photothèque qui n'est pas encore prise.
  void _ajouterPhoto() {
    final String? suivante = PhotosDemo.toutes
        .where((String p) => !_photos.contains(p))
        .firstOrNull;
    if (suivante == null) return;
    setState(() => _photos.add(suivante));
  }

  Widget _photo(int index) {
    return SizedBox(
      width: _TuileAjout.cote,
      height: _TuileAjout.cote,
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: PhotoPlaceholder(
              hauteur: _TuileAjout.cote,
              rayon: 12,
              teinte: index + 1,
              image: _photos[index],
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: Semantics(
              button: true,
              label: 'Retirer la photo ${index + 1}',
              child: GestureDetector(
                onTap: () => setState(() => _photos.removeAt(index)),
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: AppColors.bleuNuit.withValues(alpha: 0.7),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 14,
                    color: AppColors.blanc,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _carteDetails() {
    return _Carte(
      children: <Widget>[
        const _Libelle('Plus de détails'),
        const SizedBox(height: 4),
        const Text(
          'Facultatif, mais les annonces détaillées reçoivent plus de '
          'messages.',
          style: TextStyle(fontSize: 13, color: AppColors.texteDoux),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: ChampTexte(
                libelle: 'Chambres',
                placeholder: '3',
                clavier: TextInputType.number,
                controleur: _chambres,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ChampTexte(
                libelle: 'Disponible le',
                placeholder: _disponible == null
                    ? 'Immédiatement'
                    : formatDateCourte(_disponible!),
                icone: Icons.event_outlined,
                lectureSeule: true,
                onTap: _choisirDate,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        ChampTexte(
          libelle: 'Description',
          placeholder: 'Le logement, l’ambiance, le quartier…',
          lignes: 4,
          controleur: _description,
        ),
        const SizedBox(height: 20),
        const _Libelle('Équipements'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final String e in _listeEquipements)
              _PuceBascule(
                libelle: e,
                choisie: _equipementsChoisis.contains(e),
                onTap: () => setState(() {
                  if (!_equipementsChoisis.remove(e)) {
                    _equipementsChoisis.add(e);
                  }
                }),
              ),
          ],
        ),
      ],
    );
  }
}

/// Barre de progression orange sur fond bleu pâle, sous l'en-tête.
class _Progression extends StatelessWidget {
  const _Progression({required this.valeur});

  final double valeur;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Progression',
      value: '${(valeur * 100).round()} %',
      child: SizedBox(
        width: double.infinity,
        height: 4,
        child: Stack(
          children: <Widget>[
            const Positioned.fill(
              child: ColoredBox(color: AppColors.bleuBrume),
            ),
            FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: valeur,
              heightFactor: 1,
              child: const ColoredBox(color: AppColors.orange),
            ),
          ],
        ),
      ),
    );
  }
}

/// Carte blanche à filet bleu pâle regroupant des champs.
class _Carte extends StatelessWidget {
  const _Carte({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: Carte.fond(rayon: 16),
      foregroundDecoration: Carte.bord(rayon: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

class _Libelle extends StatelessWidget {
  const _Libelle(this.texte);

  final String texte;

  @override
  Widget build(BuildContext context) {
    return Text(
      texte,
      style: const TextStyle(
        fontFamily: 'Lexend',
        fontSize: 15,
        height: 22 / 15,
        fontWeight: FontWeight.w600,
        color: AppColors.texte,
      ),
    );
  }
}

class _CaseACocher extends StatelessWidget {
  const _CaseACocher({
    required this.libelle,
    required this.valeur,
    required this.onChanged,
  });

  final String libelle;
  final bool valeur;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => onChanged(!valeur),
        child: Row(
          children: <Widget>[
            Checkbox(
              value: valeur,
              onChanged: (bool? v) => onChanged(v ?? false),
              activeColor: AppColors.bleuNuit,
            ),
            Expanded(
              child: Text(
                libelle,
                style: const TextStyle(fontSize: 15, color: AppColors.texte),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Puce à bascule : marine si choisie, bleu pâle sinon.
class _PuceBascule extends StatelessWidget {
  const _PuceBascule({
    required this.libelle,
    required this.choisie,
    required this.onTap,
  });

  final String libelle;
  final bool choisie;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Puce(
      libelle,
      style: choisie ? StylePuce.active : StylePuce.douce,
      icone: choisie ? Icons.check_rounded : null,
      onTap: onTap,
    );
  }
}

/// Tuile pointillée « Ajouter » de la grille de photos.
class _TuileAjout extends StatelessWidget {
  const _TuileAjout({required this.onTap});

  static const double cote = 92;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Ajouter une photo',
      child: GestureDetector(
        onTap: onTap,
        child: CustomPaint(
          painter: const _Pointilles(),
          child: const SizedBox(
            width: cote,
            height: cote,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(Icons.add_a_photo_outlined, color: AppColors.grisBleu),
                SizedBox(height: 4),
                Text(
                  'Ajouter',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.grisBleu,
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

class _Pointilles extends CustomPainter {
  const _Pointilles();

  @override
  void paint(Canvas canvas, Size size) {
    final RRect cadre = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(12),
    ).deflate(0.75);
    canvas.drawRRect(cadre, Paint()..color = AppColors.fond);
    final Paint trait = Paint()
      ..color = AppColors.bordureForte
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final Path chemin = Path()..addRRect(cadre);
    for (final ui.PathMetric m in chemin.computeMetrics()) {
      double d = 0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + 6), trait);
        d += 11;
      }
    }
  }

  @override
  bool shouldRepaint(_Pointilles oldDelegate) => false;
}

/// Barre blanche fixe en bas : bouton orange « Continuer ».
class _BarreContinuer extends StatelessWidget {
  const _BarreContinuer({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    // Bouton flottant posé sur une pilule de verre liquide.
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
        child: Verre(
          padding: const EdgeInsets.all(6),
          child: FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.orange,
              foregroundColor: AppColors.bleuNuit,
              minimumSize: const Size.fromHeight(52),
              shape: const StadiumBorder(),
              textStyle: const TextStyle(
                fontFamily: 'Lexend',
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: const Text('Continuer vers les règles de vie'),
          ),
        ),
      ),
    );
  }
}
