import 'package:material_ui/material_ui.dart';

import '../../main.dart';
import '../../models/user_profile.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../stock/alerts_screen.dart';
import '../stock/movements_screen.dart';
import 'categories_screen.dart';
import 'profile_screen.dart';

/// Onglet "Plus" : profil, catégories, mouvements, alertes, paramètres.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key, required this.db});

  final FirestoreService db;

  void _open(BuildContext context, Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  Future<void> _loadDemo(BuildContext context) async {
    final ok = await confirmDialog(
      context,
      title: 'Charger les données de démonstration ?',
      message: 'Ajoute 11 produits et des ventes sur les 7 derniers jours pour tester le tableau de bord.',
      confirmLabel: 'Charger',
    );
    if (!ok || !context.mounted) return;
    try {
      await db.seedDemoData();
      if (context.mounted) showSnack(context, 'Données de démonstration chargées');
    } catch (e) {
      if (context.mounted) showSnack(context, cleanError(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Plus')),
      body: StreamBuilder<UserProfile>(
        stream: db.watchProfile(),
        builder: (context, snapshot) {
          final profile = snapshot.data;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              // ---- Carte profil ----
              Card(
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),
                  leading: CircleAvatar(
                    radius: 28,
                    backgroundColor: AppTheme.primary,
                    child: Text(
                      (profile?.fullName.isNotEmpty ?? false) ? profile!.fullName[0].toUpperCase() : '?',
                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                  ),
                  title: Text(profile?.fullName ?? '…', style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text([profile?.shopName ?? '', profile?.email ?? ''].where((s) => s.isNotEmpty).join('\n')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: profile == null ? null : () => _open(context, ProfileScreen(db: db, profile: profile)),
                ),
              ),
              const SectionTitle('Gestion'),
              Card(
                child: Column(
                  children: [
                    _item(context, Icons.category_outlined, 'Catégories', () => _open(context, CategoriesScreen(db: db))),
                    _item(context, Icons.swap_vert_rounded, 'Mouvements de stock',
                        () => _open(context, MovementsScreen(db: db))),
                    _item(context, Icons.warning_amber_rounded, 'Alertes de stock',
                        () => _open(context, AlertsScreen(db: db))),
                  ],
                ),
              ),
              const SectionTitle('Paramètres'),
              Card(
                child: Column(
                  children: [
                    // Le thème est global : themeModeNotifier est défini dans main.dart.
                    ValueListenableBuilder<ThemeMode>(
                      valueListenable: themeModeNotifier,
                      builder: (context, mode, _) => SwitchListTile(
                        secondary: const Icon(Icons.dark_mode_outlined),
                        title: const Text('Mode sombre'),
                        value: mode == ThemeMode.dark,
                        onChanged: (dark) => themeModeNotifier.value = dark ? ThemeMode.dark : ThemeMode.light,
                      ),
                    ),
                    _item(context, Icons.auto_awesome_outlined, 'Charger les données de démonstration',
                        () => _loadDemo(context)),
                    _item(context, Icons.info_outline_rounded, 'À propos', () {
                      showAboutDialog(
                        context: context,
                        applicationName: 'StockNomade',
                        applicationVersion: '1.0.0',
                        applicationIcon: const Icon(Icons.storefront_rounded, size: 40, color: AppTheme.primary),
                        children: const [
                          Text('Application de gestion de stock pour vendeurs ambulants.\n\n'
                              'Mini-projet Flutter FLT03 — LI3 Sciences Informatique, ESSTHS.\n'
                              'Réalisé par Koussay Jebali.\n'
                              'Technologies : Flutter, Dart, Firebase Auth, Cloud Firestore.'),
                        ],
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.danger,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () async {
                  final ok = await confirmDialog(context,
                      title: 'Se déconnecter ?', message: 'Vous devrez vous reconnecter pour accéder à vos données.',
                      confirmLabel: 'Déconnexion');
                  if (ok) await AuthService.signOut();
                },
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Se déconnecter'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _item(BuildContext context, IconData icon, String title, VoidCallback onTap) => ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      );
}
