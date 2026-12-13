import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../data/auth_repository.dart';
import '../data/etat_app.dart';
import '../navigation.dart';
import '../theme/app_colors.dart';
import '../widgets/cadre_acces.dart';
import '../widgets/champ_texte.dart';

/// Page de réinitialisation du mot de passe.
class MotDePasseOublieScreen extends StatefulWidget {
  const MotDePasseOublieScreen({super.key});

  @override
  State<MotDePasseOublieScreen> createState() => _MotDePasseOublieScreenState();
}

class _MotDePasseOublieScreenState extends State<MotDePasseOublieScreen> {
  final TextEditingController _email = TextEditingController();
  String? _erreur;
  bool _enCours = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _envoyer() async {
    if (_enCours) return;
    final String email = _email.text.trim();
    if (!email.contains('@') || !email.contains('.')) {
      setState(() => _erreur = 'Saisissez une adresse e-mail valide.');
      return;
    }
    setState(() => _erreur = null);
    final AuthRepository? auth = EtatApp.instance.auth;
    if (auth != null) {
      setState(() => _enCours = true);
      try {
        await auth.sendPasswordReset(email);
      } on FirebaseAuthException catch (e) {
        if (mounted) {
          setState(() => _enCours = false);
          afficherMessage(context, messageErreurAuth(e));
        }
        return;
      }
      if (!mounted) return;
      setState(() => _enCours = false);
    }
    afficherMessage(context, 'Lien de réinitialisation envoyé à $email');
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return CadreAcces(
      titre: 'Mot de passe oublié',
      accroche:
          'Saisis l’e-mail de ton compte : nous t’envoyons un lien pour '
          'choisir un nouveau mot de passe.',
      formulaire: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ChampTexte(
            libelle: 'Adresse e-mail',
            placeholder: 'nom@exemple.sn',
            icone: Icons.mail_outline_rounded,
            clavier: TextInputType.emailAddress,
            controleur: _email,
            erreur: _erreur,
            indicesRemplissage: const <String>[AutofillHints.email],
          ),
          const SizedBox(height: 24),
          BoutonAcces(
            libelle: 'Envoyer le lien',
            enCours: _enCours,
            onPressed: _envoyer,
          ),
          const SizedBox(height: 14),
          const Text(
            'Compte créé avec un numéro de téléphone ? Écris-nous depuis '
            '« Aide et sécurité » pour le récupérer.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              height: 18 / 13,
              color: AppColors.texteDoux,
            ),
          ),
        ],
      ),
      pied: LienAcces(
        question: 'Tu t’en souviens ?',
        lien: 'Revenir à la connexion',
        onTap: () => Navigator.of(context).maybePop(),
      ),
    );
  }
}
