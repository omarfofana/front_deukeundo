import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../data/auth_repository.dart';
import '../data/etat_app.dart';
import '../navigation.dart';
import '../theme/app_colors.dart';
import '../widgets/champ_texte.dart';
import '../widgets/logo_deukendo.dart';
import 'coquille_screen.dart';
import 'inscription_screen.dart';
import 'mot_de_passe_oublie_screen.dart';

/// Page de connexion.
class ConnexionScreen extends StatefulWidget {
  const ConnexionScreen({super.key, this.revenirApres = false});

  /// Vrai quand l'écran est ouvert au milieu d'une action (postuler,
  /// écrire…) : après succès, on revient à l'écran précédent au lieu
  /// d'ouvrir l'accueil.
  final bool revenirApres;

  @override
  State<ConnexionScreen> createState() => _ConnexionScreenState();
}

class _ConnexionScreenState extends State<ConnexionScreen> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _motDePasse = TextEditingController();
  bool _resterConnecte = true;
  bool _masque = true;
  String? _erreurEmail;
  String? _erreurMotDePasse;
  bool _enCours = false;

  @override
  void dispose() {
    _email.dispose();
    _motDePasse.dispose();
    super.dispose();
  }

  Future<void> _seConnecter() async {
    if (_enCours) return;
    final String email = _email.text.trim();
    setState(() {
      _erreurEmail = email.contains('@') && email.contains('.')
          ? null
          : 'Saisissez une adresse e-mail valide.';
      _erreurMotDePasse = _motDePasse.text.isEmpty
          ? 'Saisissez votre mot de passe.'
          : null;
    });
    if (_erreurEmail != null || _erreurMotDePasse != null) return;

    final EtatApp etat = EtatApp.instance;
    final AuthRepository? auth = etat.auth;
    if (auth == null) {
      // Sans Firebase (tests) : session simulée.
      etat.connecter(email: email);
      _terminer();
      return;
    }
    setState(() => _enCours = true);
    try {
      // Connexion réelle via Firebase Auth.
      await auth.signIn(email, _motDePasse.text);
      await etat.chargerSessionFirebase();
      if (mounted) _terminer();
    } on FirebaseAuthException catch (e) {
      if (mounted) afficherMessage(context, messageErreurAuth(e));
    } finally {
      if (mounted) setState(() => _enCours = false);
    }
  }

  void _terminer() {
    if (widget.revenirApres) {
      Navigator.of(context).pop();
    } else {
      remplacerTout(context, const CoquilleScreen());
    }
  }

  Future<void> _parTelephone() async {
    final String? numero = await demanderTexte(
      context,
      titre: 'Numéro de téléphone',
      indice: '+221 77 000 00 00',
      action: 'Recevoir un code',
    );
    if (!mounted || numero == null || numero.isEmpty) return;
    final String? code = await demanderTexte(
      context,
      titre: 'Code reçu par SMS',
      indice: 'Code à 6 chiffres envoyé au $numero',
      action: 'Valider',
    );
    if (!mounted || code == null || code.isEmpty) return;
    EtatApp.instance.connecter();
    _terminer();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textes = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: AppColors.fond,
      body: Stack(
        children: <Widget>[
          // Bandeau bleu nuit en haut, avec le symbole en filigrane.
          Container(
            height: 300,
            decoration: const BoxDecoration(
              gradient: AppColors.degradeNuit,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
            ),
          ),
          const Positioned(
            top: 40,
            right: -40,
            child: Opacity(
              opacity: 0.08,
              child: LogoDeukendo(
                taille: 220,
                variante: VarianteLogo.symboleClair,
              ),
            ),
          ),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    children: <Widget>[
                      if (Navigator.of(context).canPop()) ...<Widget>[
                        const BackButton(color: Colors.white),
                        const SizedBox(width: 4),
                      ],
                      const LogoDeukendoComplet(
                        taille: 32,
                        surFondSombre: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 36),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    'Content de\nvous revoir.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.4,
                      height: 1.08,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: AppOmbres.elevee,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        'Connectez-vous pour retrouver vos annonces, vos favoris '
                        'et vos conversations.',
                        style: textes.bodyMedium,
                      ),
                      const SizedBox(height: 24),
                      ChampTexte(
                        libelle: 'Adresse e-mail',
                        placeholder: 'vous@exemple.sn',
                        icone: Icons.mail_outline_rounded,
                        clavier: TextInputType.emailAddress,
                        controleur: _email,
                        erreur: _erreurEmail,
                      ),
                      const SizedBox(height: 18),
                      ChampTexte(
                        libelle: 'Mot de passe',
                        placeholder: '••••••••',
                        icone: Icons.lock_outline_rounded,
                        motDePasse: _masque,
                        controleur: _motDePasse,
                        erreur: _erreurMotDePasse,
                        suffixe: IconButton(
                          onPressed: () => setState(() => _masque = !_masque),
                          tooltip: _masque
                              ? 'Afficher le mot de passe'
                              : 'Masquer le mot de passe',
                          icon: Icon(
                            _masque
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: <Widget>[
                          SizedBox(
                            width: 22,
                            height: 22,
                            child: Checkbox(
                              value: _resterConnecte,
                              onChanged: (bool? v) =>
                                  setState(() => _resterConnecte = v ?? false),
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Rester connecté',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppColors.texteDoux,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => ouvrir<void>(
                              context,
                              const MotDePasseOublieScreen(),
                            ),
                            child: const Text('Mot de passe oublié ?'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: AppOmbres.bouton,
                        ),
                        child: FilledButton(
                          onPressed: _enCours ? null : _seConnecter,
                          child: _enCours
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Se connecter'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),
                Row(
                  children: <Widget>[
                    const Expanded(child: Divider()),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text(
                        'OU CONTINUER AVEC',
                        style: textes.labelSmall,
                      ),
                    ),
                    const Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: _parTelephone,
                  icon: const Icon(Icons.phone_iphone_rounded, size: 20),
                  label: const Text('Numéro de téléphone'),
                ),
                const SizedBox(height: 28),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text('Pas encore de compte ?', style: textes.bodyMedium),
                    TextButton(
                      onPressed: () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => InscriptionScreen(
                            revenirApres: widget.revenirApres,
                          ),
                        ),
                      ),
                      child: const Text('Créer un compte'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
