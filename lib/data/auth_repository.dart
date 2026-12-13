import 'package:firebase_auth/firebase_auth.dart';

/// Encapsule Firebase Auth : les écrans ne manipulent pas le SDK directement.
class AuthRepository {
  /// Domaine des adresses techniques créées pour les comptes par téléphone.
  static const String domaineTelephone = 'tel.deukeundo.app';

  /// Transforme l'identifiant saisi (« E-mail ou téléphone ») en adresse
  /// e-mail Firebase.
  ///
  /// Une adresse e-mail est gardée telle quelle. Un numéro sénégalais
  /// (9 chiffres, avec ou sans +221) devient une adresse technique
  /// `221771234567@tel.deukeundo.app` : Firebase n'offre le mot de passe
  /// qu'avec un e-mail. Renvoie `null` si l'identifiant n'est ni l'un ni
  /// l'autre.
  static String? emailDepuisIdentifiant(String identifiant) {
    final String saisi = identifiant.trim();
    if (saisi.contains('@')) {
      final bool valide = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(saisi);
      return valide ? saisi.toLowerCase() : null;
    }
    String chiffres = saisi.replaceAll(RegExp(r'[\s.\-()]'), '');
    if (chiffres.startsWith('+')) chiffres = chiffres.substring(1);
    if (chiffres.startsWith('00')) chiffres = chiffres.substring(2);
    if (!RegExp(r'^\d+$').hasMatch(chiffres)) return null;
    if (chiffres.length == 9) chiffres = '221$chiffres';
    if (chiffres.length != 12 || !chiffres.startsWith('221')) return null;
    return '$chiffres@$domaineTelephone';
  }

  /// Numéro lisible (« +221 77 123 45 67 ») si l'identifiant est un
  /// téléphone, sinon chaîne vide.
  static String telephoneDepuisIdentifiant(String identifiant) {
    final String? email = emailDepuisIdentifiant(identifiant);
    if (email == null || !email.endsWith('@$domaineTelephone')) return '';
    final String c = email.substring(3, 12);
    return '+221 ${c.substring(0, 2)} ${c.substring(2, 5)} '
        '${c.substring(5, 7)} ${c.substring(7)}';
  }

  /// Vrai pour une adresse technique de compte par téléphone.
  static bool estAdresseTelephone(String email) =>
      email.endsWith('@$domaineTelephone');

  AuthRepository(this._auth);

  final FirebaseAuth _auth;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  /// Crée le compte puis enregistre le nom affiché (prénom + nom).
  Future<void> signUp(String email, String password, String fullName) async {
    final UserCredential result = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final User? user = result.user;
    if (user == null) throw StateError('Inscription sans utilisateur.');
    if (fullName.trim().isNotEmpty) {
      await user.updateDisplayName(fullName.trim());
    }
  }

  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Enregistre le nom affiché du compte connecté (« Prénom Nom »).
  Future<void> mettreAJourNom(String nomComplet) async {
    await _auth.currentUser?.updateDisplayName(nomComplet.trim());
  }

  Future<void> signOut() => _auth.signOut();

  /// Envoie l'e-mail Firebase pour choisir un nouveau mot de passe.
  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  /// Firebase exige une connexion récente : sinon `requires-recent-login`.
  Future<void> updatePassword(String newPassword) async {
    final User? user = _auth.currentUser;
    if (user == null) throw StateError('Aucun utilisateur connecté.');
    await user.updatePassword(newPassword);
  }

  /// Supprime définitivement le compte (connexion récente exigée).
  Future<void> deleteAccount() async {
    final User? user = _auth.currentUser;
    if (user == null) throw StateError('Aucun utilisateur connecté.');
    await user.delete();
  }
}

/// Message en français pour une erreur Firebase Auth.
String messageErreurAuth(FirebaseAuthException e) {
  switch (e.code) {
    case 'invalid-credential':
    case 'wrong-password':
    case 'user-not-found':
      return 'Identifiant ou mot de passe incorrect.';
    case 'invalid-email':
      return 'Adresse e-mail invalide.';
    case 'user-disabled':
      return 'Ce compte a été désactivé.';
    case 'email-already-in-use':
      return 'Un compte existe déjà avec cet e-mail ou ce numéro.';
    case 'weak-password':
      return 'Mot de passe trop faible (6 caractères minimum).';
    case 'too-many-requests':
      return 'Trop de tentatives. Réessayez dans quelques minutes.';
    case 'network-request-failed':
      return 'Pas de connexion Internet.';
    case 'requires-recent-login':
      return 'Par sécurité, déconnectez-vous puis reconnectez-vous avant '
          'cette action.';
    case 'operation-not-allowed':
      return 'Ce mode de connexion n’est pas activé sur Firebase.';
    default:
      return e.message ?? 'Erreur : ${e.code}';
  }
}
