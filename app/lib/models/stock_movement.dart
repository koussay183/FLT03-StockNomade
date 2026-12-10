import 'package:cloud_firestore/cloud_firestore.dart';

/// Types de mouvements de stock.
///  - entree : approvisionnement (achat de marchandise)
///  - sortie : perte, casse, produit périmé, consommation…
///  - vente  : sortie automatique lors d'une vente
enum MovementType { entree, sortie, vente }

extension MovementTypeLabel on MovementType {
  String get label => switch (this) {
        MovementType.entree => 'Approvisionnement',
        MovementType.sortie => 'Sortie / perte',
        MovementType.vente => 'Vente',
      };
}

/// Historique : chaque modification de quantité laisse une trace.
/// Stocké dans Firestore : users/{uid}/movements/{movementId}
class StockMovement {
  final String id;
  final String productId;
  final String productName;
  final MovementType type;
  final double quantity; // toujours positive ; le type indique le sens
  final String note;
  final DateTime createdAt;

  const StockMovement({
    required this.id,
    required this.productId,
    required this.productName,
    required this.type,
    required this.quantity,
    required this.note,
    required this.createdAt,
  });

  /// true si le mouvement fait augmenter le stock.
  bool get isIncoming => type == MovementType.entree;

  factory StockMovement.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return StockMovement(
      id: doc.id,
      productId: data['productId'] ?? '',
      productName: data['productName'] ?? '',
      type: MovementType.values.firstWhere(
        (t) => t.name == data['type'],
        orElse: () => MovementType.sortie,
      ),
      quantity: (data['quantity'] ?? 0).toDouble(),
      note: data['note'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
