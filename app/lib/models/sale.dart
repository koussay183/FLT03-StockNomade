import 'package:cloud_firestore/cloud_firestore.dart';

/// Une ligne d'une vente : un produit + la quantité vendue.
/// On copie le nom et les prix AU MOMENT de la vente : si le prix du produit
/// change plus tard, l'historique des ventes reste juste.
class SaleItem {
  final String productId;
  final String productName;
  final double quantity;
  final double unitPrice; // prix de vente unitaire
  final double unitCost; // prix d'achat unitaire (pour calculer le bénéfice)

  const SaleItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.unitCost,
  });

  double get subtotal => quantity * unitPrice;
  double get profit => quantity * (unitPrice - unitCost);

  factory SaleItem.fromMap(Map<String, dynamic> map) => SaleItem(
        productId: map['productId'] ?? '',
        productName: map['productName'] ?? '',
        quantity: (map['quantity'] ?? 0).toDouble(),
        unitPrice: (map['unitPrice'] ?? 0).toDouble(),
        unitCost: (map['unitCost'] ?? 0).toDouble(),
      );

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'productName': productName,
        'quantity': quantity,
        'unitPrice': unitPrice,
        'unitCost': unitCost,
      };
}

/// Une vente (un ticket) composée de plusieurs lignes.
/// Stockée dans Firestore : users/{uid}/sales/{saleId}
/// Les lignes sont enregistrées dans le même document (liste "items") :
/// une seule lecture suffit pour afficher le détail d'une vente.
class Sale {
  final String id;
  final List<SaleItem> items;
  final double total; // chiffre d'affaires de la vente
  final double profit; // bénéfice de la vente
  final DateTime createdAt;

  const Sale({
    required this.id,
    required this.items,
    required this.total,
    required this.profit,
    required this.createdAt,
  });

  /// Nombre total d'articles vendus dans la vente.
  double get itemCount => items.fold(0, (acc, i) => acc + i.quantity);

  factory Sale.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final rawItems = (data['items'] as List?) ?? [];
    return Sale(
      id: doc.id,
      items: rawItems.map((e) => SaleItem.fromMap(Map<String, dynamic>.from(e))).toList(),
      total: (data['total'] ?? 0).toDouble(),
      profit: (data['profit'] ?? 0).toDouble(),
      // createdAt peut être null quelques millisecondes (heure serveur en attente).
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
