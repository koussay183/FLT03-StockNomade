# -*- coding: utf-8 -*-
"""Contenu du cahier des charges (source unique pour le DOCX et le Markdown)."""

TITRE = "StockNomade — Mobile Stock Manager"
SOUS_TITRE = "Application de gestion de stock pour vendeurs ambulants"
SUJET = "FLT03"
AUTEUR = "Koussay Jebali"
EMAIL = "koussaybnit@gmail.com"
ENCADRANT = "M. Hamza Ben Khlifa"
DEPOT = "https://github.com/koussay183/FLT03-StockNomade"
DATE = "10 décembre 2026"

INFOS = [
    ("Titre du projet", f"{TITRE} ({SUJET}) — {SOUS_TITRE}"),
    ("Membres du groupe", f"{AUTEUR} (travail individuel)"),
    ("Responsable du groupe", f"{AUTEUR} — {EMAIL}"),
    ("Encadrant", ENCADRANT),
    ("Dépôt du code source", DEPOT),
]

DESCRIPTION = [
    "StockNomade est une application mobile Android développée avec Flutter. Elle permet à un vendeur "
    "ambulant (marchés hebdomadaires, plages, foires, festivals, vente en bord de route) de gérer son stock "
    "et ses ventes directement depuis son téléphone, sans ordinateur ni cahier papier.",
    "Le vendeur enregistre ses produits (prix d'achat, prix de vente, quantité, seuil d'alerte), "
    "approvisionne son stock, et encaisse ses ventes grâce à un écran « caisse » rapide : il touche les produits, "
    "ajuste les quantités, puis valide. Le stock est alors mis à jour automatiquement et un tableau de bord "
    "lui présente son chiffre d'affaires, son bénéfice, l'évolution sur 7 jours et ses meilleurs produits.",
    "Les données sont stockées dans le cloud avec Firebase (Authentication et Cloud Firestore) : chaque vendeur "
    "possède un compte personnel, ses données sont synchronisées en temps réel et restent consultables même "
    "en cas de perte du téléphone.",
]

PROBLEMATIQUE = [
    "Le vendeur ambulant travaille en mobilité, souvent seul, avec un stock limité qu'il transporte. "
    "Dans la pratique, la gestion se fait « de tête » ou sur un carnet, ce qui pose plusieurs problèmes :",
]
PROBLEMES = [
    "les ruptures de stock sont découvertes trop tard, au moment où le client demande le produit ;",
    "le vendeur ne connaît ni son chiffre d'affaires réel de la journée ni son bénéfice ;",
    "il est difficile de savoir quels produits se vendent le mieux et lesquels immobilisent de l'argent ;",
    "les erreurs de calcul et les oublis sont fréquents lorsque l'activité est intense ;",
    "les solutions de caisse existantes sont pensées pour des magasins fixes : coûteuses, complexes et "
    "dépendantes d'un ordinateur.",
]
PROBLEMATIQUE_FIN = (
    "Comment offrir à un vendeur ambulant un outil simple, rapide et fiable, utilisable d'une seule main sur "
    "son téléphone, pour suivre son stock et ses ventes en temps réel ?"
)

OBJECTIFS = [
    "Permettre la création d'un compte sécurisé et l'accès aux seules données du vendeur connecté.",
    "Gérer un catalogue de produits classés par catégories (ajout, modification, suppression, recherche).",
    "Suivre précisément le stock : approvisionnements, sorties (casse, perte, consommation) et historique.",
    "Encaisser une vente multi-produits en quelques secondes, avec mise à jour automatique et atomique du stock.",
    "Prévenir les ruptures grâce à des alertes de stock faible configurables par produit.",
    "Donner une vision claire de l'activité : chiffre d'affaires, bénéfice, ventes du jour, graphique sur 7 jours, "
    "top des produits vendus.",
    "Proposer une interface moderne (Material 3), en français, avec mode sombre, adaptée à un usage en extérieur.",
]

UTILISATEURS = [
    ("Vendeur ambulant (utilisateur principal)",
     "Marchand itinérant (marchés, plages, foires). Besoin : enregistrer ses ventes très vite, connaître son "
     "stock restant et être prévenu avant une rupture."),
    ("Petit commerçant (kiosque, étal, buvette saisonnière)",
     "Commerce fixe de petite taille sans logiciel de caisse. Besoin : remplacer le cahier papier par un suivi "
     "fiable du stock, des ventes et du bénéfice."),
    ("Évaluateur / utilisateur de démonstration",
     "Personne qui découvre l'application. Besoin : tester rapidement toutes les fonctionnalités grâce au "
     "chargement de données de démonstration réalistes."),
]

