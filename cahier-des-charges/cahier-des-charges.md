# Cahier des charges — FLT03 · StockNomade — Mobile Stock Manager

*Mini-projet de développement mobile – Flutter · LI3 Sciences Informatique, ESSTHS (Université de Sousse) · Encadrant : M. Hamza Ben Khlifa · 10 décembre 2026*

## 1. Informations générales

| Élément | Valeur |
|---|---|
| Titre du projet | StockNomade — Mobile Stock Manager (FLT03) — Application de gestion de stock pour vendeurs ambulants |
| Membres du groupe | Koussay Jebali (travail individuel) |
| Responsable du groupe | Koussay Jebali — koussaybnit@gmail.com |
| Encadrant | M. Hamza Ben Khlifa |
| Dépôt du code source | https://github.com/koussay183/FLT03-StockNomade |

## 2. Présentation du projet

### 2.1 Description générale

StockNomade est une application mobile Android développée avec Flutter. Elle permet à un vendeur ambulant (marchés hebdomadaires, plages, foires, festivals, vente en bord de route) de gérer son stock et ses ventes directement depuis son téléphone, sans ordinateur ni cahier papier.

Le vendeur enregistre ses produits (prix d'achat, prix de vente, quantité, seuil d'alerte), approvisionne son stock, et encaisse ses ventes grâce à un écran « caisse » rapide : il touche les produits, ajuste les quantités, puis valide. Le stock est alors mis à jour automatiquement et un tableau de bord lui présente son chiffre d'affaires, son bénéfice, l'évolution sur 7 jours et ses meilleurs produits.

Les données sont stockées dans le cloud avec Firebase (Authentication et Cloud Firestore) : chaque vendeur possède un compte personnel, ses données sont synchronisées en temps réel et restent consultables même en cas de perte du téléphone.

### 2.2 Problématique

Le vendeur ambulant travaille en mobilité, souvent seul, avec un stock limité qu'il transporte. Dans la pratique, la gestion se fait « de tête » ou sur un carnet, ce qui pose plusieurs problèmes :

- les ruptures de stock sont découvertes trop tard, au moment où le client demande le produit ;
- le vendeur ne connaît ni son chiffre d'affaires réel de la journée ni son bénéfice ;
- il est difficile de savoir quels produits se vendent le mieux et lesquels immobilisent de l'argent ;
- les erreurs de calcul et les oublis sont fréquents lorsque l'activité est intense ;
- les solutions de caisse existantes sont pensées pour des magasins fixes : coûteuses, complexes et dépendantes d'un ordinateur.

**Comment offrir à un vendeur ambulant un outil simple, rapide et fiable, utilisable d'une seule main sur son téléphone, pour suivre son stock et ses ventes en temps réel ?**

### 2.3 Objectifs

1. Permettre la création d'un compte sécurisé et l'accès aux seules données du vendeur connecté.
2. Gérer un catalogue de produits classés par catégories (ajout, modification, suppression, recherche).
3. Suivre précisément le stock : approvisionnements, sorties (casse, perte, consommation) et historique.
4. Encaisser une vente multi-produits en quelques secondes, avec mise à jour automatique et atomique du stock.
5. Prévenir les ruptures grâce à des alertes de stock faible configurables par produit.
6. Donner une vision claire de l'activité : chiffre d'affaires, bénéfice, ventes du jour, graphique sur 7 jours, top des produits vendus.
7. Proposer une interface moderne (Material 3), en français, avec mode sombre, adaptée à un usage en extérieur.

## 3. Utilisateurs cibles

| Utilisateur / type | Rôle ou besoins |
|---|---|
| Vendeur ambulant (utilisateur principal) | Marchand itinérant (marchés, plages, foires). Besoin : enregistrer ses ventes très vite, connaître son stock restant et être prévenu avant une rupture. |
| Petit commerçant (kiosque, étal, buvette saisonnière) | Commerce fixe de petite taille sans logiciel de caisse. Besoin : remplacer le cahier papier par un suivi fiable du stock, des ventes et du bénéfice. |
| Évaluateur / utilisateur de démonstration | Personne qui découvre l'application. Besoin : tester rapidement toutes les fonctionnalités grâce au chargement de données de démonstration réalistes. |

## 4. Fonctionnalités principales

