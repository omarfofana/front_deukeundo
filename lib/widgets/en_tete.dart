import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'logo_deukendo.dart';
import 'surface_premium.dart';
import 'verre.dart';

/// En-tête des écrans en verre liquide : le contenu défile dessous, flouté.
/// Logo (onglets) ou bouton retour et titre (écrans ouverts), et des
/// boutons ronds en verre à droite.
///
/// S'utilise comme `appBar` d'un `Scaffold(extendBodyBehindAppBar: true)`,
/// avec une [ListeVerre] pour le contenu.
class EnTete extends StatelessWidget implements PreferredSizeWidget {
  const EnTete({
    super.key,
    this.titre,
    this.sousTitre,
    this.retour = false,
    this.actions = const <Widget>[],
  });

  /// Titre ; sans titre, l'en-tête montre le logo.
  final String? titre;
  final String? sousTitre;

  /// Affiche le bouton retour à gauche du titre.
  final bool retour;
  final List<Widget> actions;

  /// Hauteur maximale ; la hauteur réelle suit le contenu (64 ou 72 px).
  @override
  Size get preferredSize => const Size.fromHeight(80);

  @override
  Widget build(BuildContext context) {
    final String? t = titre;
    return ClipRect(
      child: BackdropFilter(
        filter: filtreVerre(flou: 18),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.fond.withValues(alpha: 0.72),
            border: Border(
              bottom: BorderSide(
                color: AppColors.bleuNuit.withValues(alpha: 0.08),
                width: 0.5,
              ),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: <Widget>[
                  if (retour) ...<Widget>[
                    BoutonRond(
                      icone: Icons.arrow_back_rounded,
                      semantique: 'Retour',
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                    const SizedBox(width: 12),
                  ],
                  if (t == null)
                    const LogoDeukendoComplet(taille: 28)
                  else
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          // Titre 3 de la charte ; réduit plutôt que coupé
                          // quand les boutons laissent peu de place.
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(t, maxLines: 1, style: Typo.titre3),
                          ),
                          if (sousTitre != null)
                            Text(sousTitre!, style: Typo.legende),
                        ],
                      ),
                    ),
                  if (t == null) const Spacer(),
                  for (int i = 0; i < actions.length; i++) ...<Widget>[
                    if (i > 0 || t != null) const SizedBox(width: 8),
                    actions[i],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Grand titre de page (Titre 1 de la charte) et sa phrase d'accroche.
class TitrePage extends StatelessWidget {
  const TitrePage({
    super.key,
    required this.titre,
    this.accroche,
    this.trailing,
  });

  final String titre;
  final String? accroche;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Expanded(child: Text(titre, style: Typo.titre1)),
            ?trailing,
          ],
        ),
        if (accroche != null) ...<Widget>[
          const SizedBox(height: 4),
          Text(accroche!, style: Typo.corps),
        ],
      ],
    );
  }
}

/// Style d'une puce en pilule.
enum StylePuce {
  /// Marine, texte blanc : filtre actif.
  active,

  /// Blanche à filet bleu pâle : filtre inactif.
  claire,

  /// Bleu pâle : étiquette (critère, équipement).
  douce,

  /// Jaune, texte marine : mise en avant.
  jaune,

  /// Orange, texte marine : alerte douce, nombre de non-lus.
  orange,
}

/// Puce en pilule, cliquable ou non.
class Puce extends StatelessWidget {
  const Puce(
    this.libelle, {
    super.key,
    this.style = StylePuce.claire,
    this.icone,
    this.onTap,
    this.petite = false,
  });

  final String libelle;
  final StylePuce style;
  final IconData? icone;
  final VoidCallback? onTap;

  /// Texte normal (13 px, graisse 400) au lieu de semi-gras.
  final bool petite;

  @override
  Widget build(BuildContext context) {
    final (Color fond, Color texte, Color? filet) = switch (style) {
      StylePuce.active => (AppColors.bleuNuit, AppColors.blanc, null),
      StylePuce.claire => (
        AppColors.surface,
        AppColors.texte,
        AppColors.bordure,
      ),
      StylePuce.douce => (AppColors.fondRetrait, AppColors.texte, null),
      StylePuce.jaune => (AppColors.jaune, AppColors.bleuNuit, null),
      StylePuce.orange => (AppColors.orange, AppColors.bleuNuit, null),
    };
    final Widget puce = Container(
      padding: EdgeInsets.symmetric(
        horizontal: onTap != null ? 16 : 12,
        vertical: onTap != null ? 8 : 5,
      ),
      decoration: BoxDecoration(
        color: fond,
        borderRadius: BorderRadius.circular(999),
        border: filet == null ? null : Border.all(color: filet),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icone != null) ...<Widget>[
            Icon(icone, size: 16, color: texte),
            const SizedBox(width: 6),
          ],
          Text(
            libelle,
            style: TextStyle(
              fontSize: 13,
              height: 18 / 13,
              fontWeight: petite ? FontWeight.w400 : FontWeight.w600,
              color: texte,
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return puce;
    return Semantics(
      button: true,
      selected: style == StylePuce.active,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: puce,
      ),
    );
  }
}

/// Pastille de compatibilité : jaune dès 90 %, orange dès 85 %, bleu pâle
/// en dessous.
class BadgeCompatibilite extends StatelessWidget {
  const BadgeCompatibilite(this.pourcentage, {super.key, this.long = true});

  final int pourcentage;

  /// « 94 % compatible » plutôt que « 94 % ».
  final bool long;

  @override
  Widget build(BuildContext context) {
    final String texte = long ? '$pourcentage % compatible' : '$pourcentage %';
    return Puce(
      texte,
      style: pourcentage >= 90
          ? StylePuce.jaune
          : pourcentage >= 85
          ? StylePuce.orange
          : StylePuce.douce,
    );
  }
}

/// Bouton compact (Voir, Contacter, Écrire) : marine, coins de 12 px.
class BoutonCompact extends StatelessWidget {
  const BoutonCompact(
    this.libelle, {
    super.key,
    required this.onPressed,
    this.icone,
  });

  final String libelle;
  final VoidCallback? onPressed;
  final IconData? icone;

  @override
  Widget build(BuildContext context) {
    final ButtonStyle style = FilledButton.styleFrom(
      minimumSize: const Size(0, 36),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      textStyle: const TextStyle(
        fontFamily: 'Lexend',
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    );
    if (icone == null) {
      return FilledButton(
        onPressed: onPressed,
        style: style,
        child: Text(libelle),
      );
    }
    return FilledButton.icon(
      onPressed: onPressed,
      style: style,
      icon: Icon(icone, size: 18),
      label: Text(libelle),
    );
  }
}

/// Filet bleu pâle entre deux zones d'une carte.
class Filet extends StatelessWidget {
  const Filet({super.key});

  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, thickness: 1, color: AppColors.bordure);
}

/// Bouton d'un choix exclusif (« Je cherche » / « Je propose », type de
/// bien) : marine quand il est choisi, bleu pâle sinon, coins de 12 px.
class BoutonSegment extends StatelessWidget {
  const BoutonSegment({
    super.key,
    required this.libelle,
    required this.selectionne,
    required this.onTap,
  });

  final String libelle;
  final bool selectionne;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selectionne,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selectionne ? AppColors.bleuNuit : AppColors.fondRetrait,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            libelle,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selectionne ? AppColors.blanc : AppColors.texte,
            ),
          ),
        ),
      ),
    );
  }
}
