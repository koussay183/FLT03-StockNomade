import 'package:material_ui/material_ui.dart';

import '../../models/product.dart';
import '../../services/firestore_service.dart';
import '../../utils/formatters.dart';
import '../../widgets/common.dart';
import 'product_detail_screen.dart';
import 'product_form_screen.dart';

/// Liste des produits avec recherche par nom/code-barres et filtre par catégorie.
class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key, required this.db});

  final FirestoreService db;

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  String _search = ''; // texte de recherche
  String? _category; // null = toutes les catégories

  /// Filtrage côté application (la liste d'un vendeur reste petite).
  List<Product> _filter(List<Product> products) {
    final query = _search.toLowerCase().trim();
    return products.where((p) {
      final matchesSearch = query.isEmpty || p.name.toLowerCase().contains(query) || p.barcode.contains(query);
      final matchesCategory = _category == null || p.category == _category;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  void _openForm() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ProductFormScreen(db: widget.db)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Produits')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Ajouter'),
      ),
      body: StreamBuilder<List<Product>>(
        stream: widget.db.watchProducts(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('Erreur : ${snapshot.error}'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final all = snapshot.data!;
          if (all.isEmpty) {
            return EmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'Aucun produit pour le moment',
              message: 'Ajoutez votre premier produit, ou chargez les données de démonstration depuis l\'onglet « Plus ».',
              action: FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size(200, 48)),
                onPressed: _openForm,
                icon: const Icon(Icons.add),
                label: const Text('Ajouter un produit'),
              ),
            );
          }

          // Catégories présentes, pour les puces de filtre.
          final categories = all.map((p) => p.category).toSet().toList()..sort();
          final filtered = _filter(all);

          return Column(
            children: [
              // ---- Barre de recherche ----
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: TextField(
                  onChanged: (value) => setState(() => _search = value),
                  decoration: const InputDecoration(
                    hintText: 'Rechercher un produit ou un code-barres',
                    prefixIcon: Icon(Icons.search_rounded),
                    contentPadding: EdgeInsets.symmetric(vertical: 4),
                  ),
                ),
              ),
              // ---- Filtres par catégorie (défilement horizontal) ----
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    _chip('Tous (${all.length})', _category == null, () => setState(() => _category = null)),
                    for (final c in categories) _chip(c, _category == c, () => setState(() => _category = c)),
                  ],
                ),
              ),
              // ---- Liste ----
              Expanded(
                child: filtered.isEmpty
                    ? const EmptyState(icon: Icons.search_off_rounded, title: 'Aucun résultat')
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, i) => _ProductCard(product: filtered[i], db: widget.db),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: ChoiceChip(label: Text(label), selected: selected, onSelected: (_) => onTap()),
      );
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product, required this.db});

  final Product product;
  final FirestoreService db;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ProductDetailScreen(db: db, productId: product.id)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ProductAvatar(product: product),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 2),
                    Text(product.category, style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13)),
                    const SizedBox(height: 6),
                    StockBadge(product: product),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(formatMoney(product.sellPrice), style: const TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text('${formatQty(product.quantity)} ${product.unit}',
                      style: TextStyle(color: scheme.onSurfaceVariant)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
