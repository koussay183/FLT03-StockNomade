import 'package:material_ui/material_ui.dart';

import '../../models/product.dart';
import '../../models/stock_movement.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/common.dart';

/// Ouvre le panneau "Mouvement de stock" pour un produit :
///  - Approvisionnement : on ajoute de la marchandise
///  - Sortie / perte    : on retire (casse, périmé, consommation…)
Future<void> showMovementSheet(BuildContext context, FirestoreService db, Product product,
    {MovementType initialType = MovementType.entree}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true, // le panneau remonte au-dessus du clavier
    showDragHandle: true,
    builder: (_) => _MovementSheet(db: db, product: product, initialType: initialType),
  );
}

class _MovementSheet extends StatefulWidget {
  const _MovementSheet({required this.db, required this.product, required this.initialType});

  final FirestoreService db;
  final Product product;
  final MovementType initialType;

  @override
  State<_MovementSheet> createState() => _MovementSheetState();
}

class _MovementSheetState extends State<_MovementSheet> {
  late MovementType _type = widget.initialType;
  final _qtyCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final qty = parseNumber(_qtyCtrl.text);
    if (qty == null || qty <= 0) {
      showSnack(context, 'Saisissez une quantité positive', error: true);
      return;
    }
    setState(() => _saving = true);
    try {
      await widget.db.recordMovement(
        productId: widget.product.id,
        type: _type,
        quantity: qty,
        note: _noteCtrl.text.trim(),
      );
      if (!mounted) return;
      Navigator.pop(context);
      showSnack(context, _type == MovementType.entree ? 'Stock approvisionné' : 'Sortie enregistrée');
    } catch (e) {
      if (mounted) showSnack(context, cleanError(e), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final isIn = _type == MovementType.entree;
    return Padding(
      // viewInsets.bottom = hauteur du clavier : le formulaire reste visible.
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Mouvement de stock', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('${p.name} — stock actuel : ${formatQty(p.quantity)} ${p.unit}'),
          const SizedBox(height: 16),
          SegmentedButton<MovementType>(
            segments: const [
              ButtonSegment(
                  value: MovementType.entree, label: Text('Approvisionner'), icon: Icon(Icons.add_box_outlined)),
              ButtonSegment(
                  value: MovementType.sortie, label: Text('Sortie / perte'), icon: Icon(Icons.indeterminate_check_box_outlined)),
            ],
            selected: {_type},
            onSelectionChanged: (s) => setState(() => _type = s.first),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _qtyCtrl,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: 'Quantité (${p.unit})', prefixIcon: const Icon(Icons.numbers)),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteCtrl,
            decoration: InputDecoration(
              labelText: 'Note (optionnel)',
              hintText: isIn ? 'ex. Achat au marché de gros' : 'ex. Produit abîmé',
              prefixIcon: const Icon(Icons.notes_rounded),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: isIn ? AppTheme.success : AppTheme.danger),
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                : Text(isIn ? 'Ajouter au stock' : 'Retirer du stock'),
          ),
        ],
      ),
    );
  }
}
