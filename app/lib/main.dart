// =============================================================================
//  StockNomade — Application de gestion de stock pour vendeurs ambulants
//  Mini-projet Flutter (FLT03) — LI3 Sciences Informatique, ESSTHS
//  Réalisé par : Koussay Jebali
// =============================================================================
//
//  Point d'entrée de l'application :
//    1. On initialise Firebase (obligatoire avant d'utiliser Auth/Firestore).
//    2. On lance MaterialApp avec un thème clair et un thème sombre.
//    3. AuthGate décide quel écran afficher : connexion OU application.
// =============================================================================

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'firebase_options.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home_shell.dart';
import 'theme/app_theme.dart';

/// Mode du thème (clair / sombre) partagé dans toute l'application.
/// Un ValueNotifier suffit ici : pas besoin d'une librairie de gestion d'état.
final ValueNotifier<ThemeMode> themeModeNotifier = ValueNotifier(ThemeMode.light);

Future<void> main() async {
  // Nécessaire quand on exécute du code asynchrone avant runApp().
  WidgetsFlutterBinding.ensureInitialized();

  // Connexion de l'application au projet Firebase.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Chargement des noms de jours/mois en français pour le formatage des dates.
  await initializeDateFormatting('fr_FR');

  // L'application est pensée pour un usage en mode portrait (téléphone).
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  runApp(const StockNomadeApp());
}

class StockNomadeApp extends StatelessWidget {
  const StockNomadeApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ValueListenableBuilder reconstruit l'application quand le thème change.
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeModeNotifier,
      builder: (context, mode, _) {
        return MaterialApp(
          title: 'StockNomade',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: mode,
          home: const AuthGate(),
        );
      },
    );
  }
}

/// AuthGate écoute l'état de connexion Firebase en temps réel :
///  - utilisateur connecté   -> HomeShell (application principale)
///  - utilisateur déconnecté -> LoginScreen
/// La session est conservée automatiquement par Firebase entre deux lancements.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Pendant la vérification de la session : écran de démarrage (splash).
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _SplashScreen();
        }
        final user = snapshot.data;
        if (user == null) return const LoginScreen();
        // La clé force la reconstruction complète si un autre compte se connecte.
        return HomeShell(key: ValueKey(user.uid), uid: user.uid);
      },
    );
  }
}

/// Écran d'accueil affiché au lancement (logo + chargement).
class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.brandGradient),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.storefront_rounded, size: 84, color: Colors.white),
              SizedBox(height: 16),
              Text(
                'StockNomade',
                style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 6),
              Text('Votre stock, partout avec vous', style: TextStyle(color: Colors.white70)),
              SizedBox(height: 28),
              CircularProgressIndicator(color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}
