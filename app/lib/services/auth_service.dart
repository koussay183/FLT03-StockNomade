import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Service d'authentification : regroupe TOUS les appels à Firebase Auth.
/// Les écrans n'appellent jamais Firebase directement : ils passent par ici.
class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Connexion avec e-mail + mot de passe.
  static Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
  }

  /// Inscription : 1) création du compte Firebase Auth
  ///               2) création du profil dans Firestore (users/{uid})
  static Future<void> register({
    required String fullName,
    required String shopName,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final uid = credential.user!.uid;

    await _db.collection('users').doc(uid).set({
      'fullName': fullName.trim(),
      'shopName': shopName.trim(),
      'email': email.trim(),
      'phone': '',
      'zone': '',
      'createdAt': FieldValue.serverTimestamp(),
    });

    // Catégories proposées par défaut pour démarrer rapidement.
    final batch = _db.batch();
    for (final name in ['Boissons', 'Snacks', 'Fruits & légumes', 'Accessoires']) {
      batch.set(_db.collection('users').doc(uid).collection('categories').doc(), {
        'name': name,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  /// Envoie un e-mail de réinitialisation du mot de passe.
  static Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  /// Déconnexion : AuthGate (main.dart) affichera alors l'écran de connexion.
  static Future<void> signOut() => _auth.signOut();

  /// Traduit les codes d'erreur Firebase en messages clairs (en français).
  static String errorMessage(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'Adresse e-mail invalide.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'E-mail ou mot de passe incorrect.';
        case 'email-already-in-use':
          return 'Un compte existe déjà avec cet e-mail.';
        case 'weak-password':
          return 'Mot de passe trop faible (6 caractères minimum).';
        case 'too-many-requests':
          return 'Trop de tentatives. Réessayez dans quelques minutes.';
        case 'network-request-failed':
          return 'Pas de connexion Internet.';
      }
      return error.message ?? 'Erreur d\'authentification.';
    }
    return 'Une erreur est survenue. Réessayez.';
  }
}
