import 'package:material_ui/material_ui.dart';

import '../../models/product.dart';
import '../../models/sale.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/common.dart';

/// Écran "caisse" : le vendeur touche les produits pour les ajouter au panier,
/// ajuste les quantités, puis valide la vente.
/// La validation appelle FirestoreService.createSale (transaction : le stock
/// est vérifié puis diminué automatiquement).
class NewSaleScreen extends StatefulWidget {
  const NewSaleScreen({super.key, required this.db});

  final FirestoreService db;

  @override
  State<NewSaleScreen> createState() => _NewSaleScreenState();
}

class _NewSaleScreenState extends State<NewSaleScreen> {
  /// Le panier : identifiant du produit -> quantité choisie.
  final Map<String, double> _cart = {};
  String _search = '';
  bool _saving = false;

  // ---- Gestion du panier ------------------------------------------------------

  void _add(Product p) {
    final current = _cart[p.id] ?? 0;
    if (current + 1 > p.quantity) {
      showSnack(context, 'Stock insuffisant pour « ${p.name} »', error: true);
      return;
    }
    setState(() => _cart[p.id] = current + 1);
  }

  void _remove(Product p) {
    final current = _cart[p.id] ?? 0;
    setState(() {
      if (current <= 1) {
        _cart.remove(p.id);
      } else {
        _cart[p.id] = current - 1;
      }
    });
  }

  double _total(List<Product> products) =>
      products.where((p) => _cart.containsKey(p.id)).fold(0, (sum, p) => sum + p.sellPrice * _cart[p.id]!);

  // ---- Validation -------------------------------------------------------------

  Future<void> _checkout() async {
    setState(() => _saving = true);
    try {
      final sale = await widget.db.createSale(Map.of(_cart));
      if (!mounted) return;
      setState(() => _cart.clear());
      await _showReceipt(sale);
    } catch (e) {
      if (mounted) showSnack(context, cleanError(e), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Petit "ticket" de confirmation affiché après la vente.
  Future<void> _showReceipt(Sale sale) => showDialog(
        context: context,
        builder: (context) => AlertDialog(
          icon: const Icon(Icons.check_circle_rounded, color: AppTheme.success, size: 56),
          title: const Text('Vente enregistrée'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final item in sale.items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Expanded(child: Text('${formatQty(item.quantity)} × ${item.productName}')),
                      Text(formatMoney(item.subtotal)),
                    ],
                  ),
                ),
              const Divider(height: 24),
              Row(children: [
                const Expanded(child: Text('Total', style: TextStyle(fontWeight: FontWeight.w800))),
                Text(formatMoney(sale.total), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
              ]),
              const SizedBox(height: 4),
              Row(children: [
                const Expanded(child: Text('Bénéfice')),
                Text(formatMoney(sale.profit), style: const TextStyle(color: AppTheme.success)),
              ]),
            ],
          ),
          actions: [
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 46)),
              onPressed: () => Navigator.pop(context),
              child: const Text('Nouvelle vente'),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvelle vente'),
        actions: [
          if (_cart.isNotEmpty)
            TextButton.icon(
              onPressed: () => setState(() => _cart.clear()),
              icon: const Icon(Icons.remove_shopping_cart_outlined),
              label: const Text('Vider'),
            ),
        ],
      ),
      body: StreamBuilder<List<Product>>(
        stream: widget.db.watchProducts(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final products = snapshot.data!;
          if (products.isEmpty) {
            return const EmptyState(
              icon: Icons.point_of_sale_outlined,
              title: 'Aucun produit à vendre',
              message: 'Ajoutez d\'abord des produits dans l\'onglet « Produits ».',
            );
          }

          final query = _search.toLowerCase();
          final visible = products
              .where((p) => query.isEmpty || p.name.toLowerCase().contains(query) || p.barcode.contains(query))
              .toList();
          final cartProducts = products.where((p) => _cart.containsKey(p.id)).toList();
          final total = _total(products);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: const InputDecoration(
                    hintText: 'Rechercher (nom ou code-barres)',
                    prefixIcon: Icon(Icons.search_rounded),
                    contentPadding: EdgeInsets.symmetric(vertical: 4),
                  ),
                ),
              ),

              // ---- Grille des produits (toucher = ajouter au panier) ----
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.05,
                  ),
                  itemCount: visible.length,
                  itemBuilder: (context, i) {
                    final p = visible[i];
                    return _ProductTile(
                      product: p,
                      inCart: _cart[p.id] ?? 0,
                      onAdd: () => _add(p),
                      onRemove: () => _remove(p),
                    );
                  },
                ),
              ),

              // ---- Récapitulatif du panier + bouton de validation ----
              if (_cart.isNotEmpty)
                _CartSummary(
                  lines: [for (final p in cartProducts) (p, _cart[p.id]!)],
                  total: total,
                  saving: _saving,
                  onCheckout: _checkout,
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.product, required this.inCart, required this.onAdd, required this.onRemove});

  final Product product;
  final double inCart;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final selected = inCart > 0;
    final disabled = product.isOutOfStock;
    return Opacity(
      opacity: disabled ? 0.45 : 1,
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: selected ? scheme.primary : Colors.transparent, width: 2),
        ),
        child: InkWell(
          onTap: disabled ? null : onAdd,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ProductAvatar(product: product, size: 38),
                    const Spacer(),
                    if (selected)
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: scheme.primary,
                        child: Text(formatQty(inCart),
                            style: TextStyle(color: scheme.onPrimary, fontSize: 12, fontWeight: FontWeight.w800)),
                      ),
                  ],
                ),
                const Spacer(),
                Text(product.name,
                    maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(formatMoney(product.sellPrice),
                          style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w800)),
                    ),
                    if (selected)
                      InkWell(
                        onTap: onRemove,
                        borderRadius: BorderRadius.circular(20),
                        child: const Padding(padding: EdgeInsets.all(2), child: Icon(Icons.remove_circle_outline, size: 22)),
                      ),
                  ],
                ),
                Text(disabled ? 'Rupture de stock' : 'Stock : ${formatQty(product.quantity - inCart)} ${product.unit}',
                    style: TextStyle(fontSize: 12, color: disabled ? AppTheme.danger : scheme.onSurfaceVariant)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CartSummary extends StatelessWidget {
  const _CartSummary({required this.lines, required this.total, required this.saving, required this.onCheckout});

  final List<(Product, double)> lines; // (produit, quantité) — un "record" Dart
  final double total;
  final bool saving;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final count = lines.fold<double>(0, (s, l) => s + l.$2);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 16, offset: const Offset(0, -4))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Détail compact des lignes du panier.
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 110),
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final (product, qty) in lines)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text('${formatQty(qty)} × ${product.name}',
                              maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                        Text(formatMoney(qty * product.sellPrice), style: TextStyle(color: scheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 18),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${formatQty(count)} article(s)', style: TextStyle(color: scheme.onSurfaceVariant)),
                    Text(formatMoney(total), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                  ],
                ),
              ),
              SizedBox(
                width: 170,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: AppTheme.success),
                  onPressed: saving ? null : onCheckout,
                  icon: saving
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5))
                      : const Icon(Icons.check_rounded),
                  label: const Text('Valider'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
