import 'package:firebase_auth/firebase_auth.dart';

/// Encapsule Firebase Auth : les écrans ne manipulent pas le SDK directement.
class AuthRepository {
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
      return 'E-mail ou mot de passe incorrect.';
    case 'invalid-email':
      return 'Adresse e-mail invalide.';
    case 'user-disabled':
      return 'Ce compte a été désactivé.';
    case 'email-already-in-use':
      return 'Un compte existe déjà avec cette adresse e-mail.';
    case 'weak-password':
      return 'Mot de passe trop faible.';
    case 'too-many-requests':
      return 'Trop de tentatives. Réessayez dans quelques minutes.';
    case 'network-request-failed':
      return 'Pas de connexion Internet.';
    case 'requires-recent-login':
      return 'Par sécurité, déconnectez-vous puis reconnectez-vous avant '
          'cette action.';
    case 'operation-not-allowed':
      return 'La connexion par e-mail n’est pas activée sur Firebase.';
    default:
      return e.message ?? 'Erreur : ${e.code}';
  }
}
