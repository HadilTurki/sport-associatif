import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Connexion avec email/mot de passe
  Future<bool> signIn(String email, String password) async {
    try {
      print('🔐 Tentative de connexion avec: $email');
      final UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      print('✅ Connexion réussie: ${result.user?.email}');
      return result.user != null;
    } on FirebaseAuthException catch (e) {
      print('❌ Erreur Firebase Auth: ${e.code} - ${e.message}');
      return false;
    } catch (e) {
      print('❌ Erreur inconnue lors de la connexion: $e');
      return false;
    }
  }

  // Inscription avec email/mot de passe
  Future<User?> registerWithEmail(String email, String password) async {
    try {
      print('📝 Tentative d\'inscription avec: $email');
      final UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      print('✅ Inscription réussie: ${result.user?.email}');
      return result.user;
    } on FirebaseAuthException catch (e) {
      print('❌ Erreur Firebase Auth: ${e.code} - ${e.message}');
      return null;
    } catch (e) {
      print('❌ Erreur inconnue lors de l\'inscription: $e');
      return null;
    }
  }

  // Déconnexion
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      print('✅ Déconnexion réussie');
    } catch (e) {
      print('❌ Erreur lors de la déconnexion: $e');
    }
  }

  // Réinitialiser mot de passe
  Future<bool> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      print('✅ Email de réinitialisation envoyé à: $email');
      return true;
    } on FirebaseAuthException catch (e) {
      print('❌ Erreur Firebase réinitialisation: ${e.code} - ${e.message}');
      return false;
    } catch (e) {
      print('❌ Erreur inconnue lors de la réinitialisation: $e');
      return false;
    }
  }

  // Mettre à jour le profil utilisateur
  Future<bool> updateUserProfile({String? displayName, String? photoURL}) async {
    try {
      if (displayName != null) {
        await _auth.currentUser?.updateDisplayName(displayName);
      }
      if (photoURL != null) {
        await _auth.currentUser?.updatePhotoURL(photoURL);
      }
      print('✅ Profil utilisateur mis à jour');
      return true;
    } catch (e) {
      print('❌ Erreur mise à jour profil: $e');
      return false;
    }
  }

  // Vérifier si l'email est vérifié
  bool get isEmailVerified => _auth.currentUser?.emailVerified ?? false;

  // Envoyer l'email de vérification
  Future<bool> sendEmailVerification() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
      print('✅ Email de vérification envoyé');
      return true;
    } catch (e) {
      print('❌ Erreur envoi vérification email: $e');
      return false;
    }
  }
}