FONCTIONNALITES = [
    ("Inscription", "Création d'un compte (nom, nom du commerce, e-mail, mot de passe) avec validation des champs. "
     "Un profil et quatre catégories par défaut sont créés automatiquement."),
    ("Connexion / déconnexion", "Authentification par e-mail et mot de passe (Firebase Authentication), session "
     "conservée au redémarrage, messages d'erreur clairs en français."),
    ("Mot de passe oublié", "Envoi d'un e-mail de réinitialisation du mot de passe."),
    ("Gestion des catégories", "Ajouter, renommer et supprimer des catégories ; les produits concernés sont mis à jour "
     "automatiquement."),
    ("Gestion des produits", "Ajouter, modifier, supprimer un produit : nom, catégorie, unité, prix d'achat, prix de vente, "
     "quantité initiale, seuil d'alerte, code-barres (optionnel). Avertissement en cas de vente à perte."),
    ("Recherche et filtres", "Recherche instantanée par nom ou code-barres et filtrage par catégorie."),
    ("Mouvements de stock", "Approvisionnement (entrée) et sortie (perte, casse, consommation) avec note ; refus d'un stock "
     "négatif ; historique par produit et global, filtrable par type."),
    ("Vente (caisse)", "Panier multi-produits : toucher un produit pour l'ajouter, ajuster les quantités, total en direct. "
     "La validation est une transaction Firestore : le stock est vérifié puis diminué en une seule opération."),
    ("Historique des ventes", "Liste des ventes filtrée par période (jour, 7 jours, 30 jours, tout) avec totaux "
     "(chiffre d'affaires et bénéfice) ; détail de chaque vente sous forme de ticket et annulation avec remise en stock."),
    ("Tableau de bord", "Chiffre d'affaires et bénéfice du jour, nombre de ventes, valeur du stock, nombre d'alertes, "
     "graphique des ventes sur 7 jours et top 5 des produits."),
    ("Alertes de stock faible", "Liste des produits en rupture ou sous leur seuil d'alerte, avec approvisionnement direct."),
    ("Profil et paramètres", "Modification du profil (nom, commerce, téléphone, zone de vente), mode sombre, "
     "à propos, déconnexion."),
    ("Données de démonstration", "Chargement en un clic de 11 produits et d'une semaine de ventes réalistes pour "
     "présenter l'application."),
]

ECRANS = [
    ("Écran d'accueil (tableau de bord)", "Salutation, chiffre d'affaires du jour, 4 indicateurs, graphique 7 jours, "
     "top produits, aperçu des alertes et bouton « Nouvelle vente »."),
    ("Connexion", "Formulaire e-mail / mot de passe, liens vers l'inscription et le mot de passe oublié."),
    ("Inscription", "Formulaire de création de compte avec confirmation du mot de passe."),
    ("Mot de passe oublié", "Saisie de l'e-mail et envoi du lien de réinitialisation."),
    ("Liste des produits", "Recherche, filtres par catégorie, état du stock (En stock / Stock faible / Rupture)."),
    ("Fiche produit", "Stock, prix, marge, code-barres, boutons Approvisionner / Sortie et historique du produit."),
    ("Ajout / modification d'un produit", "Formulaire complet avec listes de catégories et d'unités."),
    ("Mouvement de stock", "Feuille du bas : choix entrée / sortie, quantité et note."),
    ("Nouvelle vente (caisse)", "Grille de produits, recherche, panier récapitulatif et bouton « Valider »."),
    ("Ticket de confirmation", "Détail de la vente validée : lignes, total et bénéfice."),
    ("Historique des ventes", "Filtre par période, totaux et liste des ventes."),
    ("Détail d'une vente", "Ticket complet et bouton d'annulation."),
    ("Alertes de stock", "Produits à réapprovisionner, triés par urgence."),
    ("Mouvements de stock", "Journal global filtrable (approvisionnement, sortie, vente)."),
    ("Catégories", "Liste avec ajout, renommage et suppression."),
    ("Mon profil", "Modification des informations du vendeur."),
    ("Plus (paramètres)", "Accès au profil, catégories, mouvements, alertes, mode sombre, données démo, déconnexion."),
]

DONNEES = [
    ("Utilisateur (profil)", "users/{uid} : nom complet, nom du commerce, e-mail, téléphone, zone de vente, date de "
     "création. L'identifiant est celui de Firebase Authentication."),
    ("Catégorie", "users/{uid}/categories : nom de la catégorie et date de création."),
    ("Produit", "users/{uid}/products : nom, catégorie, unité, prix d'achat, prix de vente, quantité en stock, "
     "seuil d'alerte, code-barres, dates de création et de modification."),
    ("Vente", "users/{uid}/sales : liste des lignes vendues, total, bénéfice, date. Chaque ligne contient le produit, "
     "la quantité, le prix de vente et le coût d'achat au moment de la vente."),
    ("Mouvement de stock", "users/{uid}/movements : produit, type (entrée, sortie, vente), quantité, note, référence de "
     "la vente éventuelle, date."),
    ("Indicateurs calculés", "Chiffre d'affaires, bénéfice, valeur du stock, marge, top produits : calculés dans "
     "l'application à partir des données ci-dessus (non stockés)."),
]

