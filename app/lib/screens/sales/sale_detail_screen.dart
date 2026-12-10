import 'package:material_ui/material_ui.dart';

import '../../models/sale.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/common.dart';

/// Détail d'une vente (le "ticket") avec possibilité d'annulation.
class SaleDetailScreen extends StatelessWidget {
  const SaleDetailScreen({super.key, required this.db, required this.sale});

  final FirestoreService db;
  final Sale sale;

  Future<void> _cancel(BuildContext context) async {
    final ok = await confirmDialog(
      context,
      title: 'Annuler cette vente ?',
      message: 'Les produits seront remis en stock et la vente sera supprimée de l\'historique.',
      confirmLabel: 'Annuler la vente',
    );
    if (!ok || !context.mounted) return;
    try {
      await db.cancelSale(sale);
      if (!context.mounted) return;
      Navigator.pop(context);
      showSnack(context, 'Vente annulée, stock rétabli');
    } catch (e) {
      if (context.mounted) showSnack(context, cleanError(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Détail de la vente')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Icon(Icons.receipt_long_rounded, size: 48, color: AppTheme.primary),
                  const SizedBox(height: 8),
                  Text(formatMoney(sale.total), style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
                  Text(formatDateTime(sale.createdAt), style: TextStyle(color: scheme.onSurfaceVariant)),
                  const SizedBox(height: 4),
                  Text('Ticket n° ${sale.id.substring(0, 6).toUpperCase()}',
                      style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12)),
                  const Divider(height: 32),
                  // Une ligne par produit vendu.
                  for (final item in sale.items)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.productName, style: const TextStyle(fontWeight: FontWeight.w600)),
                                Text('${formatQty(item.quantity)} × ${formatMoney(item.unitPrice)}',
                                    style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13)),
                              ],
                            ),
                          ),
                          Text(formatMoney(item.subtotal), style: const TextStyle(fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  const Divider(height: 28),
                  _row('Articles', formatQty(sale.itemCount)),
                  _row('Total', formatMoney(sale.total), bold: true),
                  _row('Bénéfice', formatMoney(sale.profit), color: AppTheme.success),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.danger,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () => _cancel(context),
            icon: const Icon(Icons.undo_rounded),
            label: const Text('Annuler la vente'),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false, Color? color}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            Expanded(child: Text(label, style: TextStyle(fontWeight: bold ? FontWeight.w800 : null))),
            Text(value,
                style: TextStyle(fontWeight: bold ? FontWeight.w900 : FontWeight.w600, fontSize: bold ? 18 : 15, color: color)),
          ],
        ),
      );
}
