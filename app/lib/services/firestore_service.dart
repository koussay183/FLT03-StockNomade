import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/product.dart';
import '../models/sale.dart';
import '../models/stock_movement.dart';
import '../models/user_profile.dart';

/// Service d'accès aux données Cloud Firestore.
///
/// Organisation des données (une "branche" par vendeur) :
///   users/{uid}                    -> profil du vendeur
///   users/{uid}/categories/{id}    -> catégories de produits
///   users/{uid}/products/{id}      -> produits et quantités en stock
///   users/{uid}/sales/{id}         -> ventes (avec leurs lignes)
///   users/{uid}/movements/{id}     -> historique des mouvements de stock
///
/// Les règles de sécurité Firestore garantissent qu'un vendeur ne peut lire
/// et écrire QUE dans sa propre branche users/{sonUid}.
class FirestoreService {
  FirestoreService(this.uid);

  final String uid;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ---- Références vers les collections du vendeur ----------------------------
  DocumentReference<Map<String, dynamic>> get _userDoc => _db.collection('users').doc(uid);
  CollectionReference<Map<String, dynamic>> get _products => _userDoc.collection('products');
  CollectionReference<Map<String, dynamic>> get _categories => _userDoc.collection('categories');
  CollectionReference<Map<String, dynamic>> get _sales => _userDoc.collection('sales');
  CollectionReference<Map<String, dynamic>> get _movements => _userDoc.collection('movements');

  // ===========================================================================
  //  PROFIL
  // ===========================================================================

  /// Stream = flux de données en TEMPS RÉEL : l'écran se met à jour tout seul
  /// dès que la donnée change dans Firestore.
  Stream<UserProfile> watchProfile() => _userDoc.snapshots().map(UserProfile.fromDoc);

  Future<void> updateProfile(UserProfile profile) => _userDoc.set(profile.toMap(), SetOptions(merge: true));

  // ===========================================================================
  //  CATÉGORIES
  // ===========================================================================

  Stream<List<String>> watchCategories() => _categories
      .orderBy('name')
      .snapshots()
      .map((snap) => snap.docs.map((d) => (d.data()['name'] ?? '') as String).toList());

  Future<void> addCategory(String name) =>
      _categories.add({'name': name.trim(), 'createdAt': FieldValue.serverTimestamp()});

  /// Renommer une catégorie met aussi à jour les produits qui l'utilisent.
  Future<void> renameCategory(String oldName, String newName) async {
    final batch = _db.batch(); // un "batch" = plusieurs écritures appliquées ensemble
    final cats = await _categories.where('name', isEqualTo: oldName).get();
    for (final doc in cats.docs) {
      batch.update(doc.reference, {'name': newName.trim()});
    }
    final prods = await _products.where('category', isEqualTo: oldName).get();
    for (final doc in prods.docs) {
      batch.update(doc.reference, {'category': newName.trim()});
    }
    await batch.commit();
  }

  /// Supprimer une catégorie : ses produits passent en "Sans catégorie".
  Future<void> deleteCategory(String name) async {
    final batch = _db.batch();
    final cats = await _categories.where('name', isEqualTo: name).get();
    for (final doc in cats.docs) {
      batch.delete(doc.reference);
    }
    final prods = await _products.where('category', isEqualTo: name).get();
    for (final doc in prods.docs) {
      batch.update(doc.reference, {'category': 'Sans catégorie'});
    }
    await batch.commit();
  }

  // ===========================================================================
  //  PRODUITS
  // ===========================================================================

  Stream<List<Product>> watchProducts() =>
      _products.orderBy('nameLower').snapshots().map((snap) => snap.docs.map(Product.fromDoc).toList());

  Stream<Product?> watchProduct(String id) =>
      _products.doc(id).snapshots().map((doc) => doc.exists ? Product.fromDoc(doc) : null);

