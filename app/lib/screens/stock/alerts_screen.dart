import 'package:material_ui/material_ui.dart';

import '../../models/product.dart';
import '../../services/firestore_service.dart';
import '../../utils/formatters.dart';
import '../../widgets/common.dart';
import 'movement_sheet.dart';

/// Alertes de stock : produits en rupture ou sous leur seuil d'alerte.
/// Un bouton permet d'approvisionner directement depuis la liste.
class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key, required this.db});

  final FirestoreService db;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Alertes de stock')),
      body: StreamBuilder<List<Product>>(
        stream: db.watchProducts(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          // Les plus urgents en premier (quantité la plus faible).
          final alerts = snapshot.data!.where((p) => p.isLowStock).toList()
            ..sort((a, b) => a.quantity.compareTo(b.quantity));

          if (alerts.isEmpty) {
            return const EmptyState(
              icon: Icons.verified_rounded,
              title: 'Aucune alerte',
              message: 'Tous vos produits sont au-dessus de leur seuil d\'alerte.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: alerts.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final p = alerts[i];
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
                  leading: ProductAvatar(product: p, size: 42),
                  title: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        StockBadge(product: p),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text('${formatQty(p.quantity)} / seuil ${formatQty(p.alertThreshold)}',
                              overflow: TextOverflow.ellipsis),
                        ),
                      ],
                    ),
                  ),
                  trailing: IconButton.filledTonal(
                    tooltip: 'Approvisionner',
                    icon: const Icon(Icons.add_rounded),
                    onPressed: () => showMovementSheet(context, db, p),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
