import 'package:material_ui/material_ui.dart';

import '../../models/stock_movement.dart';
import '../../services/firestore_service.dart';
import '../../widgets/common.dart';
import '../products/product_detail_screen.dart';

/// Journal de tous les mouvements de stock (approvisionnements, sorties, ventes).
class MovementsScreen extends StatefulWidget {
  const MovementsScreen({super.key, required this.db});

  final FirestoreService db;

  @override
  State<MovementsScreen> createState() => _MovementsScreenState();
}

class _MovementsScreenState extends State<MovementsScreen> {
  MovementType? _filter; // null = tous les types

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mouvements de stock')),
      body: StreamBuilder<List<StockMovement>>(
        stream: widget.db.watchMovements(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final moves = snapshot.data!.where((m) => _filter == null || m.type == _filter).toList();

          return Column(
            children: [
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    _chip('Tous', null),
                    for (final t in MovementType.values) _chip(t.label, t),
                  ],
                ),
              ),
              Expanded(
                child: moves.isEmpty
                    ? const EmptyState(icon: Icons.swap_vert_rounded, title: 'Aucun mouvement')
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(8, 4, 8, 24),
                        itemCount: moves.length,
                        separatorBuilder: (_, _) => const Divider(height: 1, indent: 72),
                        itemBuilder: (context, i) => InkWell(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProductDetailScreen(db: widget.db, productId: moves[i].productId),
                            ),
                          ),
                          child: MovementTile(movement: moves[i]),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _chip(String label, MovementType? type) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: ChoiceChip(
          label: Text(label),
          selected: _filter == type,
          onSelected: (_) => setState(() => _filter = type),
        ),
      );
}
