import 'package:cloud_firestore/cloud_firestore.dart';

/// Un produit vendu par le vendeur ambulant.
/// Stocké dans Firestore : users/{uid}/products/{productId}
class Product {
  final String id;
  final String name;
  final String category; // nom de la catégorie (ex. "Boissons")
  final String unit; // pièce, kg, litre, paquet…
  final double buyPrice; // prix d'achat unitaire (coût)
  final double sellPrice; // prix de vente unitaire
  final double quantity; // quantité actuellement en stock
  final double alertThreshold; // seuil sous lequel on alerte le vendeur
  final String barcode; // code-barres (optionnel)
  final DateTime? createdAt;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.unit,
    required this.buyPrice,
    required this.sellPrice,
    required this.quantity,
    required this.alertThreshold,
    this.barcode = '',
    this.createdAt,
  });

  // ---- Règles métier (calculées, non stockées) ------------------------------

  /// Rupture de stock : plus rien à vendre.
  bool get isOutOfStock => quantity <= 0;

  /// Stock faible : quantité inférieure ou égale au seuil d'alerte.
  bool get isLowStock => quantity <= alertThreshold;

  /// Bénéfice réalisé sur une unité vendue.
  double get unitMargin => sellPrice - buyPrice;

  /// Valeur du stock de ce produit (au prix d'achat).
  double get stockValue => quantity * buyPrice;

  // ---- Conversion Firestore <-> Dart ---------------------------------------

  /// Construit un Product à partir d'un document Firestore.
  factory Product.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Product(
      id: doc.id,
      name: data['name'] ?? '',
      category: data['category'] ?? 'Sans catégorie',
      unit: data['unit'] ?? 'pièce',
      buyPrice: (data['buyPrice'] ?? 0).toDouble(),
      sellPrice: (data['sellPrice'] ?? 0).toDouble(),
      quantity: (data['quantity'] ?? 0).toDouble(),
      alertThreshold: (data['alertThreshold'] ?? 0).toDouble(),
      barcode: data['barcode'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Transforme le produit en Map pour l'enregistrer dans Firestore.
  Map<String, dynamic> toMap() => {
        'name': name,
        'nameLower': name.toLowerCase(), // pratique pour la recherche
        'category': category,
        'unit': unit,
        'buyPrice': buyPrice,
        'sellPrice': sellPrice,
        'quantity': quantity,
        'alertThreshold': alertThreshold,
        'barcode': barcode,
      };
}
