import 'package:material_ui/material_ui.dart';

import '../../models/sale.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/common.dart';
import 'sale_detail_screen.dart';

/// Période de filtre de l'historique.
enum SalesPeriod { today, week, month, all }

/// Historique des ventes avec filtre par période et totaux.
class SalesHistoryScreen extends StatefulWidget {
  const SalesHistoryScreen({super.key, required this.db});

  final FirestoreService db;

  @override
  State<SalesHistoryScreen> createState() => _SalesHistoryScreenState();
}

class _SalesHistoryScreenState extends State<SalesHistoryScreen> {
  SalesPeriod _period = SalesPeriod.week;

  /// Date de début correspondant à la période choisie (null = tout l'historique).
  DateTime? get _since {
    final today = startOfDay(DateTime.now());
    return switch (_period) {
      SalesPeriod.today => today,
      SalesPeriod.week => today.subtract(const Duration(days: 6)),
      SalesPeriod.month => today.subtract(const Duration(days: 29)),
      SalesPeriod.all => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Historique des ventes')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SegmentedButton<SalesPeriod>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: SalesPeriod.today, label: Text('Jour')),
                ButtonSegment(value: SalesPeriod.week, label: Text('7 j')),
                ButtonSegment(value: SalesPeriod.month, label: Text('30 j')),
                ButtonSegment(value: SalesPeriod.all, label: Text('Tout')),
              ],
              selected: {_period},
              onSelectionChanged: (s) => setState(() => _period = s.first),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Sale>>(
              // La clé change avec la période : le StreamBuilder se réabonne.
              key: ValueKey(_period),
              stream: widget.db.watchSales(since: _since),
              builder: (context, snapshot) {
                if (snapshot.hasError) return Center(child: Text('Erreur : ${snapshot.error}'));
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final sales = snapshot.data!;
                if (sales.isEmpty) {
                  return const EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'Aucune vente sur cette période',
                    message: 'Les ventes validées dans l\'onglet « Vendre » apparaîtront ici.',
                  );
                }
                final revenue = sales.fold<double>(0, (s, e) => s + e.total);
                final profit = sales.fold<double>(0, (s, e) => s + e.profit);

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    // ---- Totaux de la période ----
                    Row(
                      children: [
                        Expanded(child: _Total(label: 'Chiffre d\'affaires', value: formatMoney(revenue), color: AppTheme.primary)),
                        const SizedBox(width: 12),
                        Expanded(child: _Total(label: 'Bénéfice', value: formatMoney(profit), color: AppTheme.success)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.all(6),
                      child: Text('${sales.length} vente(s)',
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                    ),
                    // ---- Liste des ventes ----
                    for (final sale in sales)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => SaleDetailScreen(db: widget.db, sale: sale)),
                            ),
                            leading: const CircleAvatar(child: Icon(Icons.receipt_rounded)),
                            title: Text(formatMoney(sale.total), style: const TextStyle(fontWeight: FontWeight.w800)),
                            subtitle: Text(
                              '${formatDateTime(sale.createdAt)}\n'
                              '${sale.items.map((i) => i.productName).join(', ')}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            isThreeLine: true,
                            trailing: Text('+${formatMoney(sale.profit)}',
                                style: const TextStyle(color: AppTheme.success, fontWeight: FontWeight.w700)),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.label, required this.value, required this.color});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }
}
