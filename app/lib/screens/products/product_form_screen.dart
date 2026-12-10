import 'package:material_ui/material_ui.dart';

import '../../models/product.dart';
import '../../services/firestore_service.dart';
import '../../utils/formatters.dart';
import '../../widgets/common.dart';

/// Formulaire d'ajout OU de modification d'un produit.
///  - [product] == null  -> mode ajout
///  - [product] != null  -> mode modification (champs pré-remplis)
class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key, required this.db, this.product});

  final FirestoreService db;
  final Product? product;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  static const _units = ['pièce', 'kg', 'litre', 'paquet', 'bouteille', 'canette', 'sachet', 'boîte'];

  final _formKey = GlobalKey<FormState>();
  late final _nameCtrl = TextEditingController(text: widget.product?.name);
  late final _buyCtrl = TextEditingController(text: _initial(widget.product?.buyPrice));
  late final _sellCtrl = TextEditingController(text: _initial(widget.product?.sellPrice));
  late final _qtyCtrl = TextEditingController(text: _initial(widget.product?.quantity));
  late final _alertCtrl = TextEditingController(text: _initial(widget.product?.alertThreshold ?? 5));
  late final _barcodeCtrl = TextEditingController(text: widget.product?.barcode);
  late String _unit = widget.product?.unit ?? 'pièce';
  late String? _category = widget.product?.category;
  bool _saving = false;

  bool get _isEdit => widget.product != null;

  static String _initial(double? v) => v == null ? '' : formatQty(v).replaceAll(',', '.');

  @override
  void dispose() {
    for (final c in [_nameCtrl, _buyCtrl, _sellCtrl, _qtyCtrl, _alertCtrl, _barcodeCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Validateur commun pour les champs numériques.
  String? _number(String? v, {bool allowZero = true}) {
    final n = parseNumber(v);
    if (n == null) return 'Nombre invalide';
    if (n < 0 || (!allowZero && n == 0)) return 'Valeur incorrecte';
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final buy = parseNumber(_buyCtrl.text)!;
    final sell = parseNumber(_sellCtrl.text)!;

    // Règle métier : on avertit si le prix de vente ne couvre pas le coût.
    if (sell < buy) {
      final ok = await confirmDialog(context,
          title: 'Vente à perte ?',
          message: 'Le prix de vente est inférieur au prix d\'achat. Enregistrer quand même ?',
          confirmLabel: 'Enregistrer');
      if (!ok) return;
    }

    final product = Product(
      id: widget.product?.id ?? '',
      name: _nameCtrl.text.trim(),
      category: _category ?? 'Sans catégorie',
      unit: _unit,
      buyPrice: buy,
      sellPrice: sell,
      quantity: _isEdit ? widget.product!.quantity : parseNumber(_qtyCtrl.text)!,
      alertThreshold: parseNumber(_alertCtrl.text)!,
      barcode: _barcodeCtrl.text.trim(),
    );

    setState(() => _saving = true);
    try {
      if (_isEdit) {
        await widget.db.updateProduct(product);
      } else {
        await widget.db.addProduct(product);
      }
      if (!mounted) return;
      showSnack(context, _isEdit ? 'Produit modifié' : 'Produit ajouté');
      Navigator.pop(context);
    } catch (e) {
      if (mounted) showSnack(context, cleanError(e), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Modifier le produit' : 'Nouveau produit')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Nom du produit *', prefixIcon: Icon(Icons.label_outline)),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Le nom est obligatoire' : null,
            ),
            const SizedBox(height: 14),

            // La liste des catégories vient de Firestore (temps réel).
            StreamBuilder<List<String>>(
              stream: widget.db.watchCategories(),
              builder: (context, snap) {
                final categories = {...?snap.data, 'Sans catégorie', if (_category != null) _category!}.toList();
                return DropdownButtonFormField<String>(
                  initialValue: _category ?? 'Sans catégorie',
                  items: [for (final c in categories) DropdownMenuItem(value: c, child: Text(c))],
                  onChanged: (v) => setState(() => _category = v),
                  decoration: const InputDecoration(labelText: 'Catégorie', prefixIcon: Icon(Icons.category_outlined)),
                );
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _units.contains(_unit) ? _unit : 'pièce',
              items: [for (final u in _units) DropdownMenuItem(value: u, child: Text(u))],
              onChanged: (v) => setState(() => _unit = v ?? 'pièce'),
              decoration: const InputDecoration(labelText: 'Unité de vente', prefixIcon: Icon(Icons.straighten)),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _buyCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Prix d\'achat (DT) *'),
                    validator: _number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _sellCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Prix de vente (DT) *'),
                    validator: (v) => _number(v, allowZero: false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _qtyCtrl,
                    enabled: !_isEdit, // en modification, on passe par un mouvement de stock
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Quantité initiale *',
                      helperText: _isEdit ? 'Modifiable via « Mouvement »' : null,
                    ),
                    validator: _isEdit ? null : _number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _alertCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Seuil d\'alerte *'),
                    validator: _number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _barcodeCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Code-barres (optionnel)',
                prefixIcon: Icon(Icons.qr_code_2_rounded),
              ),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5))
                  : const Icon(Icons.save_rounded),
              label: Text(_isEdit ? 'Enregistrer les modifications' : 'Ajouter le produit'),
            ),
          ],
        ),
      ),
    );
  }
}