| N° | Fonctionnalité | Description |
|---|---|---|
| 1 | Inscription | Création d'un compte (nom, nom du commerce, e-mail, mot de passe) avec validation des champs. Un profil et quatre catégories par défaut sont créés automatiquement. |
| 2 | Connexion / déconnexion | Authentification par e-mail et mot de passe (Firebase Authentication), session conservée au redémarrage, messages d'erreur clairs en français. |
| 3 | Mot de passe oublié | Envoi d'un e-mail de réinitialisation du mot de passe. |
| 4 | Gestion des catégories | Ajouter, renommer et supprimer des catégories ; les produits concernés sont mis à jour automatiquement. |
| 5 | Gestion des produits | Ajouter, modifier, supprimer un produit : nom, catégorie, unité, prix d'achat, prix de vente, quantité initiale, seuil d'alerte, code-barres (optionnel). Avertissement en cas de vente à perte. |
| 6 | Recherche et filtres | Recherche instantanée par nom ou code-barres et filtrage par catégorie. |
| 7 | Mouvements de stock | Approvisionnement (entrée) et sortie (perte, casse, consommation) avec note ; refus d'un stock négatif ; historique par produit et global, filtrable par type. |
| 8 | Vente (caisse) | Panier multi-produits : toucher un produit pour l'ajouter, ajuster les quantités, total en direct. La validation est une transaction Firestore : le stock est vérifié puis diminué en une seule opération. |
| 9 | Historique des ventes | Liste des ventes filtrée par période (jour, 7 jours, 30 jours, tout) avec totaux (chiffre d'affaires et bénéfice) ; détail de chaque vente sous forme de ticket et annulation avec remise en stock. |
| 10 | Tableau de bord | Chiffre d'affaires et bénéfice du jour, nombre de ventes, valeur du stock, nombre d'alertes, graphique des ventes sur 7 jours et top 5 des produits. |
| 11 | Alertes de stock faible | Liste des produits en rupture ou sous leur seuil d'alerte, avec approvisionnement direct. |
| 12 | Profil et paramètres | Modification du profil (nom, commerce, téléphone, zone de vente), mode sombre, à propos, déconnexion. |
| 13 | Données de démonstration | Chargement en un clic de 11 produits et d'une semaine de ventes réalistes pour présenter l'application. |

## 5. Interfaces et écrans prévus

| N° | Écran | Description |
|---|---|---|
| 1 | Écran d'accueil (tableau de bord) | Salutation, chiffre d'affaires du jour, 4 indicateurs, graphique 7 jours, top produits, aperçu des alertes et bouton « Nouvelle vente ». |
| 2 | Connexion | Formulaire e-mail / mot de passe, liens vers l'inscription et le mot de passe oublié. |
| 3 | Inscription | Formulaire de création de compte avec confirmation du mot de passe. |
| 4 | Mot de passe oublié | Saisie de l'e-mail et envoi du lien de réinitialisation. |
| 5 | Liste des produits | Recherche, filtres par catégorie, état du stock (En stock / Stock faible / Rupture). |
| 6 | Fiche produit | Stock, prix, marge, code-barres, boutons Approvisionner / Sortie et historique du produit. |
| 7 | Ajout / modification d'un produit | Formulaire complet avec listes de catégories et d'unités. |
| 8 | Mouvement de stock | Feuille du bas : choix entrée / sortie, quantité et note. |
| 9 | Nouvelle vente (caisse) | Grille de produits, recherche, panier récapitulatif et bouton « Valider ». |
| 10 | Ticket de confirmation | Détail de la vente validée : lignes, total et bénéfice. |
| 11 | Historique des ventes | Filtre par période, totaux et liste des ventes. |
| 12 | Détail d'une vente | Ticket complet et bouton d'annulation. |
| 13 | Alertes de stock | Produits à réapprovisionner, triés par urgence. |
| 14 | Mouvements de stock | Journal global filtrable (approvisionnement, sortie, vente). |
| 15 | Catégories | Liste avec ajout, renommage et suppression. |
| 16 | Mon profil | Modification des informations du vendeur. |
| 17 | Plus (paramètres) | Accès au profil, catégories, mouvements, alertes, mode sombre, données démo, déconnexion. |

## 6. Données à gérer

| Donnée | Description |
|---|---|
| Utilisateur (profil) | users/{uid} : nom complet, nom du commerce, e-mail, téléphone, zone de vente, date de création. L'identifiant est celui de Firebase Authentication. |
| Catégorie | users/{uid}/categories : nom de la catégorie et date de création. |
| Produit | users/{uid}/products : nom, catégorie, unité, prix d'achat, prix de vente, quantité en stock, seuil d'alerte, code-barres, dates de création et de modification. |
| Vente | users/{uid}/sales : liste des lignes vendues, total, bénéfice, date. Chaque ligne contient le produit, la quantité, le prix de vente et le coût d'achat au moment de la vente. |
| Mouvement de stock | users/{uid}/movements : produit, type (entrée, sortie, vente), quantité, note, référence de la vente éventuelle, date. |
| Indicateurs calculés | Chiffre d'affaires, bénéfice, valeur du stock, marge, top produits : calculés dans l'application à partir des données ci-dessus (non stockés). |

## 7. Technologies utilisées

| Catégorie | Choix |
|---|---|
| Langage / Framework | Dart · Flutter 3 (Material 3), cible Android |
| Stockage | Firebase : Cloud Firestore (base NoSQL dans le cloud, temps réel, cache hors-ligne) et Firebase Authentication (comptes e-mail / mot de passe) |
| Bibliothèques | firebase_core, firebase_auth, cloud_firestore, fl_chart (graphiques), intl (dates et montants en français) |
| Autres outils | Visual Studio Code, Android SDK et émulateur, Console Firebase, Git et GitHub, Chrome (tests de la version web) |

## 8. Organisation du travail

| Membre | Responsabilités |
|---|---|
| Koussay Jebali (responsable) | Travail individuel : analyse du besoin, rédaction du cahier des charges, conception (cas d'utilisation, navigation, modèle de données), maquettes et interfaces, configuration de Firebase (authentification, base, règles de sécurité), développement des fonctionnalités, tests, documentation et présentation. |

## 9. Planning prévisionnel

| N° | Étape | Contenu | Date prévue |
|---|---|---|---|
| 1 | Analyse et conception | Étude du besoin, fonctionnalités, diagrammes, modèle de données Firestore | 10/12/2026 |
| 2 | Développement des interfaces | Thème, navigation, écrans d'authentification, produits, caisse, tableau de bord | 10/12/2026 |
| 3 | Développement des fonctionnalités | Firebase Auth, Firestore, transactions de vente et de stock, alertes, statistiques | 10/12 – 11/12/2026 |
| 4 | Tests et corrections | Scénarios complets sur émulateur et navigateur, corrections, analyse statique | 11/12/2026 |
| 5 | Finalisation | Documentation, génération de l'APK, préparation de la démonstration | 11/12/2026 |
| — | Présentation | Démonstration en présentiel | Samedi 12/12/2026 |

## 10. Résultat attendu

Le résultat attendu est une application mobile Android complète et fonctionnelle, connectée à Firebase, dans laquelle toutes les fonctionnalités annoncées dans ce cahier des charges sont implémentées et testables.

**Livrables :**

- le code source Flutter commenté, organisé en couches (écrans, services, modèles) et publié sur GitHub ;
- le projet Firebase configuré (authentification, base Cloud Firestore et règles de sécurité) ;
- l'application installable (APK Android) et une version web pour une démonstration rapide ;
- le présent cahier des charges (DOCX / PDF) et les diagrammes de conception ;
- un scénario de démonstration permettant de parcourir toutes les fonctionnalités en moins de 10 minutes.

## Annexe A — Exigences non fonctionnelles

| Exigence | Description |
|---|---|
| Sécurité | Accès uniquement après authentification ; règles Firestore : un vendeur ne peut lire et écrire que sous users/{son uid}. |
| Intégrité des données | Ventes, mouvements et annulations exécutés en transactions : le stock ne peut jamais devenir négatif ni être modifié à moitié. |
| Performance | Mise à jour en temps réel des écrans (flux Firestore) ; une vente se valide en un seul appui. |
| Ergonomie | Interface en français, gros boutons, codes couleur (vert / orange / rouge), mode sombre, montants en dinars tunisiens avec 3 décimales. |
| Disponibilité | Cache local de Firestore : les données déjà chargées restent consultables sans réseau. |
| Maintenabilité | Code commenté en français, séparation écrans / services / modèles, analyse statique sans avertissement (flutter analyze). |

## Annexe B — Diagrammes de conception

**Diagramme de cas d'utilisation**

![Diagramme de cas d'utilisation](../conception/diagrammes/cas-utilisation.png)

**Architecture de l'application et services Firebase**

![Architecture de l'application et services Firebase](../conception/diagrammes/architecture.png)

**Carte de navigation entre les écrans**

![Carte de navigation entre les écrans](../conception/diagrammes/navigation.png)

**Modèle de données Cloud Firestore**

![Modèle de données Cloud Firestore](../conception/diagrammes/modele-donnees.png)

## Annexe C — Règles de sécurité Cloud Firestore

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Profil du vendeur : lisible et modifiable uniquement par lui-même.
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    // Sous-collections (categories, products, sales, movements).
    match /users/{userId}/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

## Annexe D — Scénario de démonstration

1. Créer un compte depuis l'écran d'inscription (ou se connecter avec le compte de démonstration).
2. Onglet « Plus » → « Charger les données de démonstration » : le tableau de bord se remplit.
3. Onglet « Produits » : rechercher, filtrer par catégorie, ouvrir une fiche, ajouter un produit.
4. Approvisionner un produit en stock faible depuis « Alertes de stock ».
5. Onglet « Vendre » : ajouter plusieurs produits au panier, valider, lire le ticket.
6. Vérifier que le stock a diminué et que le tableau de bord a changé en temps réel.
7. Onglet « Ventes » : filtrer par période, ouvrir une vente, l'annuler (le stock est rétabli).
8. Activer le mode sombre puis se déconnecter.
