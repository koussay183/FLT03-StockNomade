// Tests unitaires des règles métier (sans Firebase) : flutter test
import 'package:flutter_test/flutter_test.dart';
import 'package:stocknomade/models/product.dart';
import 'package:stocknomade/models/sale.dart';
import 'package:stocknomade/utils/formatters.dart';

void main() {
  // Un produit de test : 10 bouteilles achetées 0,650 DT et vendues 1 DT.
  const eau = Product(
    id: 'p1',
    name: 'Eau minérale 1,5 L',
    category: 'Boissons',
    unit: 'bouteille',
    buyPrice: 0.650,
    sellPrice: 1.000,
    quantity: 10,
    alertThreshold: 12,
  );

  group('Produit', () {
    test('marge unitaire = prix de vente - prix d\'achat', () {
      expect(eau.unitMargin, closeTo(0.350, 1e-9));
    });

    test('valeur du stock = quantité × prix d\'achat', () {
      expect(eau.stockValue, closeTo(6.5, 1e-9));
    });

    test('stock faible quand la quantité est sous le seuil', () {
      expect(eau.isLowStock, isTrue);
      expect(eau.isOutOfStock, isFalse);
    });
  });

  group('Vente', () {
    test('sous-total et bénéfice d\'une ligne', () {
      const ligne = SaleItem(
        productId: 'p1',
        productName: 'Eau minérale 1,5 L',
        quantity: 3,
        unitPrice: 1.000,
        unitCost: 0.650,
      );
      expect(ligne.subtotal, closeTo(3.0, 1e-9));
      expect(ligne.profit, closeTo(1.05, 1e-9));
    });
  });

  group('Formatage', () {
    test('montant en dinars avec 3 décimales', () {
      expect(formatMoney(12.5), '12,500 DT');
    });

    test('quantité sans décimales inutiles', () {
      expect(formatQty(3), '3');
      expect(formatQty(2.5), '2,5');
    });

    test('saisie avec virgule ou point', () {
      expect(parseNumber('12,5'), 12.5);
      expect(parseNumber('12.5'), 12.5);
      expect(parseNumber('abc'), isNull);
    });
  });
}
