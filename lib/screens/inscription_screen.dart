import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../data/auth_repository.dart';
import '../data/etat_app.dart';
import '../navigation.dart';
import '../theme/app_colors.dart';
import '../widgets/cadre_acces.dart';
import '../widgets/champ_texte.dart';
import '../widgets/en_tete.dart';
import 'connexion_screen.dart';
import 'coquille_screen.dart';

/// Création de compte : nom, e-mail ou téléphone, mot de passe et rôle.
class InscriptionScreen extends StatefulWidget {
  const InscriptionScreen({super.key, this.revenirApres = false});

  /// Vrai quand l'écran est ouvert au milieu d'une action (postuler,
  /// écrire…) : après succès, on revient à l'écran précédent au lieu
  /// d'ouvrir l'accueil.
  final bool revenirApres;

  @override
  State<InscriptionScreen> createState() => _InscriptionScreenState();
}

class _InscriptionScreenState extends State<InscriptionScreen> {
  final TextEditingController _prenom = TextEditingController();
  final TextEditingController _nom = TextEditingController();
  final TextEditingController _identifiant = TextEditingController();
  final TextEditingController _motDePasse = TextEditingController();
  final Map<String, String> _erreurs = <String, String>{};
  bool _proprietaire = false;
  bool _conditions = false;
  bool _masque = true;
  bool _enCours = false;

  @override
  void dispose() {
    _prenom.dispose();
    _nom.dispose();
    _identifiant.dispose();
    _motDePasse.dispose();
    super.dispose();
  }

  Future<void> _creer() async {
    if (_enCours) return;
    final String prenom = _prenom.text.trim();
    final String nom = _nom.text.trim();
    final String? email = AuthRepository.emailDepuisIdentifiant(
      _identifiant.text,
    );
    final String motDePasse = _motDePasse.text;
    setState(() {
      _erreurs
        ..clear()
        ..addAll(<String, String>{
          if (prenom.isEmpty) 'prenom': 'Obligatoire',
          if (nom.isEmpty) 'nom': 'Obligatoire',
          if (email == null)
            'identifiant': 'Saisissez un e-mail ou un numéro à 9 chiffres.',
          if (motDePasse.length < 6) 'motDePasse': 'Au moins 6 caractères.',
        });
    });
    if (_erreurs.isNotEmpty || email == null) return;
    if (!_conditions) {
      afficherMessage(context, 'Acceptez les conditions d’utilisation.');
      return;
    }

    final bool parTelephone = AuthRepository.estAdresseTelephone(email);
    final Profil profil = Profil(
      prenom: prenom,
      nom: nom,
      email: parTelephone ? '' : email,
      telephone: parTelephone
          ? AuthRepository.telephoneDepuisIdentifiant(_identifiant.text)
          : '',
      role: _proprietaire ? 'Propriétaire' : 'Colocataire',
    );
    final EtatApp etat = EtatApp.instance;
    final AuthRepository? auth = etat.auth;
    if (auth != null) {
      setState(() => _enCours = true);
      try {
        await auth.signUp(email, motDePasse, profil.nomComplet);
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
    etat.inscrire(profil);
    if (widget.revenirApres) {
      Navigator.of(context).pop();
    } else {
      remplacerTout(context, const CoquilleScreen());
    }
  }

  void _versConnexion() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ConnexionScreen(revenirApres: widget.revenirApres),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CadreAcces(
      titre: 'Créer un compte',
      accroche: 'Trouve ta coloc ou propose ta chambre en quelques minutes.',
      formulaire: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: ChampTexte(
                    libelle: 'Prénom',
                    placeholder: 'Awa',
                    controleur: _prenom,
                    erreur: _erreurs['prenom'],
                    indicesRemplissage: const <String>[AutofillHints.givenName],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ChampTexte(
                    libelle: 'Nom',
                    placeholder: 'Diallo',
                    controleur: _nom,
                    erreur: _erreurs['nom'],
                    indicesRemplissage: const <String>[
                      AutofillHints.familyName,
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            ChampTexte(
              libelle: 'E-mail ou téléphone',
              placeholder: 'nom@exemple.sn ou 77 000 00 00',
              icone: Icons.person_outline_rounded,
              clavier: TextInputType.emailAddress,
              controleur: _identifiant,
              erreur: _erreurs['identifiant'],
              indicesRemplissage: const <String>[AutofillHints.username],
            ),
            const SizedBox(height: 18),
            ChampTexte(
              libelle: 'Mot de passe',
              placeholder: '6 caractères minimum',
              icone: Icons.lock_outline_rounded,
              motDePasse: _masque,
              controleur: _motDePasse,
              erreur: _erreurs['motDePasse'],
              indicesRemplissage: const <String>[AutofillHints.newPassword],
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
            const SizedBox(height: 18),
            const Text(
              'Je suis…',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.texte,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Expanded(
                  child: BoutonSegment(
                    libelle: 'Je cherche',
                    selectionne: !_proprietaire,
                    onTap: () => setState(() => _proprietaire = false),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: BoutonSegment(
                    libelle: 'Je propose',
                    selectionne: _proprietaire,
                    onTap: () => setState(() => _proprietaire = true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(
                  width: 24,
                  height: 24,
                  child: Checkbox(
                    value: _conditions,
                    onChanged: (bool? v) =>
                        setState(() => _conditions = v ?? false),
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'J’accepte les conditions d’utilisation et la politique '
                    'de confidentialité de Deukeundo.',
                    style: TextStyle(
                      fontSize: 13,
                      height: 18 / 13,
                      color: AppColors.texteDoux,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            BoutonAcces(
              libelle: 'Créer mon compte',
              enCours: _enCours,
              onPressed: _creer,
            ),
          ],
        ),
      ),
      pied: LienAcces(
        question: 'Déjà un compte ?',
        lien: 'Se connecter',
        onTap: _versConnexion,
      ),
    );
  }
}