  /// Ajout d'un produit. Si une quantité initiale est saisie, on enregistre
  /// aussi un mouvement "approvisionnement" pour garder un historique complet.
  Future<void> addProduct(Product product) async {
    final batch = _db.batch();
    final productRef = _products.doc(); // Firestore génère l'identifiant
    batch.set(productRef, {
      ...product.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    if (product.quantity > 0) {
      batch.set(_movements.doc(), {
        'productId': productRef.id,
        'productName': product.name,
        'type': MovementType.entree.name,
        'quantity': product.quantity,
        'note': 'Stock initial',
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  /// Modification des informations d'un produit.
  /// La quantité n'est PAS modifiée ici : elle ne change que par un mouvement
  /// de stock ou une vente (traçabilité).
  Future<void> updateProduct(Product product) {
    final data = product.toMap()..remove('quantity');
    return _products.doc(product.id).update({...data, 'updatedAt': FieldValue.serverTimestamp()});
  }

  Future<void> deleteProduct(String id) => _products.doc(id).delete();

  // ===========================================================================
  //  MOUVEMENTS DE STOCK (approvisionnement / sortie)
  // ===========================================================================

  /// Ajoute (entree) ou retire (sortie) une quantité du stock d'un produit.
  /// On utilise une TRANSACTION : lecture + écriture atomiques, ce qui évite
  /// les incohérences si deux opérations arrivent en même temps.
  Future<void> recordMovement({
    required String productId,
    required MovementType type,
    required double quantity,
    String note = '',
  }) async {
    await _db.runTransaction((tx) async {
      final ref = _products.doc(productId);
      final snap = await tx.get(ref);
      if (!snap.exists) throw Exception('Produit introuvable.');
      final product = Product.fromDoc(snap);

      final delta = type == MovementType.entree ? quantity : -quantity;
      final newQty = product.quantity + delta;
      if (newQty < 0) {
        throw Exception('Stock insuffisant : il reste ${product.quantity} ${product.unit}.');
      }

      tx.update(ref, {'quantity': newQty, 'updatedAt': FieldValue.serverTimestamp()});
      tx.set(_movements.doc(), {
        'productId': productId,
        'productName': product.name,
        'type': type.name,
        'quantity': quantity,
        'note': note,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Les 200 derniers mouvements (tous produits confondus).
  Stream<List<StockMovement>> watchMovements() => _movements
      .orderBy('createdAt', descending: true)
      .limit(200)
      .snapshots()
      .map((snap) => snap.docs.map(StockMovement.fromDoc).toList());

  // ===========================================================================
  //  VENTES
  // ===========================================================================

  /// Enregistre une vente de façon ATOMIQUE (tout ou rien) :
  ///   1. vérifie que le stock de chaque produit est suffisant
  ///   2. diminue les quantités en stock
  ///   3. crée le document de la vente
  ///   4. crée un mouvement "vente" par produit
  /// Si une seule étape échoue, Firestore annule TOUT : le stock reste juste.
  /// [cart] associe l'identifiant d'un produit à la quantité vendue.
  Future<Sale> createSale(Map<String, double> cart) async {
    if (cart.isEmpty) throw Exception('Le panier est vide.');

    final saleRef = _sales.doc();
    final items = <SaleItem>[];

    await _db.runTransaction((tx) async {
      items.clear(); // la transaction peut être rejouée par Firestore

      // Étape 1 : TOUTES les lectures d'abord (règle des transactions Firestore).
      final products = <Product>[];
      for (final productId in cart.keys) {
        final snap = await tx.get(_products.doc(productId));
        if (!snap.exists) throw Exception('Un produit du panier a été supprimé.');
        products.add(Product.fromDoc(snap));
      }

      // Étape 2 : vérification du stock disponible.
      for (final p in products) {
        final wanted = cart[p.id]!;
        if (wanted > p.quantity) {
          throw Exception('Stock insuffisant pour « ${p.name} » (reste ${p.quantity}).');
        }
      }

      // Étape 3 : écritures (stock, vente, historique).
      for (final p in products) {
        final qty = cart[p.id]!;
        tx.update(_products.doc(p.id), {
          'quantity': p.quantity - qty,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        tx.set(_movements.doc(), {
          'productId': p.id,
          'productName': p.name,
          'type': MovementType.vente.name,
          'quantity': qty,
          'note': 'Vente',
          'saleId': saleRef.id,
          'createdAt': FieldValue.serverTimestamp(),
        });
        items.add(SaleItem(
          productId: p.id,
          productName: p.name,
          quantity: qty,
          unitPrice: p.sellPrice,
          unitCost: p.buyPrice,
        ));
      }

      final total = items.fold<double>(0, (s, i) => s + i.subtotal);
      final profit = items.fold<double>(0, (s, i) => s + i.profit);
      tx.set(saleRef, {
        'items': items.map((i) => i.toMap()).toList(),
        'total': total,
        'profit': profit,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });

    return Sale(
      id: saleRef.id,
      items: List.of(items),
      total: items.fold(0, (s, i) => s + i.subtotal),
      profit: items.fold(0, (s, i) => s + i.profit),
      createdAt: DateTime.now(),
    );
  }

  /// Ventes depuis une date donnée (ou toutes si [since] est null),
  /// de la plus récente à la plus ancienne.
  Stream<List<Sale>> watchSales({DateTime? since}) {
    Query<Map<String, dynamic>> query = _sales.orderBy('createdAt', descending: true);
    if (since != null) {
      query = query.where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(since));
    }
    return query.snapshots().map((snap) => snap.docs.map(Sale.fromDoc).toList());
  }

  /// Annule une vente : remet les produits en stock et supprime la vente.
  Future<void> cancelSale(Sale sale) async {
    await _db.runTransaction((tx) async {
      // Lectures d'abord.
      final snaps = <String, DocumentSnapshot<Map<String, dynamic>>>{};
      for (final item in sale.items) {
        snaps[item.productId] = await tx.get(_products.doc(item.productId));
      }
      // Puis écritures.
      for (final item in sale.items) {
        final snap = snaps[item.productId]!;
        if (!snap.exists) continue; // produit supprimé entre-temps
        final current = Product.fromDoc(snap).quantity;
        tx.update(snap.reference, {'quantity': current + item.quantity});
        tx.set(_movements.doc(), {
          'productId': item.productId,
          'productName': item.productName,
          'type': MovementType.entree.name,
          'quantity': item.quantity,
          'note': 'Annulation de vente',
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      tx.delete(_sales.doc(sale.id));
    });
  }

  // ===========================================================================
  //  DONNÉES DE DÉMONSTRATION (pour la présentation)
  // ===========================================================================

  /// Remplit le compte avec des produits et des ventes réalistes sur 7 jours
  /// afin que le tableau de bord et les graphiques soient parlants en démo.
  Future<void> seedDemoData() async {
    final demo = <Map<String, dynamic>>[
      {'name': 'Eau minérale 1,5 L', 'category': 'Boissons', 'unit': 'bouteille', 'buy': 0.650, 'sell': 1.000, 'qty': 48, 'alert': 12},
      {'name': 'Boisson gazeuse 33 cl', 'category': 'Boissons', 'unit': 'canette', 'buy': 0.900, 'sell': 1.500, 'qty': 36, 'alert': 10},
      {'name': 'Jus d\'orange frais', 'category': 'Boissons', 'unit': 'bouteille', 'buy': 1.800, 'sell': 3.000, 'qty': 6, 'alert': 8},
      {'name': 'Chips 45 g', 'category': 'Snacks', 'unit': 'paquet', 'buy': 0.550, 'sell': 1.000, 'qty': 40, 'alert': 10},
      {'name': 'Biscuits chocolat', 'category': 'Snacks', 'unit': 'paquet', 'buy': 0.700, 'sell': 1.200, 'qty': 25, 'alert': 8},
      {'name': 'Bonbons (sachet)', 'category': 'Snacks', 'unit': 'sachet', 'buy': 0.300, 'sell': 0.600, 'qty': 3, 'alert': 10},
      {'name': 'Oranges', 'category': 'Fruits & légumes', 'unit': 'kg', 'buy': 1.200, 'sell': 2.200, 'qty': 30, 'alert': 5},
      {'name': 'Bananes', 'category': 'Fruits & légumes', 'unit': 'kg', 'buy': 3.500, 'sell': 5.500, 'qty': 12, 'alert': 4},
      {'name': 'Lunettes de soleil', 'category': 'Accessoires', 'unit': 'pièce', 'buy': 6.000, 'sell': 12.000, 'qty': 9, 'alert': 3},
      {'name': 'Chapeau de paille', 'category': 'Accessoires', 'unit': 'pièce', 'buy': 4.500, 'sell': 9.000, 'qty': 0, 'alert': 2},
      {'name': 'Mouchoirs (paquet)', 'category': 'Accessoires', 'unit': 'paquet', 'buy': 0.200, 'sell': 0.500, 'qty': 60, 'alert': 15},
    ];

    final batch = _db.batch();
    final created = <Map<String, dynamic>>[];
    for (final p in demo) {
      final ref = _products.doc();
      batch.set(ref, {
        'name': p['name'],
        'nameLower': (p['name'] as String).toLowerCase(),
        'category': p['category'],
        'unit': p['unit'],
        'buyPrice': p['buy'],
        'sellPrice': p['sell'],
        'quantity': (p['qty'] as int).toDouble(),
        'alertThreshold': (p['alert'] as int).toDouble(),
        'barcode': '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      created.add({...p, 'id': ref.id});
    }

    // Ventes fictives réparties sur les 7 derniers jours (pour le graphique).
    // On garde le total vendu par produit pour écrire un historique cohérent.
    final soldByProduct = <String, double>{};
    final random = Random(42);
    final now = DateTime.now();
    for (var day = 6; day >= 0; day--) {
      final salesThatDay = 3 + random.nextInt(5);
      for (var s = 0; s < salesThatDay; s++) {
        final date = DateTime(now.year, now.month, now.day - day, 9 + random.nextInt(9), random.nextInt(60));
        if (date.isAfter(now)) continue;
        final lines = <Map<String, dynamic>>[];
        final picks = (List.of(created)..shuffle(random)).take(1 + random.nextInt(3));
        for (final p in picks) {
          final qty = (1 + random.nextInt(3)).toDouble();
          lines.add({
            'productId': p['id'],
            'productName': p['name'],
            'quantity': qty,
            'unitPrice': p['sell'],
            'unitCost': p['buy'],
          });
        }
        final saleRef = _sales.doc();
        // Chaque ligne vendue apparaît aussi dans l'historique des mouvements.
        for (final l in lines) {
          soldByProduct[l['productId']] = (soldByProduct[l['productId']] ?? 0) + l['quantity'];
          batch.set(_movements.doc(), {
            'productId': l['productId'],
            'productName': l['productName'],
            'type': MovementType.vente.name,
            'quantity': l['quantity'],
            'note': 'Vente',
            'saleId': saleRef.id,
            'createdAt': Timestamp.fromDate(date),
          });
        }
        final total = lines.fold<double>(0, (t, l) => t + l['quantity'] * l['unitPrice']);
        final profit = lines.fold<double>(0, (t, l) => t + l['quantity'] * (l['unitPrice'] - l['unitCost']));
        batch.set(saleRef, {
          'items': lines,
          'total': total,
          'profit': profit,
          'createdAt': Timestamp.fromDate(date),
          'demo': true,
        });
      }
    }

    // Approvisionnement initial (il y a 7 jours) = stock actuel + quantités vendues.
    final firstDay = DateTime(now.year, now.month, now.day - 7, 8);
    for (final p in created) {
      final initial = (p['qty'] as int) + (soldByProduct[p['id']] ?? 0);
      if (initial == 0) continue;
      batch.set(_movements.doc(), {
        'productId': p['id'],
        'productName': p['name'],
        'type': MovementType.entree.name,
        'quantity': initial,
        'note': 'Stock initial (démo)',
        'createdAt': Timestamp.fromDate(firstDay),
      });
    }
    await batch.commit();
  }
}