TECHNOLOGIES = [
    ("Langage / Framework", "Dart · Flutter 3 (Material 3), cible Android"),
    ("Stockage", "Firebase : Cloud Firestore (base NoSQL dans le cloud, temps réel, cache hors-ligne) et "
     "Firebase Authentication (comptes e-mail / mot de passe)"),
    ("Bibliothèques", "firebase_core, firebase_auth, cloud_firestore, fl_chart (graphiques), intl (dates et montants en "
     "français)"),
    ("Autres outils", "Visual Studio Code, Android SDK et émulateur, Console Firebase, Git et GitHub, "
     "Chrome (tests de la version web)"),
]

ORGANISATION = [
    (AUTEUR + " (responsable)",
     "Travail individuel : analyse du besoin, rédaction du cahier des charges, conception (cas d'utilisation, "
     "navigation, modèle de données), maquettes et interfaces, configuration de Firebase (authentification, base, "
     "règles de sécurité), développement des fonctionnalités, tests, documentation et présentation."),
]

PLANNING = [
    ("1", "Analyse et conception", "Étude du besoin, fonctionnalités, diagrammes, modèle de données Firestore",
     "10/12/2026"),
    ("2", "Développement des interfaces", "Thème, navigation, écrans d'authentification, produits, caisse, tableau de bord",
     "10/12/2026"),
    ("3", "Développement des fonctionnalités", "Firebase Auth, Firestore, transactions de vente et de stock, alertes, "
     "statistiques", "10/12 – 11/12/2026"),
    ("4", "Tests et corrections", "Scénarios complets sur émulateur et navigateur, corrections, analyse statique",
     "11/12/2026"),
    ("5", "Finalisation", "Documentation, génération de l'APK, préparation de la démonstration", "11/12/2026"),
    ("—", "Présentation", "Démonstration en présentiel", "Samedi 12/12/2026"),
]

RESULTAT = [
    "Le résultat attendu est une application mobile Android complète et fonctionnelle, connectée à Firebase, "
    "dans laquelle toutes les fonctionnalités annoncées dans ce cahier des charges sont implémentées et testables.",
]
LIVRABLES = [
    "le code source Flutter commenté, organisé en couches (écrans, services, modèles) et publié sur GitHub ;",
    "le projet Firebase configuré (authentification, base Cloud Firestore et règles de sécurité) ;",
    "l'application installable (APK Android) et une version web pour une démonstration rapide ;",
    "le présent cahier des charges (DOCX / PDF) et les diagrammes de conception ;",
    "un scénario de démonstration permettant de parcourir toutes les fonctionnalités en moins de 10 minutes.",
]

EXIGENCES_NF = [
    ("Sécurité", "Accès uniquement après authentification ; règles Firestore : un vendeur ne peut lire et écrire que "
     "sous users/{son uid}."),
    ("Intégrité des données", "Ventes, mouvements et annulations exécutés en transactions : le stock ne peut jamais "
     "devenir négatif ni être modifié à moitié."),
    ("Performance", "Mise à jour en temps réel des écrans (flux Firestore) ; une vente se valide en un seul appui."),
    ("Ergonomie", "Interface en français, gros boutons, codes couleur (vert / orange / rouge), mode sombre, montants "
     "en dinars tunisiens avec 3 décimales."),
    ("Disponibilité", "Cache local de Firestore : les données déjà chargées restent consultables sans réseau."),
    ("Maintenabilité", "Code commenté en français, séparation écrans / services / modèles, analyse statique sans "
     "avertissement (flutter analyze)."),
]

DIAGRAMMES = [
    ("cas-utilisation.png", "Diagramme de cas d'utilisation"),
    ("architecture.png", "Architecture de l'application et services Firebase"),
    ("navigation.png", "Carte de navigation entre les écrans"),
    ("modele-donnees.png", "Modèle de données Cloud Firestore"),
]

REGLES = """rules_version = '2';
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
}"""

SCENARIO = [
    "Créer un compte depuis l'écran d'inscription (ou se connecter avec le compte de démonstration).",
    "Onglet « Plus » → « Charger les données de démonstration » : le tableau de bord se remplit.",
    "Onglet « Produits » : rechercher, filtrer par catégorie, ouvrir une fiche, ajouter un produit.",
    "Approvisionner un produit en stock faible depuis « Alertes de stock ».",
    "Onglet « Vendre » : ajouter plusieurs produits au panier, valider, lire le ticket.",
    "Vérifier que le stock a diminué et que le tableau de bord a changé en temps réel.",
    "Onglet « Ventes » : filtrer par période, ouvrir une vente, l'annuler (le stock est rétabli).",
    "Activer le mode sombre puis se déconnecter.",
]
