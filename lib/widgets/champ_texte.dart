import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Champ de formulaire avec libellé au-dessus.
class ChampTexte extends StatelessWidget {
  const ChampTexte({
    super.key,
    required this.libelle,
    required this.placeholder,
    this.icone,
    this.motDePasse = false,
    this.clavier,
    this.lignes = 1,
    this.suffixe,
    this.aide,
    this.controleur,
    this.onChanged,
    this.erreur,
    this.lectureSeule = false,
    this.onTap,
    this.aDroite,
    this.indicesRemplissage,
  });

  final String libelle;
  final String placeholder;
  final IconData? icone;
  final bool motDePasse;
  final TextInputType? clavier;
  final int lignes;
  final Widget? suffixe;
  final String? aide;
  final TextEditingController? controleur;
  final ValueChanged<String>? onChanged;
  final String? erreur;
  final bool lectureSeule;
  final VoidCallback? onTap;

  /// Élément aligné à droite du libellé (« Mot de passe oublié ? »).
  final Widget? aDroite;

  /// Indices de saisie automatique (identifiant, mot de passe…).
  final Iterable<String>? indicesRemplissage;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 2),
                child: Text(
                  libelle,
                  // Suit le thème : texte foncé sur fond clair, blanc sur marine.
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color:
                        Theme.of(context).textTheme.titleMedium?.color ??
                        AppColors.texte,
                    letterSpacing: -0.1,
                  ),
                ),
              ),
            ),
            ?aDroite,
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controleur,
          onChanged: onChanged,
          readOnly: lectureSeule,
          onTap: onTap,
          obscureText: motDePasse,
          autofillHints: indicesRemplissage,
          keyboardType: clavier,
          maxLines: motDePasse ? 1 : lignes,
          style: const TextStyle(
            fontSize: 15,
            color: AppColors.texte,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: placeholder,
            prefixIcon: icone == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Icon(icone, size: 20),
                  ),
            suffixIcon: suffixe,
            errorText: erreur,
          ),
        ),
        if (aide != null) ...<Widget>[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 2),
            child: Text(aide!, style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ],
    );
  }
}
