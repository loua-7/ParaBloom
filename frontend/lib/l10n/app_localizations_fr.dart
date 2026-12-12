// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'ParaBloom';

  @override
  String get appTagline => 'Votre parapharmacie en ligne';

  @override
  String get appFooter => 'ParaBloom · Parapharmacie en ligne';

  @override
  String get appCopyright => '© 2026 ParaBloom — Démonstration';

  @override
  String get loading => 'Chargement…';

  @override
  String get loadingCatalogue => 'Chargement du catalogue…';

  @override
  String get loadingProduct => 'Chargement du produit…';

  @override
  String get loadingReviews => 'Chargement des avis…';

  @override
  String get loadingAddresses => 'Chargement de vos adresses…';

  @override
  String get loadingOrders => 'Chargement de vos commandes…';

  @override
  String get loadingFavourites => 'Chargement de vos favoris…';

  @override
  String get loadingOrder => 'Chargement de votre commande…';

  @override
  String get retry => 'Réessayer';

  @override
  String get errorTitle => 'Oups, un imprévu';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get delete => 'Supprimer';

  @override
  String get close => 'Fermer';

  @override
  String get edit => 'Modifier';

  @override
  String get add => 'Ajouter';

  @override
  String get seeAll => 'Voir tout';

  @override
  String get back => 'Retour';

  @override
  String get continueLabel => 'Continuer';

  @override
  String get search => 'Rechercher';

  @override
  String get clear => 'Effacer';

  @override
  String get all => 'Tout';

  @override
  String get apply => 'Appliquer';

  @override
  String get free => 'Offerte';

  @override
  String get view => 'Voir';

  @override
  String get share => 'Partager';

  @override
  String get comingSoon => 'Cette page arrive bientôt.';

  @override
  String get requiredField => 'Ce champ est obligatoire';

  @override
  String get navHome => 'Accueil';

  @override
  String get navCatalogue => 'Catalogue';

  @override
  String get navCart => 'Panier';

  @override
  String get navProfile => 'Profil';

  @override
  String get notifications => 'Notifications';

  @override
  String homeGreeting(String name) {
    return 'Bonjour $name !';
  }

  @override
  String get homeGreetingGuest => 'Bonjour !';

  @override
  String get homeSubtitle => 'Votre parapharmacie en ligne, livrée avec soin.';

  @override
  String get searchHint => 'Rechercher un produit, une marque…';

  @override
  String get byNeed => 'Par besoin';

  @override
  String get bestSellers => 'Meilleures ventes';

  @override
  String get flashSales => 'Ventes flash';

  @override
  String get newArrivals => 'Nouveautés';

  @override
  String get recommendedForYou => 'Recommandé pour vous';

  @override
  String get recentlyViewed => 'Vus récemment';

  @override
  String get ourBrands => 'Nos maisons';

  @override
  String trustFreeDelivery(String amount) {
    return 'Livraison offerte dès $amount';
  }

  @override
  String get trustSecurePayment => 'Paiement sécurisé';

  @override
  String get trustPharmacist => 'Conseils pharmacie';

  @override
  String get trustReturns => 'Retours faciles sous 30 jours';

  @override
  String get newsletterTitle => 'Restons en contact';

  @override
  String get newsletterBody => 'Recevez nos conseils et offres, sans spam.';

  @override
  String get newsletterHint => 'Votre adresse e-mail';

  @override
  String get newsletterButton => 'Je m\'inscris';

  @override
  String get newsletterThanks => 'Merci ! Votre inscription est enregistrée.';

  @override
  String get newsletterInvalid => 'Saisissez une adresse e-mail valide.';

  @override
  String get footerAbout => 'À propos';

  @override
  String get footerHelp => 'Aide';

  @override
  String get footerLegal => 'Informations légales';

  @override
  String get footerContact => 'Contact';

  @override
  String get footerShipping => 'Livraison';

  @override
  String get footerReturns => 'Retours';

  @override
  String get footerPrivacy => 'Confidentialité';

  @override
  String get footerTerms => 'CGV';

  @override
  String flashEndsIn(String time) {
    return 'Se termine dans $time';
  }

  @override
  String get flashEnded => 'Offre terminée';

  @override
  String get promoTitle => 'Jusqu\'à -20 %';

  @override
  String promoBody(String amount) {
    return 'Avec le code PARA20 sur votre panier. Livraison offerte dès $amount après remise.';
  }

  @override
  String get promoShopNow => 'J\'en profite';

  @override
  String get categoryTitle => 'Catégories';

  @override
  String get catalogueTitle => 'Catalogue';

  @override
  String resultOne(int count) {
    return '$count produit';
  }

  @override
  String resultsMany(int count) {
    return '$count produits';
  }

  @override
  String get filters => 'Filtres';

  @override
  String get clearAll => 'Tout effacer';

  @override
  String get filterCategories => 'Catégories';

  @override
  String get filterBrands => 'Marques';

  @override
  String get filterNeeds => 'Besoins';

  @override
  String get filterPrice => 'Prix';

  @override
  String get inStockOnly => 'En stock uniquement';

  @override
  String get onSaleOnly => 'En promotion';

  @override
  String get sortPopular => 'Popularité';

  @override
  String get sortPriceAsc => 'Prix croissant';

  @override
  String get sortPriceDesc => 'Prix décroissant';

  @override
  String get sortRating => 'Mieux notés';

  @override
  String get sortNewest => 'Nouveautés';

  @override
  String get noResultsTitle => 'Aucun produit trouvé';

  @override
  String get noResultsSubtitle =>
      'Essayez un autre mot-clé ou retirez des filtres.';

  @override
  String get recentSearches => 'Recherches récentes';

  @override
  String get clearHistory => 'Effacer l\'historique';

  @override
  String get suggestionsProducts => 'Produits';

  @override
  String get suggestionsBrands => 'Marques';

  @override
  String get suggestionsCategories => 'Catégories';

  @override
  String get gridView => 'Grille';

  @override
  String get listView => 'Liste';

  @override
  String productsIn(String name) {
    return 'Produits · $name';
  }

  @override
  String get activeFilters => 'Filtres actifs';

  @override
  String get applyFilters => 'Voir les produits';

  @override
  String filterCount(int count) {
    return '$count';
  }

  @override
  String get quickFilters => 'Filtres rapides';

  @override
  String get onSale => 'En promotion';

  @override
  String get newIn => 'Nouveau';

  @override
  String get brandPageTitle => 'Marque';

  @override
  String get categoryPageTitle => 'Catégorie';

  @override
  String get searchTapHint => 'Saisissez au moins 2 caractères';

  @override
  String get description => 'Description';

  @override
  String get ingredients => 'Ingrédients (INCI)';

  @override
  String get usageAdvice => 'Conseils d\'utilisation';

  @override
  String get precautions => 'Précautions d\'emploi';

  @override
  String get sizeLabel => 'Contenance';

  @override
  String get quantityLabel => 'Quantité';

  @override
  String get inStockLabel => 'En stock';

  @override
  String lowStock(int count) {
    return 'Plus que $count en stock';
  }

  @override
  String get outOfStock => 'Rupture de stock';

  @override
  String get addToCart => 'Ajouter au panier';

  @override
  String get addedShort => 'Ajouté';

  @override
  String get quantityDecrease => 'Diminuer la quantité';

  @override
  String get quantityIncrease => 'Augmenter la quantité';

  @override
  String productCardLabel(String name, String brand, String price) {
    return '$name par $brand, $price';
  }

  @override
  String get unavailable => 'Produit indisponible';

  @override
  String addedToCart(String name) {
    return '$name ajouté au panier.';
  }

  @override
  String get viewCart => 'Voir';

  @override
  String get wishlistAdd => 'Ajouter aux favoris';

  @override
  String get wishlistRemove => 'Retirer des favoris';

  @override
  String get loginWishlist => 'Connectez-vous pour ajouter un favori.';

  @override
  String get loginReview => 'Connectez-vous pour laisser un avis.';

  @override
  String ratingSummary(String rating, int count) {
    return '$rating · $count avis';
  }

  @override
  String reviewsTitle(int count) {
    return 'Avis ($count)';
  }

  @override
  String get writeReview => 'Écrire un avis';

  @override
  String get noReviewsTitle => 'Aucun avis pour le moment';

  @override
  String get noReviewsSubtitle =>
      'Soyez la première personne à partager votre expérience.';

  @override
  String get verifiedPurchase => 'Achat vérifié';

  @override
  String helpfulCount(int count) {
    return 'Utile ($count)';
  }

  @override
  String get helpfulThanks => 'Merci pour votre vote.';

  @override
  String get reviewDialogTitle => 'Votre avis';

  @override
  String get reviewHint => 'Partagez votre expérience…';

  @override
  String get publish => 'Publier';

  @override
  String get thanksReview => 'Merci pour votre avis !';

  @override
  String deliveryEstimate(String date) {
    return 'Livraison estimée le $date';
  }

  @override
  String get freePickup => 'Retrait gratuit';

  @override
  String vatIncludedLabel(String rate) {
    return 'Prix TTC · TVA $rate %';
  }

  @override
  String get supplementDisclaimer =>
      'Ce produit est un complément alimentaire, il ne remplace pas une alimentation variée et équilibrée.';

  @override
  String get pharmacistAdviceTitle => 'Le conseil de nos pharmaciens';

  @override
  String get pharmacistAdviceBody =>
      'Utilisez ce soin dans le cadre d\'une routine régulière. En cas de doute, demandez conseil à votre pharmacien.';

  @override
  String get completeRoutine => 'Complétez votre routine';

  @override
  String get boughtTogether => 'Achetés ensemble';

  @override
  String bundleAddTotal(String amount) {
    return 'Ajouter les deux · $amount';
  }

  @override
  String get bundleAdded => 'Les deux produits ont été ajoutés au panier.';

  @override
  String get shareProduct => 'Partager le produit';

  @override
  String get shareCopied => 'Lien du produit copié.';

  @override
  String get brandLink => 'Voir la marque';

  @override
  String get starDistribution => 'Répartition des notes';

  @override
  String get reviewSortRecent => 'Plus récents';

  @override
  String get reviewSortRating => 'Meilleures notes';

  @override
  String get reviewSortHelpful => 'Plus utiles';

  @override
  String saleLabel(int percent) {
    return '-$percent %';
  }

  @override
  String get newLabel => 'Nouveau';

  @override
  String loyaltyPoints(int count) {
    return '$count points fidélité';
  }

  @override
  String get loginToVote => 'Connectez-vous pour voter.';

  @override
  String cartTitle(int count) {
    return 'Mon panier ($count)';
  }

  @override
  String get emptyCartTitle => 'Votre panier est vide';

  @override
  String get emptyCartBody =>
      'Parcourez le catalogue et ajoutez vos essentiels beauté.';

  @override
  String get discoverCatalogue => 'Découvrir le catalogue';

  @override
  String freeDeliveryRemaining(String amount) {
    return 'Plus que $amount pour la livraison offerte.';
  }

  @override
  String get freeDeliveryReached => 'Livraison offerte débloquée !';

  @override
  String get promoCode => 'Code promo';

  @override
  String get promoHint => 'BLOOM10 ou PARA20';

  @override
  String get remove => 'Retirer';

  @override
  String promoApplied(String code, int percent) {
    return 'Code $code appliqué : -$percent %';
  }

  @override
  String get subtotal => 'Sous-total';

  @override
  String get discountLabel => 'Remise';

  @override
  String get deliveryLabel => 'Livraison';

  @override
  String get totalLabel => 'Total';

  @override
  String get checkout => 'Passer la commande';

  @override
  String get continueShopping => 'Continuer mes achats';

  @override
  String vatLine(String rate, String amount) {
    return 'Dont TVA ($rate %) : $amount';
  }

  @override
  String get clearCart => 'Vider';

  @override
  String itemOne(int count) {
    return '$count article';
  }

  @override
  String itemsMany(int count) {
    return '$count articles';
  }

  @override
  String get checkoutTitle => 'Commande';

  @override
  String get stepReception => 'Réception';

  @override
  String get stepPayment => 'Paiement';

  @override
  String get stepSummary => 'Confirmation';

  @override
  String get receptionMode => 'Mode de réception';

  @override
  String get deliveryOption => 'Livraison';

  @override
  String get pickupOption => 'Retrait';

  @override
  String get freeInPharmacy => 'Gratuit en pharmacie';

  @override
  String get deliveryAddress => 'Adresse de livraison';

  @override
  String get noAddressStored =>
      'Vous n\'avez pas encore d\'adresse enregistrée. Ajoutez-en une pour continuer.';

  @override
  String get addAddress => 'Ajouter une adresse';

  @override
  String get pickupPointAddress =>
      'ParaBloom Pharmacie\n12 rue de la Santé, 75014 Paris';

  @override
  String get pickupHours => 'Retrait du lundi au samedi, 9 h – 19 h.';

  @override
  String get paymentMode => 'Mode de paiement';

  @override
  String get cardPayment => 'Carte bancaire';

  @override
  String get walletPayment => 'Portefeuille ParaBloom';

  @override
  String get codPayment => 'Paiement à la livraison';

  @override
  String get cardHint => 'Paiement simulé, aucun débit réel.';

  @override
  String get walletHint => 'Solde de démonstration.';

  @override
  String get codHint => 'Réglez le livreur en espèces.';

  @override
  String get simulatedPayment =>
      'Le paiement est simulé pour cette démonstration : aucune carte n\'est débitée.';

  @override
  String get orderSummary => 'Récapitulatif';

  @override
  String payAmount(String amount) {
    return 'Payer $amount';
  }

  @override
  String get addressToConfirm => 'Adresse à confirmer';

  @override
  String get errorEmptyCart => 'Votre panier est vide.';

  @override
  String get chooseAddress => 'Choisissez une adresse de livraison.';

  @override
  String get backToCart => 'Panier';

  @override
  String get receptionLabel => 'Réception';

  @override
  String get paymentLabelCheckout => 'Paiement';

  @override
  String get pickupInPharmacy => 'Retrait en pharmacie';

  @override
  String deliveryFeeShort(String fee, String threshold) {
    return '$fee · offerte dès $threshold';
  }

  @override
  String get loginTitle => 'Connexion';

  @override
  String get welcomeBack => 'Bon retour parmi nous';

  @override
  String get loginSubtitle =>
      'Connectez-vous pour retrouver vos commandes, vos adresses et vos favoris.';

  @override
  String get emailLabel => 'Adresse e-mail';

  @override
  String get passwordLabel => 'Mot de passe';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get loginButton => 'Se connecter';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get accountCreated => 'Votre compte ParaBloom est créé.';

  @override
  String get welcomeMessage => 'Bienvenue chez ParaBloom !';

  @override
  String get registerTitle => 'Créer un compte';

  @override
  String get registerSubtitle =>
      'Créez votre compte pour commander et suivre vos livraisons.';

  @override
  String get registerHeading => 'Rejoignez ParaBloom';

  @override
  String get fullName => 'Nom complet';

  @override
  String get phoneOptional => 'Téléphone (facultatif)';

  @override
  String get passwordMin => 'Mot de passe (8 caractères minimum)';

  @override
  String get confirmPassword => 'Confirmer le mot de passe';

  @override
  String get createMyAccount => 'Créer mon compte';

  @override
  String get alreadyAccount => 'J\'ai déjà un compte';

  @override
  String get nameRequired => 'Le nom est obligatoire';

  @override
  String get emailRequired => 'L\'e-mail est obligatoire';

  @override
  String get emailInvalid => 'Adresse e-mail invalide';

  @override
  String get passwordRequired => 'Le mot de passe est obligatoire';

  @override
  String get passwordMinError =>
      'Le mot de passe doit contenir au moins 8 caractères';

  @override
  String get passwordsMismatch => 'Les mots de passe ne correspondent pas';

  @override
  String get forgotTitle => 'Réinitialiser votre mot de passe';

  @override
  String get forgotSubtitle =>
      'Saisissez l\'adresse e-mail de votre compte. Si elle existe, un lien de réinitialisation vous sera envoyé et votre demande sera transmise à l\'administrateur, qui peut aussi vous communiquer un nouveau mot de passe.';

  @override
  String get sendLink => 'Envoyer le lien';

  @override
  String get backToLogin => 'Retour à la connexion';

  @override
  String get errorOccurred => 'Une erreur est survenue.';

  @override
  String get apiTimeout => 'Le serveur met trop de temps à répondre.';

  @override
  String get apiOffline => 'Impossible de joindre le serveur.';

  @override
  String get apiInvalidRequest => 'La requête est invalide.';

  @override
  String get apiAuthenticationRequired => 'Authentification requise.';

  @override
  String get apiForbidden => 'Accès refusé.';

  @override
  String get apiNotFound => 'Élément introuvable.';

  @override
  String get apiConflict => 'Un conflit est survenu.';

  @override
  String get apiInvalidResponse => 'Réponse du serveur invalide.';

  @override
  String get promoEnterCode => 'Saisissez un code promo.';

  @override
  String get promoInvalidCode => 'Code promo invalide.';

  @override
  String get standardVariant => 'Standard';

  @override
  String pointsShort(int points) {
    return '$points pts';
  }

  @override
  String get myAccount => 'Mon compte';

  @override
  String get accountPromptTitle => 'Votre compte ParaBloom';

  @override
  String get accountPromptSubtitle =>
      'Connectez-vous pour suivre vos commandes, gérer vos adresses et vos favoris.';

  @override
  String guestPerksFreeDelivery(String amount) {
    return 'Livraison offerte dès $amount';
  }

  @override
  String get guestPerksPickup => 'Retrait gratuit en pharmacie';

  @override
  String get guestPerksFavourites => 'Favoris synchronisés';

  @override
  String get statOrders => 'Commandes';

  @override
  String get statFavourites => 'Favoris';

  @override
  String get statStatus => 'Statut';

  @override
  String get statusClient => 'Client';

  @override
  String get statusAdmin => 'Admin';

  @override
  String get myOrders => 'Mes commandes';

  @override
  String get myOrdersSubtitle => 'Suivi et historique';

  @override
  String get myAddresses => 'Mes adresses';

  @override
  String get myAddressesSubtitle => 'Livraison et facturation';

  @override
  String get myFavourites => 'Mes favoris';

  @override
  String favouritesCount(int count) {
    return '$count produit enregistré';
  }

  @override
  String get adminPanel => 'Panneau d\'administration';

  @override
  String get adminPanelSubtitle => 'Accessible depuis le navigateur';

  @override
  String get adminDialogTitle => 'Administration ParaBloom';

  @override
  String get adminDialogBody =>
      'Ouvrez le panneau d\'administration dans votre navigateur pour gérer les produits, les stocks et les commandes.';

  @override
  String get settings => 'Paramètres';

  @override
  String get settingsSubtitle => 'Notifications et informations';

  @override
  String get logout => 'Se déconnecter';

  @override
  String get logoutSubtitle => 'À bientôt !';

  @override
  String get logoutConfirm => 'Se déconnecter ?';

  @override
  String get logoutBody => 'Vous pourrez vous reconnecter à tout moment.';

  @override
  String get editProfile => 'Modifier mon profil';

  @override
  String get profileUpdated => 'Profil mis à jour.';

  @override
  String get myInfo => 'Mes informations';

  @override
  String get currentPassword => 'Mot de passe actuel';

  @override
  String get newPassword => 'Nouveau mot de passe (8 caractères min.)';

  @override
  String get changePassword => 'Modifier le mot de passe';

  @override
  String get sensitiveZone => 'Zone sensible';

  @override
  String get deleteAccount => 'Supprimer mon compte';

  @override
  String get deleteAccountConfirm => 'Supprimer définitivement votre compte ?';

  @override
  String get deleteAccountBody =>
      'Cette action est irréversible. Vos commandes sont anonymisées.';

  @override
  String get passwordChanged => 'Mot de passe modifié.';

  @override
  String get passwordMinSnack =>
      'Le nouveau mot de passe doit contenir au moins 8 caractères.';

  @override
  String get addressesTitle => 'Mes adresses';

  @override
  String get addAddressShort => 'Ajouter';

  @override
  String get noAddressesTitle => 'Aucune adresse enregistrée';

  @override
  String get noAddressesSubtitle => 'Ajoutez une adresse pour vos livraisons.';

  @override
  String get deleteAddressTitle => 'Supprimer cette adresse ?';

  @override
  String get deleteAddressBody => 'Cette action est définitive.';

  @override
  String get editAddress => 'Modifier l\'adresse';

  @override
  String get newAddress => 'Nouvelle adresse';

  @override
  String get labelField => 'Libellé (Maison, Bureau…)';

  @override
  String get streetField => 'Adresse';

  @override
  String get cityField => 'Ville';

  @override
  String get postcodeField => 'Code postal';

  @override
  String get useMyLocation => 'Utiliser ma position';

  @override
  String get locating => 'Localisation en cours…';

  @override
  String get removeLocation => 'Retirer la position';

  @override
  String locationCaptured(String coords) {
    return 'Position enregistrée : $coords';
  }

  @override
  String get locationServiceDisabled =>
      'Activez la localisation de votre appareil pour utiliser cette fonction.';

  @override
  String get locationPermissionDenied =>
      'Localisation refusée. Vous pouvez saisir l\'adresse manuellement.';

  @override
  String get locationPermissionDeniedForever =>
      'Localisation bloquée. Autorisez-la dans les réglages du navigateur ou de l\'appareil.';

  @override
  String get locationTimeout =>
      'La position n\'a pas pu être obtenue. Réessayez.';

  @override
  String get locationUnsupported =>
      'La localisation n\'est pas disponible sur cet appareil.';

  @override
  String get locationError => 'Impossible d\'obtenir votre position.';

  @override
  String get locationMapAttribution => 'Carte © OpenStreetMap';

  @override
  String get phoneField => 'Téléphone';

  @override
  String get saveAddress => 'Enregistrer';

  @override
  String get labelRequired => 'Le libellé est obligatoire';

  @override
  String get streetRequired => 'L\'adresse est obligatoire';

  @override
  String get cityRequired => 'La ville est obligatoire';

  @override
  String get phoneRequired => 'Le téléphone est obligatoire';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get notificationsSection => 'Notifications';

  @override
  String get orderUpdates => 'Suivi de commande';

  @override
  String get orderUpdatesSubtitle => 'Alertes à chaque changement de statut.';

  @override
  String get offersPromos => 'Offres et promotions';

  @override
  String get offersPromosSubtitle => 'Codes promo et nouveautés ParaBloom.';

  @override
  String get applicationSection => 'Application';

  @override
  String get versionLabel => 'Version';

  @override
  String get serverLabel => 'Serveur';

  @override
  String get languageLabel => 'Langue';

  @override
  String get marketLabel => 'Marché';

  @override
  String get aboutSection => 'À propos';

  @override
  String get aboutBody =>
      'Parapharmacie en ligne : soins visage et corps, cheveux, hygiène, bébé et compléments. Conseils et sélection réalisés avec des pharmaciens.';

  @override
  String demoLine(String fee, String threshold) {
    return 'Paiement simulé · Livraison $fee · Offerte dès $threshold · Retrait gratuit';
  }

  @override
  String get frenchLanguage => 'Français';

  @override
  String get englishLanguage => 'English';

  @override
  String get arabicLanguage => 'العربية';

  @override
  String get marketFrance => 'France (EUR)';

  @override
  String get marketUK => 'Royaume-Uni (GBP)';

  @override
  String get marketTunisia => 'Tunisie (TND)';

  @override
  String get languageChanged => 'Langue mise à jour.';

  @override
  String get marketChanged => 'Marché mis à jour.';

  @override
  String get ordersTitle => 'Mes commandes';

  @override
  String get noOrdersTitle => 'Aucune commande pour le moment';

  @override
  String get noOrdersBody => 'Vos commandes et leur suivi apparaîtront ici.';

  @override
  String orderArticles(int count) {
    return '$count article';
  }

  @override
  String orderedOn(String date) {
    return 'Commandé le $date';
  }

  @override
  String get trackingTitle => 'Suivi de commande';

  @override
  String get refresh => 'Actualiser';

  @override
  String get orderNotFound => 'Commande introuvable.';

  @override
  String updateFailed(String error) {
    return 'Actualisation impossible : $error';
  }

  @override
  String get orderDeliveredTitle => 'Commande livrée';

  @override
  String get orderDeliveredBody =>
      'Merci pour votre confiance. À bientôt sur ParaBloom !';

  @override
  String get orderPreparingBody =>
      'Nous préparons votre commande avec soin. Cette page se met à jour automatiquement.';

  @override
  String get articlesTitle => 'Articles';

  @override
  String get deliverySection => 'Livraison';

  @override
  String get pickupAddress =>
      'Retrait en pharmacie\n12 rue de la Santé, 75014 Paris';

  @override
  String paymentPrefix(String method) {
    return 'Paiement : $method';
  }

  @override
  String get statusReceived => 'Reçue';

  @override
  String get statusPreparing => 'En préparation';

  @override
  String get statusInDelivery => 'En livraison';

  @override
  String get statusDelivered => 'Livrée';

  @override
  String notificationOrder(String reference, String status) {
    return 'Commande $reference · $status';
  }

  @override
  String get noNotificationsTitle => 'Aucune notification';

  @override
  String get noNotificationsBody =>
      'Vous serez informé du suivi de vos commandes ici.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String priceIncVat(String rate) {
    return 'Prix TTC · TVA $rate %';
  }

  @override
  String get loginCheckout => 'Connectez-vous pour finaliser votre commande.';

  @override
  String get wishlistGuestTitle => 'Vos favoris vous attendent';

  @override
  String get wishlistGuestBody =>
      'Connectez-vous pour retrouver les produits que vous avez enregistrés.';

  @override
  String get noFavouritesTitle => 'Aucun favori pour le moment';

  @override
  String get noFavouritesBody =>
      'Touchez le cœur d\'un produit pour le retrouver ici.';

  @override
  String get versionValue => '1.0.0 (démo)';

  @override
  String get statusCancelled => 'Annulée';

  @override
  String get pointsLabel => 'Points fidélité';

  @override
  String get loyaltyTitle => 'Mes points fidélité';

  @override
  String get loyaltySubtitle =>
      'Cumulez des points à chaque commande et échangez-les contre des remises.';

  @override
  String get tierBronze => 'Bronze';

  @override
  String get tierSilver => 'Argent';

  @override
  String get tierGold => 'Or';

  @override
  String loyaltyNextTier(int points, String tier) {
    return '$points points avant le niveau $tier';
  }

  @override
  String loyaltyProgress(int current, int goal) {
    return '$current / $goal points';
  }

  @override
  String get loyaltyRewards => 'Récompenses';

  @override
  String loyaltyRewardDesc(int percent, String code) {
    return '-$percent % avec le code $code';
  }

  @override
  String get redeem => 'Échanger';

  @override
  String redeemConfirmTitle(int points) {
    return 'Échanger $points points ?';
  }

  @override
  String redeemConfirmBody(int percent) {
    return 'Vous obtiendrez un code promo de -$percent %.';
  }

  @override
  String get redeemSuccessTitle => 'Votre code promo';

  @override
  String redeemSuccessBody(String code) {
    return 'Utilisez le code $code dans votre panier.';
  }

  @override
  String get copyCode => 'Copier le code';

  @override
  String get codeCopied => 'Code copié.';

  @override
  String get loyaltyEmpty =>
      'Passez une commande pour gagner vos premiers points.';

  @override
  String pointsEarned(int points) {
    return 'Vous avez gagné $points points avec cette commande.';
  }

  @override
  String get myEssentials => 'Mes essentiels';

  @override
  String get essentialsSubtitle => 'Vos produits les plus commandés.';

  @override
  String get essentialsEmptyTitle => 'Aucun essentiel pour le moment';

  @override
  String get essentialsEmptyBody =>
      'Vos produits récurrents apparaîtront ici après vos commandes.';

  @override
  String get replenish => 'Réapprovisionner';

  @override
  String get reorder => 'Recommander';

  @override
  String reorderAdded(int count) {
    return '$count article(s) ajouté(s) au panier.';
  }

  @override
  String get reorderReminderTitle => 'Il est temps de réapprovisionner';

  @override
  String reorderReminderBody(int days) {
    return 'Votre dernière commande date de $days jours. Pensez à vos essentiels.';
  }

  @override
  String get reorderReminderAction => 'Voir mes essentiels';

  @override
  String get orderTimeline => 'Suivi détaillé';

  @override
  String get cancelOrder => 'Annuler la commande';

  @override
  String get cancelOrderConfirm => 'Annuler cette commande ?';

  @override
  String get cancelOrderBody =>
      'Les produits seront remis en stock et les points gagnés retirés.';

  @override
  String get orderCancelled => 'Commande annulée.';

  @override
  String get downloadInvoice => 'Télécharger la facture';

  @override
  String get invoiceUnavailable => 'Facture indisponible.';

  @override
  String get invoiceDownloaded => 'Facture téléchargée.';

  @override
  String invoiceTitle(String reference) {
    return 'Facture $reference';
  }

  @override
  String get orderNotes => 'Note de commande';

  @override
  String get orderNotesHint => 'Instructions de livraison, code d\'accès…';

  @override
  String get pickupPointTitle => 'Point de retrait';

  @override
  String get pickupPointChoose => 'Choisissez une pharmacie';

  @override
  String get pickupPointRequired => 'Choisissez un point de retrait.';

  @override
  String pickupHoursLabel(String hours) {
    return 'Horaires : $hours';
  }

  @override
  String get deliveryStandard => 'Livraison standard';

  @override
  String get deliveryExpress => 'Livraison express';

  @override
  String deliveryStandardFee(String fee) {
    return '$fee · sous 2 à 4 jours';
  }

  @override
  String deliveryExpressFee(String fee) {
    return '+$fee · sous 24 h';
  }

  @override
  String get confirmationTitle => 'Commande confirmée !';

  @override
  String confirmationBody(String name, String reference) {
    return 'Merci $name, votre commande $reference est bien reçue.';
  }

  @override
  String get confirmationEmail =>
      'Un e-mail de confirmation vient de vous être envoyé.';

  @override
  String get confirmationTrack => 'Suivre ma commande';

  @override
  String get confirmationContinue => 'Continuer mes achats';

  @override
  String freeDeliveryProgress(String remaining) {
    return '$remaining avant la livraison offerte';
  }

  @override
  String get saveForLater => 'Pour plus tard';

  @override
  String get savedForLaterTitle => 'Gardés pour plus tard';

  @override
  String get moveToCart => 'Remettre au panier';

  @override
  String priceChanged(String price) {
    return 'Le prix de cet article a changé : $price.';
  }

  @override
  String get priceChangedApply => 'Mettre à jour';

  @override
  String stockChanged(int count) {
    return 'Stock disponible : $count. Quantité ajustée.';
  }

  @override
  String onlyXLeft(int count) {
    return 'Plus que $count en stock';
  }

  @override
  String get youMayAlsoLike => 'Complétez votre routine';

  @override
  String get markAllRead => 'Tout marquer comme lu';

  @override
  String get deviceNotifications => 'Notifications sur cet appareil';

  @override
  String get deviceNotificationsSubtitle =>
      'Alertes système lorsque l\'application est ouverte.';

  @override
  String get notificationPermissionDenied => 'Notifications système refusées.';

  @override
  String notificationDeviceBody(String reference, String status) {
    return 'Votre commande $reference est maintenant : $status.';
  }

  @override
  String get onboardingTitle1 => 'Bienvenue chez ParaBloom';

  @override
  String get onboardingBody1 =>
      'Votre parapharmacie en ligne, avec des conseils de pharmaciens.';

  @override
  String get onboardingTitle2 => 'Livraison ou retrait';

  @override
  String onboardingBody2(String amount) {
    return 'Livraison offerte dès $amount, ou retrait gratuit en pharmacie.';
  }

  @override
  String get onboardingTitle3 => 'Suivez et recommandez';

  @override
  String get onboardingBody3 =>
      'Suivez vos commandes, téléchargez vos factures et recommandez en un geste.';

  @override
  String get onboardingSkip => 'Passer';

  @override
  String get onboardingNext => 'Suivant';

  @override
  String get onboardingStart => 'C\'est parti';

  @override
  String onboardingPage(int current, int total) {
    return 'Page $current sur $total';
  }

  @override
  String get faqTitle => 'Questions fréquentes';

  @override
  String get faqSubtitle => 'Livraison, retours, paiement…';

  @override
  String get contactTitle => 'Contact';

  @override
  String get contactSubtitle => 'Notre équipe vous répond.';

  @override
  String get contactIntro =>
      'Une question ? Notre équipe vous répond sous 24 h ouvrées.';

  @override
  String get contactName => 'Votre nom';

  @override
  String get contactEmail => 'Votre e-mail';

  @override
  String get contactMessage => 'Votre message';

  @override
  String get contactSend => 'Envoyer le message';

  @override
  String get contactSent => 'Message envoyé. Nous vous répondons rapidement.';

  @override
  String contactEmailUs(String email) {
    return 'Écrire à $email';
  }

  @override
  String contactCallUs(String phone) {
    return 'Appeler $phone';
  }

  @override
  String get faqQ1 => 'Quels sont les délais de livraison ?';

  @override
  String get faqA1 =>
      'La livraison standard arrive sous 2 à 4 jours ouvrés. L\'express arrive sous 24 h. Le retrait en pharmacie est gratuit et disponible sous 2 h.';

  @override
  String get faqQ2 => 'La livraison est-elle offerte ?';

  @override
  String faqA2(String amount) {
    return 'La livraison est offerte dès $amount après remise. Le retrait en pharmacie reste gratuit sans minimum.';
  }

  @override
  String get faqQ3 => 'Comment suivre ma commande ?';

  @override
  String get faqA3 =>
      'Ouvrez Mes commandes pour voir la timeline détaillée, télécharger votre facture ou recommander en un geste.';

  @override
  String get faqQ4 => 'Puis-je annuler ma commande ?';

  @override
  String get faqA4 =>
      'Oui, tant que la commande est au statut « Reçue ». Les produits sont alors remis en stock et les points retirés.';

  @override
  String get faqQ5 => 'Le paiement est-il réel ?';

  @override
  String get faqA5 =>
      'Non. Cette démonstration simule le paiement : aucun montant n\'est débité.';

  @override
  String get legalTitle => 'Informations légales';

  @override
  String get legalSubtitle => 'CGV, mentions légales, confidentialité.';

  @override
  String get termsTitle => 'Conditions générales de vente';

  @override
  String get mentionsTitle => 'Mentions légales';

  @override
  String get privacyTitle => 'Politique de confidentialité';

  @override
  String get cookiesTitle => 'Cookies et consentement';

  @override
  String get termsBody =>
      'ParaBloom est une démonstration. Les commandes, paiements et livraisons sont simulés. Les prix sont affichés TTC, la TVA est de 20 %. Le droit de rétractation de 14 jours s\'applique aux produits non ouverts. Les produits de parapharmacie ne remplacent pas un avis médical.';

  @override
  String get mentionsBody =>
      'ParaBloom — démonstration pédagogique. Siège fictif : 12 rue de la Santé, 75014 Paris. Directeur de publication : l\'équipe ParaBloom. Hébergement : environnement local de démonstration. Contact : contact@parabloom.fr.';

  @override
  String get privacyBody =>
      'Nous conservons votre nom, e-mail, téléphone, adresses et commandes pour traiter vos achats. Vous pouvez exporter ou supprimer vos données depuis Paramètres. Aucune donnée n\'est revendue. Les paiements sont simulés et aucune donnée bancaire n\'est collectée.';

  @override
  String get cookiesBody =>
      'Les cookies essentiels gardent votre panier et votre session. Les cookies de mesure et de personnalisation sont optionnels et peuvent être refusés sans bloquer le site.';

  @override
  String get storesTitle => 'Nos points de retrait';

  @override
  String get storesSubtitle => 'Trouvez la pharmacie la plus proche.';

  @override
  String get acceptAll => 'Tout accepter';

  @override
  String get rejectOptional => 'Refuser les optionnels';

  @override
  String get savePreferences => 'Enregistrer mes choix';

  @override
  String get cookieEssential => 'Cookies essentiels';

  @override
  String get cookieEssentialBody =>
      'Nécessaires au panier, à la connexion et à la sécurité.';

  @override
  String get cookieAnalytics => 'Mesure d\'audience';

  @override
  String get cookieAnalyticsBody =>
      'Nous aide à améliorer les parcours, de façon anonyme.';

  @override
  String get cookieMarketing => 'Personnalisation marketing';

  @override
  String get cookieMarketingBody =>
      'Recommandations et offres adaptées à vos achats.';

  @override
  String get cookieConsentSaved => 'Préférences enregistrées.';

  @override
  String get cookieBannerBody =>
      'Nous utilisons des cookies essentiels et, avec votre accord, des cookies de mesure et de personnalisation.';

  @override
  String get cookieManage => 'Gérer';

  @override
  String get cookieAccept => 'Accepter';

  @override
  String get privacySection => 'Données personnelles';

  @override
  String get downloadData => 'Télécharger mes données';

  @override
  String get downloadDataSubtitle =>
      'Export JSON de votre compte et de vos commandes.';

  @override
  String get deleteAccountSubtitle =>
      'Suppression définitive de votre compte et de vos données.';

  @override
  String get deleteAccountDone => 'Votre compte a été supprimé.';

  @override
  String get exportReady => 'Export téléchargé.';

  @override
  String exportFailed(String error) {
    return 'Export impossible : $error';
  }

  @override
  String get reorderReminders => 'Rappels de réapprovisionnement';

  @override
  String get reorderRemindersSubtitle =>
      'Suggérer vos essentiels après 30 jours.';

  @override
  String get legalSection => 'Aide et informations';

  @override
  String get useCode => 'Utiliser ce code';

  @override
  String get notEnoughPoints => 'Pas assez de points.';
}
