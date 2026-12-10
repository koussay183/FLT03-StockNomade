// Configuration Firebase du projet « StockNomade » (projet Firebase : stocknomade-74e75).
//
// Ces valeurs identifient le projet Firebase auquel l'application se connecte.
// Remarque : une clé d'API Firebase n'est PAS un secret ; la sécurité des
// données est assurée par l'authentification + les règles Firestore
// (voir firestore.rules : chaque vendeur n'accède qu'à ses propres données).
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class DefaultFirebaseOptions {
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDApqSBgsoaLjumUEIoNuiCWuLlxuc0HW4',
    appId: '1:725645754965:android:5950ae7d021befd5db8adc',
    messagingSenderId: '725645754965',
    projectId: 'stocknomade-74e75',
    storageBucket: 'stocknomade-74e75.firebasestorage.app',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCsi1i2CmlVA9kTiKnu7pTBqGTgtSAjfqM',
    appId: '1:725645754965:web:37a45985ac10c8d6db8adc',
    messagingSenderId: '725645754965',
    projectId: 'stocknomade-74e75',
    authDomain: 'stocknomade-74e75.firebaseapp.com',
    storageBucket: 'stocknomade-74e75.firebasestorage.app',
  );

  /// Choix automatique de la configuration selon la plateforme :
  /// Android (cible principale) ou Web (démonstration dans un navigateur).
  static FirebaseOptions get currentPlatform => kIsWeb ? web : android;
}
