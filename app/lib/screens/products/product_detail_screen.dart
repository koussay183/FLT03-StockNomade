import 'package:material_ui/material_ui.dart';

import '../../models/product.dart';
import '../../models/stock_movement.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/common.dart';
import '../stock/movement_sheet.dart';
import 'product_form_screen.dart';

/// Fiche détaillée d'un produit : informations, marge, actions et historique.
class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.db, required this.productId});

  final FirestoreService db;
  final String productId;

  Future<void> _delete(BuildContext context, Product p) async {
    final ok = await confirmDialog(context,
        title: 'Supprimer le produit ?',
        message: '« ${p.name} » sera supprimé définitivement. L\'historique des ventes est conservé.',
        confirmLabel: 'Supprimer');
    if (!ok || !context.mounted) return;
    await db.deleteProduct(p.id);
    if (!context.mounted) return;
    Navigator.pop(context);
    showSnack(context, 'Produit supprimé');
  }

  @override
  Widget build(BuildContext context) {
    // On écoute CE produit : après un approvisionnement, la quantité se met à jour seule.
    return StreamBuilder<Product?>(
      stream: db.watchProduct(productId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final p = snapshot.data;
        if (p == null) {
          return Scaffold(appBar: AppBar(), body: const EmptyState(icon: Icons.delete_outline, title: 'Produit supprimé'));
        }
        final scheme = Theme.of(context).colorScheme;
        final marginPercent = p.buyPrice == 0 ? 0 : (p.unitMargin / p.buyPrice * 100);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Fiche produit'),
            actions: [
              IconButton(
                tooltip: 'Modifier',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ProductFormScreen(db: db, product: p)),
                ),
              ),
              IconButton(
                tooltip: 'Supprimer',
                icon: const Icon(Icons.delete_outline, color: AppTheme.danger),
                onPressed: () => _delete(context, p),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ---- En-tête ----
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      ProductAvatar(product: p, size: 64),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 2),
                            Text(p.category, style: TextStyle(color: scheme.onSurfaceVariant)),
                            const SizedBox(height: 8),
                            StockBadge(product: p),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ---- Chiffres clés ----
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.6,
                children: [
                  StatCard(
                      icon: Icons.inventory_2_outlined,
                      label: 'En stock (seuil ${formatQty(p.alertThreshold)})',
                      value: '${formatQty(p.quantity)} ${p.unit}',
                      color: p.isLowStock ? AppTheme.danger : AppTheme.primary),
                  StatCard(
                      icon: Icons.sell_outlined,
                      label: 'Prix de vente',
                      value: formatMoney(p.sellPrice),
                      color: AppTheme.accent),
                  StatCard(
                      icon: Icons.shopping_bag_outlined,
                      label: 'Prix d\'achat',
                      value: formatMoney(p.buyPrice),
                      color: const Color(0xFF8B5CF6)),
                  StatCard(
                      icon: Icons.trending_up_rounded,
                      label: 'Marge unitaire (${marginPercent.toStringAsFixed(0)} %)',
                      value: formatMoney(p.unitMargin),
                      color: p.unitMargin >= 0 ? AppTheme.success : AppTheme.danger),
                ],
              ),
              if (p.barcode.isNotEmpty) ...[
                const SizedBox(height: 12),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.qr_code_2_rounded),
                    title: const Text('Code-barres'),
                    subtitle: Text(p.barcode),
                  ),
                ),
              ],
              const SizedBox(height: 16),

              // ---- Actions sur le stock ----
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: AppTheme.success),
                      onPressed: () => showMovementSheet(context, db, p),
                      icon: const Icon(Icons.add_box_outlined),
                      label: const Text('Approvisionner'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () => showMovementSheet(context, db, p, initialType: MovementType.sortie),
                      icon: const Icon(Icons.indeterminate_check_box_outlined),
                      label: const Text('Sortie'),
                    ),
                  ),
                ],
              ),

              // ---- Historique de ce produit ----
              const SectionTitle('Historique du stock'),
              StreamBuilder<List<StockMovement>>(
                stream: db.watchMovements(),
                builder: (context, snap) {
                  if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                  // Filtre côté application : pas besoin d'index Firestore composite.
                  final moves = (snap.data ?? []).where((m) => m.productId == p.id).take(15).toList();
                  if (moves.isEmpty) {
                    return const Card(child: ListTile(title: Text('Aucun mouvement enregistré')));
                  }
                  return Card(
                    child: Column(
                      children: [for (final m in moves) MovementTile(movement: m, showProduct: false)],
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Ligne d'historique (réutilisée dans l'écran "Mouvements de stock").
class MovementTile extends StatelessWidget {
  const MovementTile({super.key, required this.movement, this.showProduct = true});

  final StockMovement movement;
  final bool showProduct;

  @override
  Widget build(BuildContext context) {
    final m = movement;
    final color = switch (m.type) {
      MovementType.entree => AppTheme.success,
      MovementType.sortie => AppTheme.danger,
      MovementType.vente => AppTheme.primary,
    };
    final icon = switch (m.type) {
      MovementType.entree => Icons.south_west_rounded,
      MovementType.sortie => Icons.delete_sweep_outlined,
      MovementType.vente => Icons.shopping_cart_checkout_rounded,
    };
    return ListTile(
      leading: CircleAvatar(backgroundColor: color.withValues(alpha: 0.14), child: Icon(icon, color: color, size: 20)),
      title: Text(showProduct ? m.productName : m.type.label, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text([
        if (showProduct) m.type.label,
        formatDateTime(m.createdAt),
        if (m.note.isNotEmpty && m.note != 'Vente') m.note,
      ].join(' · ')),
      trailing: Text(
        '${m.isIncoming ? '+' : '−'}${formatQty(m.quantity)}',
        style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 16),
      ),
    );
  }
}
