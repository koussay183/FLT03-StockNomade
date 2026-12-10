import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/product.dart';
import '../../models/sale.dart';
import '../../models/user_profile.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/common.dart';
import '../stock/alerts_screen.dart';

/// Tableau de bord : vue d'ensemble de l'activité du vendeur.
///  - chiffre d'affaires, bénéfice et nombre de ventes du jour
///  - valeur du stock et nombre d'alertes
///  - graphique des ventes des 7 derniers jours
///  - produits les plus vendus et produits à réapprovisionner
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.db, required this.onNavigate});

  final FirestoreService db;
  final void Function(int tabIndex) onNavigate;

  @override
  Widget build(BuildContext context) {
    final weekStart = startOfDay(DateTime.now()).subtract(const Duration(days: 6));

    // 3 flux Firestore imbriqués : profil, produits, ventes des 7 derniers jours.
    // Chaque StreamBuilder reconstruit l'écran dès qu'une donnée change.
    return StreamBuilder<UserProfile>(
      stream: db.watchProfile(),
      builder: (context, profileSnap) {
        return StreamBuilder<List<Product>>(
          stream: db.watchProducts(),
          builder: (context, productSnap) {
            return StreamBuilder<List<Sale>>(
              stream: db.watchSales(since: weekStart),
              builder: (context, salesSnap) {
                if (!productSnap.hasData || !salesSnap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                return _DashboardBody(
                  db: db,
                  profile: profileSnap.data,
                  products: productSnap.data!,
                  weekSales: salesSnap.data!,
                  onNavigate: onNavigate,
                );
              },
            );
          },
        );
      },
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({
    required this.db,
    required this.profile,
    required this.products,
    required this.weekSales,
    required this.onNavigate,
  });

  final FirestoreService db;
  final UserProfile? profile;
  final List<Product> products;
  final List<Sale> weekSales;
  final void Function(int) onNavigate;

  @override
  Widget build(BuildContext context) {
    // ---- Calcul des indicateurs (KPI) ----------------------------------------
    final today = startOfDay(DateTime.now());
    final todaySales = weekSales.where((s) => !s.createdAt.isBefore(today)).toList();
    final todayRevenue = todaySales.fold<double>(0, (sum, s) => sum + s.total);
    final todayProfit = todaySales.fold<double>(0, (sum, s) => sum + s.profit);
    final stockValue = products.fold<double>(0, (sum, p) => sum + p.stockValue);
    final lowStock = products.where((p) => p.isLowStock).toList()
      ..sort((a, b) => a.quantity.compareTo(b.quantity));

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          _Header(profile: profile, todayRevenue: todayRevenue, onNewSale: () => onNavigate(2)),
          const SizedBox(height: 14),

          // ---- Grille de 4 indicateurs ----
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.45,
            children: [
              StatCard(
                icon: Icons.trending_up_rounded,
                label: 'Bénéfice du jour',
                value: formatMoney(todayProfit),
                color: AppTheme.success,
              ),
              StatCard(
                icon: Icons.receipt_rounded,
                label: 'Ventes du jour',
                value: '${todaySales.length}',
                color: AppTheme.primary,
                onTap: () => onNavigate(3),
              ),
              StatCard(
                icon: Icons.inventory_rounded,
                label: 'Valeur du stock',
                value: formatMoney(stockValue),
                color: const Color(0xFF8B5CF6),
                onTap: () => onNavigate(1),
              ),
              StatCard(
                icon: Icons.warning_amber_rounded,
                label: 'Alertes de stock',
                value: '${lowStock.length}',
                color: lowStock.isEmpty ? AppTheme.success : AppTheme.danger,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AlertsScreen(db: db)),
                ),
              ),
            ],
          ),

          const SectionTitle('Chiffre d\'affaires — 7 derniers jours'),
          _WeekChart(sales: weekSales),

          const SectionTitle('Top produits de la semaine'),
          _TopProducts(sales: weekSales),

          SectionTitle(
            'À réapprovisionner',
            trailing: lowStock.isEmpty
                ? null
                : TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => AlertsScreen(db: db)),
                    ),
                    child: const Text('Tout voir'),
                  ),
          ),
          if (lowStock.isEmpty)
            const Card(
              child: ListTile(
                leading: Icon(Icons.check_circle_rounded, color: AppTheme.success),
                title: Text('Tout est en ordre'),
                subtitle: Text('Aucun produit sous le seuil d\'alerte.'),
              ),
            )
          else
            Card(
              child: Column(
                children: [
                  for (final p in lowStock.take(3))
                    ListTile(
                      leading: ProductAvatar(product: p, size: 40),
                      title: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text('Reste ${formatQty(p.quantity)} ${p.unit} · seuil ${formatQty(p.alertThreshold)}'),
                      trailing: StockBadge(product: p),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// En-tête en dégradé : salutation + chiffre d'affaires du jour + bouton vente.
class _Header extends StatelessWidget {
  const _Header({required this.profile, required this.todayRevenue, required this.onNewSale});

  final UserProfile? profile;
  final double todayRevenue;
  final VoidCallback onNewSale;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppTheme.brandGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: AppTheme.primary.withValues(alpha: 0.35), blurRadius: 18, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Bonjour, ${profile?.firstName ?? ''}',
              style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
          if ((profile?.shopName ?? '').isNotEmpty)
            Text(profile!.shopName, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 18),
          const Text('Chiffre d\'affaires aujourd\'hui', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 4),
          Text(formatMoney(todayRevenue),
              style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900)),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppTheme.primary,
              minimumSize: const Size.fromHeight(46),
            ),
            onPressed: onNewSale,
            icon: const Icon(Icons.add_shopping_cart_rounded),
            label: const Text('Nouvelle vente'),
          ),
        ],
      ),
    );
  }
}

