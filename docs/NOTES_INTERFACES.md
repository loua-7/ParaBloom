# ParaBloom - Notes sur les interfaces

Ce document explique, écran par écran, à quoi sert chaque interface de l'application ParaBloom et ce que l'utilisateur peut y faire.
Il couvre l'application mobile (Flutter), puis le panneau d'administration (web).

## Charte graphique (identique dans l'application et dans l'administration)

- Fond de page lavande (`#F4EDF9`), cartes blanches avec une fine bordure (`#E4D8EC`) et coins arrondis : c'est le style de l'écran de connexion de l'administration, repris dans toute l'application.
- Boutons principaux violet foncé (`#3B1C4A`), accents et icônes violet (`#7B3FA0`), prix en violet foncé, promotions et erreurs en rose (`#D64572`).
- Design « flat » : aucune ombre, aucun dégradé. Police du système.
- Le logo est la fleur aquarelle sur fond blanc : uniquement des nuances de violet, comme sur la photo d'origine.

## Navigation générale

- **Téléphone** : barre en bas avec 4 onglets : Accueil, Catalogue, Panier (avec compteur), Profil.
- **Tablette / écran large (à partir de 720 px)** : la barre du bas devient un menu latéral, les grilles passent à 3 à 5 colonnes et le contenu est centré avec une largeur maximale.
- **Langues** : français (par défaut), anglais, arabe (affichage de droite à gauche). Le changement se fait dans Profil > Paramètres.

---

## A. Application mobile

