import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../data/auth_repository.dart';
import '../data/etat_app.dart';
import '../navigation.dart';
import '../theme/app_colors.dart';
import '../widgets/avatar_utilisateur.dart';
import '../widgets/champ_texte.dart';
import '../widgets/titre_section.dart';
import 'bienvenue_screen.dart';

/// Édition des informations du profil et des préférences de vie.
class ModifierProfilScreen extends StatefulWidget {
  const ModifierProfilScreen({super.key});

  @override
  State<ModifierProfilScreen> createState() => _ModifierProfilScreenState();
}

class _ModifierProfilScreenState extends State<ModifierProfilScreen> {
  static const Profil _vide = Profil(
    prenom: '',
    nom: '',
    email: '',
    telephone: '',
    role: 'Colocataire',
  );

  late final Profil _initial = EtatApp.instance.profil ?? _vide;
  late final TextEditingController _prenom = TextEditingController(
    text: _initial.prenom,
  );
  late final TextEditingController _nom = TextEditingController(
    text: _initial.nom,
  );
  late final TextEditingController _email = TextEditingController(
    text: _initial.email,
  );
  late final TextEditingController _telephone = TextEditingController(
    text: _initial.telephone,
  );
  late final TextEditingController _aPropos = TextEditingController(
    text: _initial.aPropos,
  );
  late bool _nonFumeur = _initial.nonFumeur;
  late bool _animaux = _initial.animaux;
  late bool _visiteurs = _initial.visiteurs;
  late bool _visible = _initial.visible;
  final Map<String, String> _erreurs = <String, String>{};

  @override
  void dispose() {
    _prenom.dispose();
    _nom.dispose();
    _email.dispose();
    _telephone.dispose();
    _aPropos.dispose();
    super.dispose();
  }

  void _enregistrer() {
    final String email = _email.text.trim();
    final Map<String, String> erreurs = <String, String>{
      if (_prenom.text.trim().isEmpty) 'prenom': 'Obligatoire',
      if (!email.contains('@') || !email.contains('.'))
        'email': 'Adresse e-mail invalide.',
    };
    setState(() {
      _erreurs
        ..clear()
        ..addAll(erreurs);
    });
    if (erreurs.isNotEmpty) return;
    EtatApp.instance.mettreAJourProfil(
      _initial.copyWith(
        prenom: _prenom.text.trim(),
        nom: _nom.text.trim(),
        email: email,
        telephone: _telephone.text.trim(),
        aPropos: _aPropos.text.trim(),
        nonFumeur: _nonFumeur,
        animaux: _animaux,
        visiteurs: _visiteurs,
        visible: _visible,
      ),
    );
    afficherMessage(context, 'Profil enregistré');
    Navigator.of(context).maybePop();
  }

  Future<void> _changerMotDePasse() async {
    final String? nouveau = await demanderTexte(
      context,
      titre: 'Nouveau mot de passe',
      indice: 'Au moins 8 caractères',
      action: 'Valider',
      masquer: true,
    );
    if (!mounted || nouveau == null || nouveau.isEmpty) return;
    if (nouveau.length < 8) {
      afficherMessage(
        context,
        'Le mot de passe doit contenir au moins 8 caractères.',
      );
      return;
    }
    final AuthRepository? auth = EtatApp.instance.auth;
    if (auth != null) {
      try {
        await auth.updatePassword(nouveau);
      } on FirebaseAuthException catch (e) {
        if (mounted) afficherMessage(context, messageErreurAuth(e));
        return;
      }
    }
    if (mounted) afficherMessage(context, 'Mot de passe modifié');
  }

  Future<void> _supprimerCompte() async {
    final bool ok = await confirmer(
      context,
      titre: 'Supprimer mon compte ?',
      message:
          'Vos annonces, candidatures et messages seront définitivement '
          'supprimés. Cette action est irréversible.',
      action: 'Supprimer',
      dangereux: true,
    );
    if (!ok || !mounted) return;
    try {
      await EtatApp.instance.supprimerCompte();
    } on FirebaseAuthException catch (e) {
      if (mounted) afficherMessage(context, messageErreurAuth(e));
      return;
    }
    if (!mounted) return;
    afficherMessage(context, 'Compte supprimé');
    remplacerTout(context, const BienvenueScreen());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text('Modifier mon profil'),
        actions: <Widget>[
          TextButton(onPressed: _enregistrer, child: const Text('Enregistrer')),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: <Widget>[
          Center(
            child: Stack(
              children: <Widget>[
                AvatarUtilisateur(
                  nom: _initial.nomComplet.isEmpty ? '?' : _initial.nomComplet,
                  taille: 92,
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: GestureDetector(
                    onTap: () => afficherMessage(
                      context,
                      'Les photos de profil arriveront avec la version '
                      'connectée.',
                    ),
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: AppColors.sarcelle,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.creme, width: 2),
                      ),
                      child: const Icon(
                        Icons.camera_alt_rounded,
                        size: 15,
                        color: AppColors.creme,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const TitreSection(titre: 'Informations personnelles'),
          const SizedBox(height: 14),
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
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ChampTexte(
            libelle: 'Adresse e-mail',
            placeholder: 'awa.diallo@exemple.sn',
            icone: Icons.mail_outline_rounded,
            clavier: TextInputType.emailAddress,
            controleur: _email,
            erreur: _erreurs['email'],
            // L'e-mail est l'identifiant du compte Firebase : il ne se
            // modifie pas depuis ce formulaire.
            lectureSeule: EtatApp.instance.auth != null,
          ),
          const SizedBox(height: 18),
          ChampTexte(
            libelle: 'Téléphone',
            placeholder: '+221 77 000 00 00',
            icone: Icons.phone_outlined,
            clavier: TextInputType.phone,
            controleur: _telephone,
          ),
          const SizedBox(height: 18),
          ChampTexte(
            libelle: 'À propos de moi',
            placeholder:
                'Quelques mots sur votre rythme de vie, vos habitudes…',
            lignes: 4,
            controleur: _aPropos,
          ),
          const SizedBox(height: 26),
          const TitreSection(
            titre: 'Préférences de vie',
            sousTitre: 'Servent au matching avec les colocataires',
          ),
          const SizedBox(height: 14),
          _bascule(
            'Non-fumeur',
            _nonFumeur,
            (bool v) => setState(() => _nonFumeur = v),
          ),
          _bascule(
            'Accepte les animaux',
            _animaux,
            (bool v) => setState(() => _animaux = v),
          ),
          _bascule(
            'Accepte les visiteurs',
            _visiteurs,
            (bool v) => setState(() => _visiteurs = v),
          ),
          _bascule(
            'Profil visible dans la recherche',
            _visible,
            (bool v) => setState(() => _visible = v),
          ),
          const SizedBox(height: 26),
          const TitreSection(titre: 'Sécurité'),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: _changerMotDePasse,
            icon: const Icon(Icons.lock_outline_rounded, size: 18),
            label: const Text('Changer mon mot de passe'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _supprimerCompte,
            style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger),
            icon: const Icon(Icons.delete_outline_rounded, size: 18),
            label: const Text('Supprimer mon compte'),
          ),
        ],
      ),
    );
  }

  Widget _bascule(String libelle, bool valeur, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              libelle,
              style: const TextStyle(fontSize: 14, color: AppColors.texte),
            ),
          ),
          Switch(value: valeur, onChanged: onChanged),
        ],
      ),
    );
  }
}
