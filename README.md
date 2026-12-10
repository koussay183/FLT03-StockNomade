# StockNomade — Mobile Stock Manager (FLT03)

> Application mobile **Flutter + Firebase** de gestion de stock et de caisse pour **vendeurs ambulants**.
> Mini-projet du module *Développement Mobile* — LI3 Sciences Informatique, ESSTHS (Université de Sousse), 2026–2027.
> Réalisé par **Koussay Jebali** · Encadrant : **M. Hamza Ben Khlifa**

<p align="center">
  <img src="docs/captures/tableau-de-bord.jpg" width="250" alt="Tableau de bord"/>
  <img src="docs/captures/produits.jpg" width="250" alt="Liste des produits"/>
  <img src="docs/captures/caisse.jpg" width="250" alt="Caisse"/>
</p>

## Le problème

Un vendeur ambulant (marché, plage, foire) gère son stock « de tête » ou sur un carnet : ruptures découvertes trop tard,
chiffre d'affaires et bénéfice inconnus, erreurs de calcul. **StockNomade** lui donne une caisse et un suivi de stock
utilisables d'une seule main sur son téléphone, synchronisés dans le cloud.

## Fonctionnalités

| # | Fonctionnalité | Détail |
|---|---|---|
| 1 | Inscription | Compte e-mail / mot de passe, profil et catégories par défaut créés automatiquement |
| 2 | Connexion / déconnexion | Firebase Authentication, session conservée, erreurs en français |
| 3 | Mot de passe oublié | E-mail de réinitialisation |
| 4 | Catégories | Ajouter, renommer, supprimer (les produits suivent) |
| 5 | Produits | CRUD complet : prix d'achat / vente, unité, stock, seuil d'alerte, code-barres |
| 6 | Recherche & filtres | Par nom ou code-barres, filtre par catégorie |
| 7 | Mouvements de stock | Approvisionnement / sortie avec note, historique par produit et global |
| 8 | **Caisse** | Panier multi-produits, validation en **transaction Firestore** (stock vérifié puis diminué) |
| 9 | Historique des ventes | Filtre jour / 7 j / 30 j / tout, totaux, ticket détaillé, **annulation avec remise en stock** |
| 10 | Tableau de bord | CA et bénéfice du jour, valeur du stock, graphique 7 jours (fl_chart), top 5 produits |
| 11 | Alertes de stock faible | Produits sous le seuil, approvisionnement direct |
| 12 | Profil & paramètres | Profil du vendeur, **mode sombre**, à propos, déconnexion |
| 13 | Données de démonstration | 11 produits + une semaine de ventes en un clic |

## Technologies

- **Flutter 3 / Dart** — Material 3, cible Android (version web disponible pour la démo)
- **Firebase Authentication** — comptes e-mail / mot de passe
- **Cloud Firestore** — base NoSQL temps réel, transactions, cache hors-ligne
- **fl_chart** (graphiques), **intl** (dates et montants en français, dinar à 3 décimales)

## Architecture

```
app/lib/
├── main.dart                 # Initialisation Firebase + AuthGate (connecté ou non ?)
├── firebase_options.dart     # Configuration du projet Firebase (Android + Web)
├── theme/app_theme.dart      # Couleurs et thème clair / sombre
├── utils/formatters.dart     # Formatage des montants, quantités, dates
├── models/                   # Product, Sale, StockMovement, UserProfile (+ fromDoc / toMap)
├── services/
│   ├── auth_service.dart     # Inscription, connexion, mot de passe oublié
│   └── firestore_service.dart# TOUTES les lectures / écritures Firestore (transactions)
├── widgets/common.dart       # Composants réutilisables (cartes, badges, dialogues)
└── screens/                  # auth/, dashboard/, products/, sales/, stock/, more/
```

Principe : **les écrans n'accèdent jamais directement à Firestore** ; ils passent par `FirestoreService`
et affichent les données avec des `StreamBuilder` (mise à jour en temps réel).

### Modèle de données Firestore

```
users/{uid}                    profil du vendeur
 ├── categories/{id}           name
 ├── products/{id}             name, category, unit, buyPrice, sellPrice, quantity, alertThreshold, barcode
 ├── sales/{id}                items[], total, profit, createdAt
 └── movements/{id}            productId, type (entree | sortie | vente), quantity, note, saleId?
```

Sécurité ([`app/firestore.rules`](app/firestore.rules)) : un utilisateur ne peut lire et écrire **que** sous `users/{son uid}`.

Diagrammes (cas d'utilisation, architecture, navigation, données) : [`conception/diagrammes`](conception/diagrammes).

## Lancer le projet

Prérequis : Flutter 3.x, Android SDK (+ JDK 17 ou 21) ou Chrome.

```bash
cd app
flutter pub get
flutter run                 # sur un émulateur / téléphone Android
flutter run -d chrome       # ou dans le navigateur
flutter build apk --release # APK : build/app/outputs/flutter-apk/app-release.apk
```

Le projet Firebase (`stocknomade-74e75`) est déjà configuré dans `lib/firebase_options.dart` : aucune étape
supplémentaire n'est nécessaire.

**Compte de démonstration** : `demo@stocknomade.tn` / `demo2026` — ou créez votre propre compte, puis
*Plus → Charger les données de démonstration*.

## Qualité

```bash
flutter analyze   # No issues found!
flutter test      # tests unitaires des règles métier (marge, alertes, totaux, formatage)
```

## Documents

- Cahier des charges : [PDF](cahier-des-charges/Cahier_des_charges_FLT03_StockNomade.pdf) ·
  [DOCX](cahier-des-charges/Cahier_des_charges_FLT03_StockNomade.docx) ·
  [Markdown](cahier-des-charges/cahier-des-charges.md)
- Le cahier est généré par `tools/build_cahier.py` (contenu dans `tools/cahier_contenu.py`).