### 1. Écran de démarrage
Affiche la fleur sur une carte blanche, le nom « ParaBloom » et le slogan pendant le chargement. Vérifie la session de l'utilisateur et la langue, puis ouvre l'accueil (ou l'introduction la première fois).

### 2. Introduction (3 écrans)
Présente l'application en trois écrans : « Bienvenue chez ParaBloom », « Livraison ou retrait » et « Suivez et recommandez ». Boutons « Passer » et « Suivant », puis « Commencer ». Affichée une seule fois.

### 3. Accueil
Page d'entrée de la boutique :
- **En-tête** : logo et nom, favoris (avec compteur), panier, notifications (avec badge).
- **Barre de recherche** qui ouvre l'écran de recherche.
- **Bannières promotionnelles** (carrousel) : offres du moment, ventes flash, nouveautés ; un appui ouvre la collection liée.
- **Catégories en icônes rondes** (Visage, Corps, Cheveux, Bébé, Compléments, Bio...) : un appui ouvre la page de la catégorie.
- **Ventes flash** avec compte à rebours, **Meilleures ventes**, **Nouveautés**, **Marques** (logos), **Recommandé pour vous**, **Récemment consultés**.
- Bandeau de réassurance (livraison offerte, paiement sécurisé, conseil du pharmacien), inscription à la newsletter, pied de page avec liens vers les pages d'information.
- Glisser vers le bas pour actualiser.

### 4. Recherche
- Suggestions en temps réel (produits, marques, catégories), insensibles aux accents et aux majuscules (« serum » trouve « Sérum »).
- Historique des recherches récentes, avec bouton pour l'effacer.
- Message « Aucun résultat » avec des propositions.

### 5. Catalogue
- Liste de tous les produits avec **pagination automatique** (chargement en faisant défiler).
- **Tri** : populaire, nouveautés, prix croissant / décroissant.
- **Filtres** dans une fenêtre qui monte du bas : catégories, marques, tranche de prix, besoins (peau sèche, anti-âge, bio, sans parabène), en stock, en promotion. Les filtres actifs s'affichent en pastilles que l'on peut retirer.
- Bascule **grille / liste**.
- **Carte produit** : photo, marque, nom, prix (ancien prix barré en promotion), note en étoiles, étiquette « Rupture », coeur pour les favoris.
- **Pages Marque, Catégorie et Collection** : même affichage, avec une bannière en tête.

### 6. Fiche produit
- **Galerie** de photos : balayer pour changer, pincer pour zoomer.
- Marque (lien vers la page de la marque), nom, note moyenne et répartition des avis.
- **Prix** TTC, promotion avec pourcentage, badge « En stock » / « Rupture », message « Plus que X en stock », date de livraison estimée.
- **Choix de la contenance** (par exemple 50 / 100 / 200 ml ou 30 / 60 gélules) : le prix, le stock et les images changent.
- **Accordéons** : description, conseils d'utilisation, composition (INCI), précautions d'emploi ; avertissement spécifique aux compléments alimentaires.
- **Avis vérifiés** (achat confirmé) avec tri, vote « utile » et formulaire pour donner son avis.
- « Complétez votre routine » et « Achetés ensemble » (ajout groupé), bouton de partage, coeur favoris.
- **Barre fixe en bas** : quantité (- 1 +) et « Ajouter au panier » avec le total de la ligne.

### 7. Panier
- Liste des articles (photo, nom, contenance, prix, quantité, suppression), limites de quantité selon le stock, avertissements si un prix ou un stock a changé.
- **Barre de progression** vers la livraison offerte, option « Enregistrer pour plus tard », suggestions complémentaires.
- **Code promo** validé instantanément (essayer BLOOM10 ou PARA20).
- Récapitulatif : sous-total, remise, livraison estimée, **total TTC** (dont TVA), bouton « Passer à la commande » (demande de se connecter si nécessaire).

### 8. Commande en 3 étapes
1. **Réception** : livraison standard ou express, ou retrait en pharmacie (liste des points de retrait avec horaires) ; choix ou ajout d'une adresse (bouton « Utiliser ma position ») ; note pour la commande.
2. **Paiement** : carte bancaire, portefeuille électronique ou paiement à la livraison / au retrait. Le paiement est simulé : aucune donnée de carte n'est enregistrée.
3. **Résumé** : articles, adresse, mode de paiement, total TTC, bouton « Confirmer et payer ».
Le serveur recalcule tous les montants et décrémente le stock pendant la validation.

### 9. Confirmation de commande
Animation de validation, numéro de commande (par exemple PB-2026001), points de fidélité gagnés, e-mail de confirmation, boutons « Suivre ma commande » et « Continuer mes achats ».

### 10. Suivi de commande
- **Frise à 4 étapes** avec dates : Commande reçue, En cours de préparation, En cours de livraison (ou Prête à être récupérée), Livrée (ou Retirée). Mise à jour automatique.
- Informations de livraison, articles, totaux, historique des statuts.
- **Annuler** (seulement tant que la commande est « reçue » ; le stock est restitué) et **télécharger la facture PDF**.

### 11. Mes commandes
Historique avec statut, date, montant. Boutons « Suivre » et **« Recommander »** : remet tous les articles dans le panier en un geste.

### 12. Mes essentiels
Liste des produits achetés le plus souvent, avec « Réapprovisionner » : favorise la fidélité (objectif du cahier des charges).

### 13. Favoris
Produits marqués avec le coeur ; message d'invitation à se connecter pour les invités.

### 14. Profil
- **Invité** : invitation à se connecter ou créer un compte.
- **Connecté** : nom, e-mail, niveau de fidélité, menu vers : Mes commandes, Mes essentiels, Mes adresses, Mes favoris, Fidélité, Notifications, Modifier mon profil, Paramètres, Contact, Panneau d'administration (pour le rôle administrateur), Déconnexion.

### 15. Connexion, inscription, mot de passe oublié
Carte blanche centrée avec la marque (même style que la connexion de l'administration). Validation des champs, messages d'erreur clairs, afficher / masquer le mot de passe. Le lien de réinitialisation est envoyé par e-mail et ne peut servir qu'une fois ; la demande est aussi transmise à l'administrateur (onglet « Demandes » du panneau d'administration), qui peut définir un nouveau mot de passe lui-même.

### 16. Modifier mon profil
Nom, e-mail, téléphone, changement de mot de passe et **suppression du compte** (anonymisation, conforme au RGPD).

### 17. Mes adresses
Carnet d'adresses (Maison, Bureau, Autre) : ajouter, modifier, supprimer. Le formulaire propose la **géolocalisation** (autorisation demandée, aperçu de carte, messages si la position est refusée ou indisponible).

### 18. Fidélité
Points gagnés à chaque commande, niveau (Bronze, Argent, Or) et progression vers le suivant, **récompenses** à échanger contre un code promo personnel que l'on peut copier.

### 19. Notifications
Messages de l'application (statut des commandes, offres). Les non-lues sont mises en évidence, un appui ouvre la commande concernée, « Tout marquer comme lu ». Pas de notification push native sur Android (voir limites).

### 20. Paramètres
Langue (français, anglais, arabe), notifications, gestion des cookies, à propos, confidentialité (RGPD) : **export de ses données** (fichier JSON du compte et des commandes) et suppression du compte.

### 21. Pages d'information
À propos, contact (formulaire), FAQ, conditions générales de vente, mentions légales, politique de confidentialité, cookies, livraison et retrait. Une bannière de consentement aux cookies s'affiche au premier lancement.

---

## B. Panneau d'administration (web : http://localhost:8080/admin)

Réservé au rôle administrateur. Les actions passent par l'API sécurisée (jeton JWT).

- **Connexion** : carte blanche sur fond lavande avec la marque ; identifiants définis par `ADMIN_EMAIL` et `ADMIN_PASSWORD`.
- **Tableau de bord** : ventes du jour, de la semaine et du mois, commandes par statut, meilleurs produits, alertes de stock bas.
- **Produits** : créer, modifier, supprimer, régler le stock et les prix, ajouter des photos (JPEG ou PNG, miniatures automatiques), gérer les variantes.
- **Marques** et **Catégories** : gérer les listes et leurs images.
- **Bannières** : gérer les bannières de l'accueil (image, lien).
- **Codes promo** : créer, activer, désactiver.
- **Commandes** : voir toutes les commandes, **changer le statut** (le client le voit dans sa frise), ajouter des notes internes, exporter en CSV.
- **Demandes** : liste des clients qui ont utilisé « Mot de passe oublié » (le nombre de demandes en attente s'affiche dans le titre de l'onglet). Pour chaque demande, l'administrateur peut **« Réinitialiser le mot de passe »** : il tape un nouveau mot de passe ou laisse le champ vide pour en générer un temporaire. Le mot de passe s'affiche une seule fois (bouton « Copier ») pour être communiqué au client, qui peut ensuite le changer dans Profil > Modifier mon profil. La demande passe à « Traitée » avec le nom de l'administrateur et la date ; on peut aussi l'**ignorer**. Un filtre permet de voir les demandes en attente, traitées, ignorées ou toutes.
- **Stock** : journal de tous les mouvements de stock (commande, annulation, correction).

## C. Ce qui est réel ou simulé

| Réel | Simulé ou limité |
|---|---|
| Comptes, commandes, stock, remises, TVA, facture PDF, historique, fidélité | Paiement (aucune donnée de carte), e-mails vers MailHog (boîte de test locale) |
| Géolocalisation de l'adresse | Pas de notification push native sur Android, pas de sélection d'adresse en déplaçant un repère sur une carte |
| Photos produits et marques (générées) | Marques fictives ; traductions anglais et arabe automatiques |
