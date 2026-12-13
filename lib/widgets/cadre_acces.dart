import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/theme_marine.dart';
import 'logo_deukendo.dart';

/// Mise en page commune des écrans d'accès (connexion, inscription, mot de
/// passe oublié) : fond marine, logo empilé, titre blanc, formulaire dans
/// une carte blanche et lien en bas, comme le prototype Stitch.
class CadreAcces extends StatelessWidget {
  const CadreAcces({
    super.key,
    required this.titre,
    required this.accroche,
    required this.formulaire,
    this.pied,
  });

  final String titre;
  final String accroche;

  /// Contenu de la carte blanche (champs et bouton).
  final Widget formulaire;

  /// Ligne sous la carte (« Pas encore de compte ? Créer un compte »).
  final Widget? pied;

  @override
  Widget build(BuildContext context) {
    final bool peutRevenir = Navigator.of(context).canPop();
    return FondMarine(
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: peutRevenir ? const BackButton() : null,
        ),
        body: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            children: <Widget>[
              const Center(child: LogoDeukendoEmpile(taille: 76)),
              const SizedBox(height: 24),
              Text(
                titre,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Lexend',
                  fontSize: 30,
                  height: 38 / 30,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.25,
                  color: CouleursMarine.titre,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                accroche,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  height: 20 / 14,
                  color: CouleursMarine.texte,
                ),
              ),
              const SizedBox(height: 24),
              // La carte blanche reprend le thème clair : champs à filet gris
              // bleu et bouton marine.
              Theme(
                data: AppTheme.light,
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: formulaire,
                ),
              ),
              if (pied != null) ...<Widget>[const SizedBox(height: 20), pied!],
            ],
          ),
        ),
      ),
    );
  }
}

/// « Pas encore de compte ? Créer un compte » : texte bleu pâle et lien
/// blanc souligné.
class LienAcces extends StatelessWidget {
  const LienAcces({
    super.key,
    required this.question,
    required this.lien,
    required this.onTap,
  });

  final String question;
  final String lien;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        Text(
          question,
          style: const TextStyle(fontSize: 14, color: CouleursMarine.texte),
        ),
        TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            minimumSize: const Size(0, 44),
            textStyle: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
              decorationColor: CouleursMarine.titre,
            ),
          ),
          child: Text(lien),
        ),
      ],
    );
  }
}

/// Bouton principal en pilule des écrans d'accès, avec indicateur pendant
/// l'envoi.
class BoutonAcces extends StatelessWidget {
  const BoutonAcces({
    super.key,
    required this.libelle,
    required this.onPressed,
    this.enCours = false,
  });

  final String libelle;
  final VoidCallback onPressed;
  final bool enCours;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: enCours ? null : onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(
          fontFamily: 'Lexend',
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      child: enCours
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.blanc,
              ),
            )
          : Text(libelle),
    );
  }
}
