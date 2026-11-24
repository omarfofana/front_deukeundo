import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../data/auth_repository.dart';
import '../data/etat_app.dart';
import '../navigation.dart';
import '../theme/app_colors.dart';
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
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(title: const Text('')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: <Widget>[
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.sarcelleVoile,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.lock_reset_rounded,
                color: AppColors.sarcelle,
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Mot de passe oublié',
            style: Theme.of(context).textTheme.displaySmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Saisissez l’adresse e-mail de votre compte. Nous vous enverrons '
            'un lien pour choisir un nouveau mot de passe.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 28),
          ChampTexte(
            libelle: 'Adresse e-mail',
            placeholder: 'vous@exemple.sn',
            icone: Icons.mail_outline_rounded,
            clavier: TextInputType.emailAddress,
            controleur: _email,
            erreur: _erreur,
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _enCours ? null : _envoyer,
            child: _enCours
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Envoyer le lien'),
          ),
          const SizedBox(height: 14),
          OutlinedButton(
            onPressed: () => Navigator.of(context).maybePop(),
            child: const Text('Revenir à la connexion'),
          ),
        ],
      ),
    );
  }
}
