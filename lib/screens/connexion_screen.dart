import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../data/auth_repository.dart';
import '../data/etat_app.dart';
import '../navigation.dart';
import '../theme/app_colors.dart';
import '../theme/theme_marine.dart';
import '../widgets/cadre_acces.dart';
import '../widgets/champ_texte.dart';
import 'coquille_screen.dart';
import 'inscription_screen.dart';
import 'mot_de_passe_oublie_screen.dart';

/// Connexion par e-mail ou numéro de téléphone, avec mot de passe.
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
  final TextEditingController _identifiant = TextEditingController();
  final TextEditingController _motDePasse = TextEditingController();
  bool _masque = true;
  bool _enCours = false;
  String? _erreurIdentifiant;
  String? _erreurMotDePasse;

  @override
  void dispose() {
    _identifiant.dispose();
    _motDePasse.dispose();
    super.dispose();
  }

  Future<void> _connecter() async {
    if (_enCours) return;
    final String? email = AuthRepository.emailDepuisIdentifiant(
      _identifiant.text,
    );
    final String motDePasse = _motDePasse.text;
    setState(() {
      _erreurIdentifiant = email == null
          ? 'Saisissez un e-mail ou un numéro à 9 chiffres.'
          : null;
      _erreurMotDePasse = motDePasse.isEmpty
          ? 'Saisissez votre mot de passe.'
          : null;
    });
    if (email == null || motDePasse.isEmpty) return;

    final EtatApp etat = EtatApp.instance;
    final AuthRepository? auth = etat.auth;
    if (auth == null) {
      // Sans Firebase (tests, démo) : session simulée.
      etat.connecter(
        email: AuthRepository.estAdresseTelephone(email) ? null : email,
      );
      _terminer();
      return;
    }
    setState(() => _enCours = true);
    try {
      await auth.signIn(email, motDePasse);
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

  void _versInscription() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => InscriptionScreen(revenirApres: widget.revenirApres),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CadreAcces(
      titre: 'Se connecter',
      accroche: 'Retrouve tes annonces et échanges en cours.',
      formulaire: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ChampTexte(
              libelle: 'E-mail ou téléphone',
              placeholder: 'nom@exemple.sn ou 77 000 00 00',
              icone: Icons.person_outline_rounded,
              clavier: TextInputType.emailAddress,
              controleur: _identifiant,
              erreur: _erreurIdentifiant,
              indicesRemplissage: const <String>[AutofillHints.username],
            ),
            const SizedBox(height: 20),
            ChampTexte(
              libelle: 'Mot de passe',
              placeholder: '••••••••',
              icone: Icons.lock_outline_rounded,
              motDePasse: _masque,
              controleur: _motDePasse,
              erreur: _erreurMotDePasse,
              indicesRemplissage: const <String>[AutofillHints.password],
              aDroite: _LienDiscret(
                'Mot de passe oublié ?',
                onTap: () =>
                    ouvrir<void>(context, const MotDePasseOublieScreen()),
              ),
              suffixe: IconButton(
                tooltip: _masque
                    ? 'Afficher le mot de passe'
                    : 'Masquer le mot de passe',
                onPressed: () => setState(() => _masque = !_masque),
                icon: Icon(
                  _masque
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(height: 24),
            BoutonAcces(
              libelle: 'Se connecter',
              enCours: _enCours,
              onPressed: _connecter,
            ),
          ],
        ),
      ),
      pied: Column(
        children: <Widget>[
          LienAcces(
            question: 'Pas encore de compte ?',
            lien: 'Créer un compte',
            onTap: _versInscription,
          ),
          // Premier écran de l'app : on peut aussi parcourir en invité.
          if (!widget.revenirApres)
            TextButton(
              onPressed: () {
                EtatApp.instance.continuerSansCompte();
                remplacerTout(context, const CoquilleScreen());
              },
              style: TextButton.styleFrom(
                foregroundColor: CouleursMarine.texte,
                minimumSize: const Size(0, 44),
              ),
              child: const Text('Continuer sans compte'),
            ),
        ],
      ),
    );
  }
}

/// Lien souligné de 13 px, marine, dans la carte blanche.
class _LienDiscret extends StatelessWidget {
  const _LienDiscret(this.libelle, {required this.onTap});

  final String libelle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      link: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
          child: Text(
            libelle,
            style: const TextStyle(
              fontSize: 13,
              decoration: TextDecoration.underline,
              color: AppColors.lien,
            ),
          ),
        ),
      ),
    );
  }
}
