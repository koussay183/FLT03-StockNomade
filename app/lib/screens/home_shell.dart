import 'package:material_ui/material_ui.dart';

import '../services/firestore_service.dart';
import 'dashboard/dashboard_screen.dart';
import 'more/more_screen.dart';
import 'products/products_screen.dart';
import 'sales/new_sale_screen.dart';
import 'sales/sales_history_screen.dart';

/// Squelette de l'application une fois connecté :
/// une barre de navigation en bas avec 5 onglets.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.uid});

  final String uid; // identifiant Firebase de l'utilisateur connecté

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late final FirestoreService _db = FirestoreService(widget.uid);
  int _currentIndex = 0; // onglet affiché

  /// Permet aux écrans enfants de changer d'onglet (ex. bouton "Nouvelle vente").
  void _goToTab(int index) => setState(() => _currentIndex = index);

  @override
  Widget build(BuildContext context) {
    // IndexedStack garde les 5 écrans en mémoire : en changeant d'onglet,
    // on ne perd pas l'état (panier en cours, recherche…).
    final screens = [
      DashboardScreen(db: _db, onNavigate: _goToTab),
      ProductsScreen(db: _db),
      NewSaleScreen(db: _db),
      SalesHistoryScreen(db: _db),
      MoreScreen(db: _db),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _goToTab,
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.space_dashboard_outlined),
              selectedIcon: Icon(Icons.space_dashboard_rounded),
              label: 'Accueil'),
          NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined), selectedIcon: Icon(Icons.inventory_2_rounded), label: 'Produits'),
          NavigationDestination(
              icon: Icon(Icons.point_of_sale_outlined),
              selectedIcon: Icon(Icons.point_of_sale_rounded),
              label: 'Vendre'),
          NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long_rounded), label: 'Ventes'),
          NavigationDestination(icon: Icon(Icons.menu_rounded), selectedIcon: Icon(Icons.menu_open_rounded), label: 'Plus'),
        ],
      ),
    );
  }
}
