# Couverture du cahier des charges ParaBloom

Légende : **Réalisé** = présent dans le code ; **Partiel** = présent avec une limite indiquée ; **Non réalisé**.
Les chemins sont relatifs au dossier `frontend/lib/` (application) ou `backend/` (API).

## Objectifs et cibles

| Exigence | État | Preuve / remarque |
|---|---|---|
| Expérience d'achat moderne et intuitive | Réalisé | `features/home`, `features/catalogue`, thème `core/theme/app_theme.dart` |
| Fidélité par réapprovisionnement rapide | Réalisé | « Recommander » `features/orders/reorder_actions.dart`, « Mes essentiels » `features/orders/essentials_screen.dart`, fidélité `features/loyalty` |
| Taux d'abandon de panier < 25 % | Partiel | Objectif de conception (panier clair, 3 étapes) ; non mesurable sans utilisateurs réels |
| Parcours de paiement en 3 étapes | Réalisé | `features/checkout/checkout_screen.dart` |
| Clients particuliers | Réalisé | application Flutter |
| Équipe d'administration (stocks, commandes, catalogue) | Réalisé | panneau `backend/src/main/resources/static/admin/`, contrôleurs `Admin*Controller` |

## Contraintes techniques et design

| Exigence | État | Preuve / remarque |
|---|---|---|
| Flutter / Dart | Réalisé | `frontend/` |
| Android | Partiel | code commun ; manifeste corrigé ; APK à générer avec `scripts/build-apk.ps1` (`docs/ANDROID.md`) |
| iOS | Partiel | même code ; compilation impossible sous Windows (Mac requis) |
| Smartphone et tablette | Réalisé | barre de navigation basse, rail latéral dès 720 px, grilles adaptatives (`core/widgets`) |
| Flat design, violet / violet foncé / blanc | Réalisé | `core/theme/app_theme.dart` (aucune ombre ni dégradé) |

## Interfaces

| Interface et élément | État | Preuve / remarque |
|---|---|---|
| 1. Accueil : en-tête (compte, notifications avec badge, panier avec compteur) | Réalisé | `features/home/home_screen.dart` |
| 1. Barre de recherche « Chercher un produit, une marque... » | Réalisé | `features/home`, `features/search/search_screen.dart` |
| 1. Accès rapide aux catégories (icônes rondes) | Réalisé | `_CategoryTile` dans `home_screen.dart` |
| 1. Bannières promotionnelles (carrousel) | Réalisé | `home_screen.dart`, bannières gérées dans l'admin |
| 2. Filtres avancés (fenêtre inférieure) | Réalisé | `features/catalogue/catalogue_screen.dart` |
| 2. Liste / grille | Réalisé | bouton de bascule dans `catalogue_screen.dart` |
| 2. Tri prix, populaire, nouveautés | Réalisé | `ProductController`, `providers/catalogue_provider.dart` |
| 2. Filtres marque, prix, besoins, stock | Réalisé | idem |
| 2. Vignettes (photo, marque, nom, prix barré, étoiles, avis) | Réalisé | cartes produit dans `core/widgets` |
| 3. Carrousel photo avec zoom | Réalisé | `features/product/product_screen.dart` (`Hero`, `InteractiveViewer`) |
| 3. Prix / promo, badges En stock / Rupture | Réalisé | idem |
| 3. Sélecteur de contenance | Réalisé | variantes avec prix et images propres (migrations V3, V9) |
| 3. Accordéons (description, conseils, INCI, précautions) | Réalisé | `ExpansionTile` dans `product_screen.dart` |
| 3. Avis vérifiés, « Achetés ensemble » | Réalisé | `ReviewController`, `product_screen.dart` |
| 3. Barre fixe quantité et ajout au panier | Réalisé | `product_screen.dart` |
| 4. Panier : liste, quantités, suppression | Réalisé | `features/cart/cart_screen.dart` |
| 4. Code promo avec validation instantanée | Réalisé | `PromoController`, `providers/promo_provider.dart` |
| 4. Sous-total, remises, livraison, total TTC, « Passer à la commande » | Réalisé | `cart_screen.dart` |
| 5. Étape 1 : livraison à domicile, adresse par géolocalisation ou carte | Partiel | formulaire d'adresse, bouton « Utiliser ma position », aperçu de carte (`docs/GEOLOCATION.md`) ; pas de sélection en déplaçant un repère |
| 5. Étape 1 : retrait en pharmacie (Click & Collect) | Réalisé | points de retrait et horaires (`PickupPointController`) |
| 5. Étape 2 : carte, portefeuille électronique, paiement à la livraison | Réalisé | paiement simulé |
| 5. Étape 3 : résumé et « Confirmer et payer » | Réalisé | `checkout_screen.dart` |
| 6. Suivi : frise dynamique à 4 étapes (reçue, préparation, livraison / prête, livrée / retirée) | Réalisé | `features/orders/order_tracking_screen.dart`, actualisation toutes les 15 s |
| 6. Informations de livraison | Réalisé | idem |
| 7. Profil : informations et mot de passe | Réalisé | `features/profile/profile_edit_screen.dart` |
| 7. Carnet d'adresses (Maison, Bureau) | Réalisé | `features/profile/addresses_screen.dart` |
| 7. Historique et bouton « Recommander » | Réalisé | `features/orders/orders_screen.dart` |
| 7. Liste d'envies | Réalisé | `features/wishlist/wishlist_screen.dart` |
| 7. Paramètres : notifications push, langue, RGPD | Partiel | réglage et notifications dans l'application ; pas de push natif Android ; export et suppression de compte réels |

## Livrables

| Livrable | État | Remarque |
|---|---|---|
| Code source complet (projet VS Code) | Réalisé | dossier du projet, historique Git |
| Maquettes Flutter | Réalisé | écrans exécutables ; joindre des captures d'écran au rapport |
| Application compilée Android (APK) | Partiel | `scripts/build-apk.ps1` ; dépend de l'installation du SDK Android |
| Application compilée iOS | Non réalisé | nécessite un Mac |
| Réunions de suivi hebdomadaires | Hors code | à documenter dans le rapport |

## Éléments ajoutés au-delà du cahier

Panneau d'administration web, trois langues (français, anglais, arabe), programme de fidélité, facture PDF, annulation de commande avec restauration du stock, export et suppression des données (RGPD), pages d'aide (FAQ, contact, CGV, mentions légales, confidentialité), journal des mouvements de stock, documentation d'API (Swagger).
