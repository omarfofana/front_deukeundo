import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../data/auth_repository.dart';
import '../data/etat_app.dart';
import '../navigation.dart';
import '../theme/app_colors.dart';
import '../widgets/champ_texte.dart';
import 'connexion_screen.dart';
import 'coquille_screen.dart';

/// Page de création de compte, avec choix du rôle (propriétaire / colocataire).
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
  final TextEditingController _email = TextEditingController();
  final TextEditingController _telephone = TextEditingController();
  final TextEditingController _motDePasse = TextEditingController();
  final TextEditingController _confirmation = TextEditingController();

  bool _proprietaire = false;
  bool _conditions = false;
  bool _enCours = false;
  final Map<String, String> _erreurs = <String, String>{};

  @override
  void dispose() {
    for (final TextEditingController c in <TextEditingController>[
      _prenom,
      _nom,
      _email,
      _telephone,
      _motDePasse,
      _confirmation,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _creerCompte() async {
    if (_enCours) return;
    final String email = _email.text.trim();
    final Map<String, String> erreurs = <String, String>{
      if (_prenom.text.trim().isEmpty) 'prenom': 'Obligatoire',
      if (_nom.text.trim().isEmpty) 'nom': 'Obligatoire',
      if (!email.contains('@') || !email.contains('.'))
        'email': 'Saisissez une adresse e-mail valide.',
      if (_telephone.text.replaceAll(RegExp(r'\D'), '').length < 9)
        'telephone': 'Saisissez un numéro valide.',
      if (_motDePasse.text.length < 8) 'motDePasse': 'Au moins 8 caractères.',
      if (_confirmation.text != _motDePasse.text)
        'confirmation': 'Les mots de passe ne correspondent pas.',
    };
    setState(() {
      _erreurs
        ..clear()
        ..addAll(erreurs);
    });
    if (erreurs.isNotEmpty) return;
    if (!_conditions) {
      afficherMessage(context, 'Acceptez les conditions d’utilisation.');
      return;
    }
    final Profil profil = Profil(
      prenom: _prenom.text.trim(),
      nom: _nom.text.trim(),
      email: email,
      telephone: _telephone.text.trim(),
      role: _proprietaire ? 'Propriétaire' : 'Colocataire',
    );

    final AuthRepository? auth = EtatApp.instance.auth;
    if (auth != null) {
      setState(() => _enCours = true);
      try {
        // Création réelle du compte via Firebase Auth.
        await auth.signUp(email, _motDePasse.text, profil.nomComplet);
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
    EtatApp.instance.inscrire(profil);
    _terminer();
  }

  void _terminer() {
    if (widget.revenirApres) {
      Navigator.of(context).pop();
    } else {
      remplacerTout(context, const CoquilleScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(title: const Text('Créer un compte')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: <Widget>[
          Text(
            'Quelques informations pour commencer',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            'Votre profil sera visible par les personnes avec qui vous échangez.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          const Text(
            'Je suis…',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.texte,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: _CarteRole(
                  icone: Icons.search_rounded,
                  titre: 'Colocataire',
                  description: 'Je cherche une chambre',
                  selectionne: !_proprietaire,
                  onTap: () => setState(() => _proprietaire = false),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _CarteRole(
                  icone: Icons.key_outlined,
                  titre: 'Propriétaire',
                  description: 'J’ai une place libre',
                  selectionne: _proprietaire,
                  onTap: () => setState(() => _proprietaire = true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: ChampTexte(
                  libelle: 'Prénom',
                  placeholder: 'Awa',
                  controleur: _prenom,
                  erreur: _erreurs['prenom'],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ChampTexte(
                  libelle: 'Nom',
                  placeholder: 'Diallo',
                  controleur: _nom,
                  erreur: _erreurs['nom'],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ChampTexte(
            libelle: 'Adresse e-mail',
            placeholder: 'vous@exemple.sn',
            icone: Icons.mail_outline_rounded,
            clavier: TextInputType.emailAddress,
            controleur: _email,
            erreur: _erreurs['email'],
          ),
          const SizedBox(height: 18),
          ChampTexte(
            libelle: 'Téléphone',
            placeholder: '+221 77 000 00 00',
            icone: Icons.phone_outlined,
            clavier: TextInputType.phone,
            aide: 'Votre numéro n’est partagé qu’après acceptation.',
            controleur: _telephone,
            erreur: _erreurs['telephone'],
          ),
          const SizedBox(height: 18),
          ChampTexte(
            libelle: 'Mot de passe',
            placeholder: 'Au moins 8 caractères',
            icone: Icons.lock_outline_rounded,
            motDePasse: true,
            controleur: _motDePasse,
            erreur: _erreurs['motDePasse'],
          ),
          const SizedBox(height: 18),
          ChampTexte(
            libelle: 'Confirmer le mot de passe',
            placeholder: 'Ressaisissez votre mot de passe',
            icone: Icons.lock_outline_rounded,
            motDePasse: true,
            controleur: _confirmation,
            erreur: _erreurs['confirmation'],
          ),
          const SizedBox(height: 18),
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
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'J’accepte les conditions d’utilisation et la politique '
                  'de confidentialité de Deukendo.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _enCours ? null : _creerCompte,
            child: _enCours
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Créer mon compte'),
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(
                'Déjà inscrit ?',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        ConnexionScreen(revenirApres: widget.revenirApres),
                  ),
                ),
                child: const Text('Se connecter'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CarteRole extends StatelessWidget {
  const _CarteRole({
    required this.icone,
    required this.titre,
    required this.description,
    this.selectionne = false,
    this.onTap,
  });

  final IconData icone;
  final String titre;
  final String description;
  final bool selectionne;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selectionne,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: _contenu(),
      ),
    );
  }

  Widget _contenu() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: selectionne ? AppColors.sarcelleVoile : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selectionne ? AppColors.sarcelle : AppColors.bordure,
          width: selectionne ? 1.6 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            icone,
            size: 22,
            color: selectionne ? AppColors.sarcelle : AppColors.texteEstompe,
          ),
          const SizedBox(height: 10),
          Text(
            titre,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.texte,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            description,
            style: const TextStyle(fontSize: 11, color: AppColors.texteEstompe),
          ),
        ],
      ),
    );
  }
}
