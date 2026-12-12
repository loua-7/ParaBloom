# ParaBloom - Application mobile de parapharmacie

Projet : application mobile e-commerce de parapharmacie (soins, beauté, hygiène, hygiène bébé, compléments alimentaires), disponible 24h/24.

## 1. Objectifs

- Offrir une expérience d'achat moderne et intuitive.
- Améliorer la fidélité grâce au réapprovisionnement rapide (bouton « Recommander », liste « Mes essentiels », points de fidélité).
- Parcours de paiement en **3 étapes** : Réception, Paiement, Résumé.
- Donner à l'équipe de gestion un outil pour le catalogue, le stock et les commandes (panneau d'administration).

## 2. Architecture

```mermaid
flowchart LR
  A["Application Flutter<br/>Android, iOS, Web"] -->|"HTTP JSON + jeton JWT"| B["API REST Spring Boot"]
  P["Panneau admin /admin"] --> B
  B --> C[("PostgreSQL 17<br/>migrations Flyway")]
  B --> D["Médias /media<br/>images produits"]
  B --> E["E-mails (MailHog en test)"]
```

| Couche | Technologie |
|---|---|
| Application mobile | Flutter / Dart, Provider (gestion d'état), thème Material 3 « flat » : fond lavande, cartes blanches bordées, boutons violet foncé (même style que l'écran de connexion de l'administration) |
| API | Spring Boot 3.5, Spring Security + JWT, Bean Validation, springdoc (Swagger) |
| Base de données | PostgreSQL 17, schéma géré uniquement par Flyway (11 migrations), Hibernate en mode `validate` |
| Langues | Français (par défaut), anglais, arabe (affichage de droite à gauche), via fichiers ARB |
| Tests | Tests d'intégration backend (JUnit), tests unitaires et widgets Flutter |

Le détail de chaque écran est dans `docs/NOTES_INTERFACES.md`.

## 3. Fonctionnalités (selon le cahier des charges)

| Écran | Ce qui est réalisé |
|---|---|
| 1. Accueil | En-tête (compte, notifications avec badge, panier avec compteur), recherche, catégories en icônes rondes, bannières promotionnelles (carrousel), ventes flash, nouveautés, marques |
| 2. Recherche et catalogue | Recherche avec suggestions (insensible aux accents), filtres avancés en fenêtre inférieure (marque, prix, besoins, stock), tri (prix, populaire, nouveautés), vue grille / liste, pagination |
| 3. Fiche produit | Galerie photos avec zoom, prix et promotion, badges En stock / Rupture, choix de la contenance, accordéons (description, conseils, composition INCI, précautions), avis vérifiés, « Achetés ensemble », barre fixe quantité + ajout au panier |
| 4. Panier | Quantités, suppression, enregistrer pour plus tard, code promo validé instantanément, barre de progression de la livraison offerte, total TTC |
| 5. Commande et paiement | 3 étapes : livraison à domicile (adresses enregistrées, géolocalisation) ou retrait en pharmacie ; paiement (carte, portefeuille électronique, à la livraison) ; résumé et « Confirmer et payer » |
| 6. Suivi de commande | Frise à 4 étapes avec horodatage, mise à jour automatique, annulation tant que la commande est « reçue », facture PDF |
| 7. Profil et historique | Informations et mot de passe, carnet d'adresses, historique avec « Recommander », liste d'envies, points de fidélité, paramètres (notifications, langue, RGPD : export et suppression du compte) |
| Administration | Tableau de bord, produits, marques, catégories, bannières, codes promo, commandes et statuts, export CSV, demandes de mot de passe oublié (réinitialisation par l'administrateur), journal des mouvements de stock |

## 4. Base de données

Schéma complet : `database/er-diagram.md`. Tables principales : `users`, `addresses`, `products`, `product_variants`, `product_images`, `brands`, `categories`, `orders`, `order_items`, `order_status_history`, `reviews`, `promo_codes`, `notifications`, `stock_audit_log`.

Points importants :
- Le **serveur recalcule tous les montants** (prix, remise, TVA, livraison) : le client n'envoie que les identifiants, tailles et quantités.
- Le stock est verrouillé et décrémenté dans la même transaction que la commande, puis restauré en cas d'annulation.
- Les lignes de commande conservent une copie du nom et du prix du produit.

## 5. Sécurité

- Mots de passe hachés (BCrypt), authentification par jeton JWT sans session.
- Rôles USER et ADMIN ; les routes `/api/admin/**` sont réservées à l'administrateur ; un client ne peut lire que ses propres données.
- Limitation de débit sur la connexion et l'inscription, en-têtes de sécurité, validation des entrées.
- Réinitialisation de mot de passe par jeton à usage unique et à durée limitée.
- Détails et simplifications volontaires : `docs/SECURITY.md`.

## 6. Qualité

- Dernier contrôle consigné dans `docs/PROGRESS.md` : 65 tests backend et 55 tests Flutter réussis, `flutter analyze` sans erreur.
- Vérification complète en une commande : `.\scripts\check-all.ps1`.

## 7. Démonstration (5 minutes)

Avant la démonstration : démarrer PostgreSQL, puis `.\scripts\start-backend.ps1` et `.\scripts\start-frontend.ps1` (voir `QUICKSTART.md`). Comptes : client `demo@parabloom.com` / `Demo123!`, administrateur `admin@parabloom.com` / `Admin123!`.

1. Ouvrir l'application : écran d'accueil (bannières, catégories rondes, ventes flash).
2. Chercher « serum » : le résultat apparaît même sans accent. Ouvrir les filtres, choisir une marque et « en stock ».
3. Ouvrir un produit : zoom sur la photo, changer la contenance (le prix change), ouvrir « Composition (INCI) ».
4. Ajouter au panier, aller au panier, saisir le code `BLOOM10` : la remise s'affiche, observer la barre de livraison offerte.
5. Se connecter avec le compte demo, « Passer à la commande » : étape 1 (adresse ou « Utiliser ma position »), étape 2 (paiement), étape 3 (résumé), « Confirmer et payer ».
6. Écran de suivi : montrer la frise et télécharger la facture PDF.
7. Dans un autre onglet, ouvrir `http://localhost:8080/admin`, se connecter, changer le statut de la commande ; revenir dans l'application : la frise avance.
8. Profil : historique, bouton « Recommander », points de fidélité, liste d'envies.
9. Mot de passe oublié : sur l'écran de connexion, saisir `demo@parabloom.com` ; dans l'administration, onglet « Demandes », cliquer sur « Réinitialiser le mot de passe » et montrer le mot de passe généré.
10. Réglages : passer la langue en arabe pour montrer l'affichage de droite à gauche, puis élargir la fenêtre pour montrer la mise en page tablette.

## 8. Réel ou simulé

| Élément | État |
|---|---|
| API, base de données, authentification, commandes, stock, facture PDF | Réels |
| Paiement par carte / portefeuille | Simulé (aucune donnée de carte n'est enregistrée) |
| E-mails | Envoyés vers MailHog en environnement de test (boîte locale) |
| Notifications | Dans l'application (navigateur sur le web) ; pas de notification push native Android |
| Photos produits, marques | Images générées, marques fictives |
| Traductions anglais et arabe | Générées automatiquement, relecture conseillée |
| CGV, mentions légales, politique de confidentialité | Textes modèles |
| iOS | Même code Flutter ; la compilation exige un Mac |

## 9. Limites et évolutions

- Paiement réel (fournisseur de paiement), e-mails réels, notifications push (Firebase), hébergement HTTPS.
- Sélection d'adresse en déplaçant un repère sur une carte interactive (aujourd'hui : géolocalisation et aperçu de carte).
- Mesure réelle du taux d'abandon de panier (objectif < 25 %) avec des statistiques d'usage.
- Textes juridiques et allégations santé à faire valider par un pharmacien ou un juriste.