/// Histogramme du chiffre d'affaires par jour (librairie fl_chart).
class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.sales});

  final List<Sale> sales;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final today = startOfDay(DateTime.now());

    // 7 jours : de J-6 à aujourd'hui. On additionne le total des ventes par jour.
    final days = List.generate(7, (i) => today.subtract(Duration(days: 6 - i)));
    final totals = days.map((day) {
      final next = day.add(const Duration(days: 1));
      return sales
          .where((s) => !s.createdAt.isBefore(day) && s.createdAt.isBefore(next))
          .fold<double>(0, (sum, s) => sum + s.total);
    }).toList();
    final maxY = totals.fold<double>(0, (m, v) => v > m ? v : m);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 20, 16, 10),
        child: SizedBox(
          height: 190,
          child: BarChart(
            BarChartData(
              maxY: maxY == 0 ? 10 : maxY * 1.2,
              gridData: FlGridData(
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) => FlLine(color: scheme.outlineVariant.withValues(alpha: 0.5), strokeWidth: 1),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 36,
                    getTitlesWidget: (value, meta) => Text(
                      value.toInt().toString(),
                      style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) => Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        formatWeekday(days[value.toInt()]),
                        style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                      ),
                    ),
                  ),
                ),
              ),
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipItem: (group, groupIndex, rod, rodIndex) => BarTooltipItem(
                    formatMoney(rod.toY),
                    const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              barGroups: [
                for (var i = 0; i < 7; i++)
                  BarChartGroupData(x: i, barRods: [
                    BarChartRodData(
                      toY: totals[i],
                      width: 22,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                      // Aujourd'hui en orange, les autres jours en bleu.
                      color: i == 6 ? AppTheme.accent : AppTheme.primary,
                    ),
                  ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Classement des 5 produits les plus vendus (en quantité) sur la semaine.
class _TopProducts extends StatelessWidget {
  const _TopProducts({required this.sales});

  final List<Sale> sales;

  @override
  Widget build(BuildContext context) {
    // Regroupement : nom du produit -> quantité totale vendue.
    final quantities = <String, double>{};
    final revenues = <String, double>{};
    for (final sale in sales) {
      for (final item in sale.items) {
        quantities[item.productName] = (quantities[item.productName] ?? 0) + item.quantity;
        revenues[item.productName] = (revenues[item.productName] ?? 0) + item.subtotal;
      }
    }
    final ranking = quantities.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    if (ranking.isEmpty) {
      return const Card(
        child: ListTile(
          leading: Icon(Icons.bar_chart_rounded),
          title: Text('Pas encore de ventes cette semaine'),
        ),
      );
    }

    final best = ranking.first.value;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            for (final (index, entry) in ranking.take(5).indexed)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: index == 0 ? AppTheme.accent : Theme.of(context).colorScheme.surfaceContainerHighest,
                      child: Text('${index + 1}',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: index == 0 ? Colors.white : null)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(entry.key, maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          // Barre de progression relative au meilleur produit.
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(value: entry.value / best, minHeight: 6),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('${formatQty(entry.value)} vendus', style: const TextStyle(fontWeight: FontWeight.w700)),
                        Text(formatMoney(revenues[entry.key] ?? 0),
                            style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
