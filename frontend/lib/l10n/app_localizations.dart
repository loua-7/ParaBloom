import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appName.
  ///
  /// In fr, this message translates to:
  /// **'ParaBloom'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In fr, this message translates to:
  /// **'Votre parapharmacie en ligne'**
  String get appTagline;

  /// No description provided for @appFooter.
  ///
  /// In fr, this message translates to:
  /// **'ParaBloom · Parapharmacie en ligne'**
  String get appFooter;

  /// No description provided for @appCopyright.
  ///
  /// In fr, this message translates to:
  /// **'© 2026 ParaBloom — Démonstration'**
  String get appCopyright;

  /// No description provided for @loading.
  ///
  /// In fr, this message translates to:
  /// **'Chargement…'**
  String get loading;

  /// No description provided for @loadingCatalogue.
  ///
  /// In fr, this message translates to:
  /// **'Chargement du catalogue…'**
  String get loadingCatalogue;

  /// No description provided for @loadingProduct.
  ///
  /// In fr, this message translates to:
  /// **'Chargement du produit…'**
  String get loadingProduct;

  /// No description provided for @loadingReviews.
  ///
  /// In fr, this message translates to:
  /// **'Chargement des avis…'**
  String get loadingReviews;

  /// No description provided for @loadingAddresses.
  ///
  /// In fr, this message translates to:
  /// **'Chargement de vos adresses…'**
  String get loadingAddresses;

  /// No description provided for @loadingOrders.
  ///
  /// In fr, this message translates to:
  /// **'Chargement de vos commandes…'**
  String get loadingOrders;

  /// No description provided for @loadingFavourites.
  ///
  /// In fr, this message translates to:
  /// **'Chargement de vos favoris…'**
  String get loadingFavourites;

  /// No description provided for @loadingOrder.
  ///
  /// In fr, this message translates to:
  /// **'Chargement de votre commande…'**
  String get loadingOrder;

  /// No description provided for @retry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get retry;

  /// No description provided for @errorTitle.
  ///
  /// In fr, this message translates to:
  /// **'Oups, un imprévu'**
  String get errorTitle;

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get delete;

  /// No description provided for @close.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get close;

  /// No description provided for @edit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get add;

  /// No description provided for @seeAll.
  ///
  /// In fr, this message translates to:
  /// **'Voir tout'**
  String get seeAll;

  /// No description provided for @back.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get back;

  /// No description provided for @continueLabel.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get continueLabel;

  /// No description provided for @search.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher'**
  String get search;

  /// No description provided for @clear.
  ///
  /// In fr, this message translates to:
  /// **'Effacer'**
  String get clear;

  /// No description provided for @all.
  ///
  /// In fr, this message translates to:
  /// **'Tout'**
  String get all;

  /// No description provided for @apply.
  ///
  /// In fr, this message translates to:
  /// **'Appliquer'**
  String get apply;

  /// No description provided for @free.
  ///
  /// In fr, this message translates to:
  /// **'Offerte'**
  String get free;

  /// No description provided for @view.
  ///
  /// In fr, this message translates to:
  /// **'Voir'**
  String get view;

  /// No description provided for @share.
  ///
  /// In fr, this message translates to:
  /// **'Partager'**
  String get share;

  /// No description provided for @comingSoon.
  ///
  /// In fr, this message translates to:
  /// **'Cette page arrive bientôt.'**
  String get comingSoon;

  /// No description provided for @requiredField.
  ///
  /// In fr, this message translates to:
  /// **'Ce champ est obligatoire'**
  String get requiredField;

  /// No description provided for @navHome.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get navHome;

  /// No description provided for @navCatalogue.
  ///
  /// In fr, this message translates to:
  /// **'Catalogue'**
  String get navCatalogue;

  /// No description provided for @navCart.
  ///
  /// In fr, this message translates to:
  /// **'Panier'**
  String get navCart;

  /// No description provided for @navProfile.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @notifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @homeGreeting.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour {name} !'**
  String homeGreeting(String name);

  /// No description provided for @homeGreetingGuest.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour !'**
  String get homeGreetingGuest;

  /// No description provided for @homeSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre parapharmacie en ligne, livrée avec soin.'**
  String get homeSubtitle;

  /// No description provided for @searchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un produit, une marque…'**
  String get searchHint;

  /// No description provided for @byNeed.
  ///
  /// In fr, this message translates to:
  /// **'Par besoin'**
  String get byNeed;

  /// No description provided for @bestSellers.
  ///
  /// In fr, this message translates to:
  /// **'Meilleures ventes'**
  String get bestSellers;

  /// No description provided for @flashSales.
  ///
  /// In fr, this message translates to:
  /// **'Ventes flash'**
  String get flashSales;

  /// No description provided for @newArrivals.
  ///
  /// In fr, this message translates to:
  /// **'Nouveautés'**
  String get newArrivals;

  /// No description provided for @recommendedForYou.
  ///
  /// In fr, this message translates to:
  /// **'Recommandé pour vous'**
  String get recommendedForYou;

  /// No description provided for @recentlyViewed.
  ///
  /// In fr, this message translates to:
  /// **'Vus récemment'**
  String get recentlyViewed;

  /// No description provided for @ourBrands.
  ///
  /// In fr, this message translates to:
  /// **'Nos maisons'**
  String get ourBrands;

  /// No description provided for @trustFreeDelivery.
  ///
  /// In fr, this message translates to:
  /// **'Livraison offerte dès {amount}'**
  String trustFreeDelivery(String amount);

  /// No description provided for @trustSecurePayment.
  ///
  /// In fr, this message translates to:
  /// **'Paiement sécurisé'**
  String get trustSecurePayment;

  /// No description provided for @trustPharmacist.
  ///
  /// In fr, this message translates to:
  /// **'Conseils pharmacie'**
  String get trustPharmacist;

  /// No description provided for @trustReturns.
  ///
  /// In fr, this message translates to:
  /// **'Retours faciles sous 30 jours'**
  String get trustReturns;

  /// No description provided for @newsletterTitle.
  ///
  /// In fr, this message translates to:
  /// **'Restons en contact'**
  String get newsletterTitle;

  /// No description provided for @newsletterBody.
  ///
  /// In fr, this message translates to:
  /// **'Recevez nos conseils et offres, sans spam.'**
  String get newsletterBody;

  /// No description provided for @newsletterHint.
  ///
  /// In fr, this message translates to:
  /// **'Votre adresse e-mail'**
  String get newsletterHint;

  /// No description provided for @newsletterButton.
  ///
  /// In fr, this message translates to:
  /// **'Je m\'inscris'**
  String get newsletterButton;

  /// No description provided for @newsletterThanks.
  ///
  /// In fr, this message translates to:
  /// **'Merci ! Votre inscription est enregistrée.'**
  String get newsletterThanks;

  /// No description provided for @newsletterInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez une adresse e-mail valide.'**
  String get newsletterInvalid;

  /// No description provided for @footerAbout.
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get footerAbout;

  /// No description provided for @footerHelp.
  ///
  /// In fr, this message translates to:
  /// **'Aide'**
  String get footerHelp;

  /// No description provided for @footerLegal.
  ///
  /// In fr, this message translates to:
  /// **'Informations légales'**
  String get footerLegal;

  /// No description provided for @footerContact.
  ///
  /// In fr, this message translates to:
  /// **'Contact'**
  String get footerContact;

  /// No description provided for @footerShipping.
  ///
  /// In fr, this message translates to:
  /// **'Livraison'**
  String get footerShipping;

  /// No description provided for @footerReturns.
  ///
  /// In fr, this message translates to:
  /// **'Retours'**
  String get footerReturns;

  /// No description provided for @footerPrivacy.
  ///
  /// In fr, this message translates to:
  /// **'Confidentialité'**
  String get footerPrivacy;

  /// No description provided for @footerTerms.
  ///
  /// In fr, this message translates to:
  /// **'CGV'**
  String get footerTerms;

  /// No description provided for @flashEndsIn.
  ///
  /// In fr, this message translates to:
  /// **'Se termine dans {time}'**
  String flashEndsIn(String time);

  /// No description provided for @flashEnded.
  ///
  /// In fr, this message translates to:
  /// **'Offre terminée'**
  String get flashEnded;

  /// No description provided for @promoTitle.
  ///
  /// In fr, this message translates to:
  /// **'Jusqu\'à -20 %'**
  String get promoTitle;

  /// No description provided for @promoBody.
  ///
  /// In fr, this message translates to:
  /// **'Avec le code PARA20 sur votre panier. Livraison offerte dès {amount} après remise.'**
  String promoBody(String amount);

  /// No description provided for @promoShopNow.
  ///
  /// In fr, this message translates to:
  /// **'J\'en profite'**
  String get promoShopNow;

  /// No description provided for @categoryTitle.
  ///
  /// In fr, this message translates to:
  /// **'Catégories'**
  String get categoryTitle;

  /// No description provided for @catalogueTitle.
  ///
  /// In fr, this message translates to:
  /// **'Catalogue'**
  String get catalogueTitle;

  /// No description provided for @resultOne.
  ///
  /// In fr, this message translates to:
  /// **'{count} produit'**
  String resultOne(int count);

  /// No description provided for @resultsMany.
  ///
  /// In fr, this message translates to:
  /// **'{count} produits'**
  String resultsMany(int count);

  /// No description provided for @filters.
  ///
  /// In fr, this message translates to:
  /// **'Filtres'**
  String get filters;

  /// No description provided for @clearAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout effacer'**
  String get clearAll;

  /// No description provided for @filterCategories.
  ///
  /// In fr, this message translates to:
  /// **'Catégories'**
  String get filterCategories;

  /// No description provided for @filterBrands.
  ///
  /// In fr, this message translates to:
  /// **'Marques'**
  String get filterBrands;

  /// No description provided for @filterNeeds.
  ///
  /// In fr, this message translates to:
  /// **'Besoins'**
  String get filterNeeds;

  /// No description provided for @filterPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix'**
  String get filterPrice;

  /// No description provided for @inStockOnly.
  ///
  /// In fr, this message translates to:
  /// **'En stock uniquement'**
  String get inStockOnly;

  /// No description provided for @onSaleOnly.
  ///
  /// In fr, this message translates to:
  /// **'En promotion'**
  String get onSaleOnly;

  /// No description provided for @sortPopular.
  ///
  /// In fr, this message translates to:
  /// **'Popularité'**
  String get sortPopular;

  /// No description provided for @sortPriceAsc.
  ///
  /// In fr, this message translates to:
  /// **'Prix croissant'**
  String get sortPriceAsc;

  /// No description provided for @sortPriceDesc.
  ///
  /// In fr, this message translates to:
  /// **'Prix décroissant'**
  String get sortPriceDesc;

  /// No description provided for @sortRating.
  ///
  /// In fr, this message translates to:
  /// **'Mieux notés'**
  String get sortRating;

  /// No description provided for @sortNewest.
  ///
  /// In fr, this message translates to:
  /// **'Nouveautés'**
  String get sortNewest;

  /// No description provided for @noResultsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun produit trouvé'**
  String get noResultsTitle;

  /// No description provided for @noResultsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Essayez un autre mot-clé ou retirez des filtres.'**
  String get noResultsSubtitle;

  /// No description provided for @recentSearches.
  ///
  /// In fr, this message translates to:
  /// **'Recherches récentes'**
  String get recentSearches;

  /// No description provided for @clearHistory.
  ///
  /// In fr, this message translates to:
  /// **'Effacer l\'historique'**
  String get clearHistory;

  /// No description provided for @suggestionsProducts.
  ///
  /// In fr, this message translates to:
  /// **'Produits'**
  String get suggestionsProducts;

  /// No description provided for @suggestionsBrands.
  ///
  /// In fr, this message translates to:
  /// **'Marques'**
  String get suggestionsBrands;

  /// No description provided for @suggestionsCategories.
  ///
  /// In fr, this message translates to:
  /// **'Catégories'**
  String get suggestionsCategories;

  /// No description provided for @gridView.
  ///
  /// In fr, this message translates to:
  /// **'Grille'**
  String get gridView;

  /// No description provided for @listView.
  ///
  /// In fr, this message translates to:
  /// **'Liste'**
  String get listView;

  /// No description provided for @productsIn.
  ///
  /// In fr, this message translates to:
  /// **'Produits · {name}'**
  String productsIn(String name);

  /// No description provided for @activeFilters.
  ///
  /// In fr, this message translates to:
  /// **'Filtres actifs'**
  String get activeFilters;

  /// No description provided for @applyFilters.
  ///
  /// In fr, this message translates to:
  /// **'Voir les produits'**
  String get applyFilters;

  /// No description provided for @filterCount.
  ///
  /// In fr, this message translates to:
  /// **'{count}'**
  String filterCount(int count);

  /// No description provided for @quickFilters.
  ///
  /// In fr, this message translates to:
  /// **'Filtres rapides'**
  String get quickFilters;

  /// No description provided for @onSale.
  ///
  /// In fr, this message translates to:
  /// **'En promotion'**
  String get onSale;

  /// No description provided for @newIn.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau'**
  String get newIn;

  /// No description provided for @brandPageTitle.
  ///
  /// In fr, this message translates to:
  /// **'Marque'**
  String get brandPageTitle;

  /// No description provided for @categoryPageTitle.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get categoryPageTitle;

  /// No description provided for @searchTapHint.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez au moins 2 caractères'**
  String get searchTapHint;

  /// No description provided for @description.
  ///
  /// In fr, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @ingredients.
  ///
  /// In fr, this message translates to:
  /// **'Ingrédients (INCI)'**
  String get ingredients;

  /// No description provided for @usageAdvice.
  ///
  /// In fr, this message translates to:
  /// **'Conseils d\'utilisation'**
  String get usageAdvice;

  /// No description provided for @precautions.
  ///
  /// In fr, this message translates to:
  /// **'Précautions d\'emploi'**
  String get precautions;

  /// No description provided for @sizeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Contenance'**
  String get sizeLabel;

  /// No description provided for @quantityLabel.
  ///
  /// In fr, this message translates to:
  /// **'Quantité'**
  String get quantityLabel;

  /// No description provided for @inStockLabel.
  ///
  /// In fr, this message translates to:
  /// **'En stock'**
  String get inStockLabel;

  /// No description provided for @lowStock.
  ///
  /// In fr, this message translates to:
  /// **'Plus que {count} en stock'**
  String lowStock(int count);

  /// No description provided for @outOfStock.
  ///
  /// In fr, this message translates to:
  /// **'Rupture de stock'**
  String get outOfStock;

  /// No description provided for @addToCart.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter au panier'**
  String get addToCart;

  /// No description provided for @addedShort.
  ///
  /// In fr, this message translates to:
  /// **'Ajouté'**
  String get addedShort;

  /// No description provided for @quantityDecrease.
  ///
  /// In fr, this message translates to:
  /// **'Diminuer la quantité'**
  String get quantityDecrease;

  /// No description provided for @quantityIncrease.
  ///
  /// In fr, this message translates to:
  /// **'Augmenter la quantité'**
  String get quantityIncrease;

  /// No description provided for @productCardLabel.
  ///
  /// In fr, this message translates to:
  /// **'{name} par {brand}, {price}'**
  String productCardLabel(String name, String brand, String price);

  /// No description provided for @unavailable.
  ///
  /// In fr, this message translates to:
  /// **'Produit indisponible'**
  String get unavailable;

  /// No description provided for @addedToCart.
  ///
  /// In fr, this message translates to:
  /// **'{name} ajouté au panier.'**
  String addedToCart(String name);

  /// No description provided for @viewCart.
  ///
  /// In fr, this message translates to:
  /// **'Voir'**
  String get viewCart;

  /// No description provided for @wishlistAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter aux favoris'**
  String get wishlistAdd;

  /// No description provided for @wishlistRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer des favoris'**
  String get wishlistRemove;

  /// No description provided for @loginWishlist.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour ajouter un favori.'**
  String get loginWishlist;

  /// No description provided for @loginReview.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour laisser un avis.'**
  String get loginReview;

  /// No description provided for @ratingSummary.
  ///
  /// In fr, this message translates to:
  /// **'{rating} · {count} avis'**
  String ratingSummary(String rating, int count);

  /// No description provided for @reviewsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Avis ({count})'**
  String reviewsTitle(int count);

  /// No description provided for @writeReview.
  ///
  /// In fr, this message translates to:
  /// **'Écrire un avis'**
  String get writeReview;

  /// No description provided for @noReviewsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun avis pour le moment'**
  String get noReviewsTitle;

  /// No description provided for @noReviewsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Soyez la première personne à partager votre expérience.'**
  String get noReviewsSubtitle;

  /// No description provided for @verifiedPurchase.
  ///
  /// In fr, this message translates to:
  /// **'Achat vérifié'**
  String get verifiedPurchase;

  /// No description provided for @helpfulCount.
  ///
  /// In fr, this message translates to:
  /// **'Utile ({count})'**
  String helpfulCount(int count);

  /// No description provided for @helpfulThanks.
  ///
  /// In fr, this message translates to:
  /// **'Merci pour votre vote.'**
  String get helpfulThanks;

  /// No description provided for @reviewDialogTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre avis'**
  String get reviewDialogTitle;

  /// No description provided for @reviewHint.
  ///
  /// In fr, this message translates to:
  /// **'Partagez votre expérience…'**
  String get reviewHint;

  /// No description provided for @publish.
  ///
  /// In fr, this message translates to:
  /// **'Publier'**
  String get publish;

  /// No description provided for @thanksReview.
  ///
  /// In fr, this message translates to:
  /// **'Merci pour votre avis !'**
  String get thanksReview;

  /// No description provided for @deliveryEstimate.
  ///
  /// In fr, this message translates to:
  /// **'Livraison estimée le {date}'**
  String deliveryEstimate(String date);

  /// No description provided for @freePickup.
  ///
  /// In fr, this message translates to:
  /// **'Retrait gratuit'**
  String get freePickup;

  /// No description provided for @vatIncludedLabel.
  ///
  /// In fr, this message translates to:
  /// **'Prix TTC · TVA {rate} %'**
  String vatIncludedLabel(String rate);

  /// No description provided for @supplementDisclaimer.
  ///
  /// In fr, this message translates to:
  /// **'Ce produit est un complément alimentaire, il ne remplace pas une alimentation variée et équilibrée.'**
  String get supplementDisclaimer;

  /// No description provided for @pharmacistAdviceTitle.
  ///
  /// In fr, this message translates to:
  /// **'Le conseil de nos pharmaciens'**
  String get pharmacistAdviceTitle;

  /// No description provided for @pharmacistAdviceBody.
  ///
  /// In fr, this message translates to:
  /// **'Utilisez ce soin dans le cadre d\'une routine régulière. En cas de doute, demandez conseil à votre pharmacien.'**
  String get pharmacistAdviceBody;

  /// No description provided for @completeRoutine.
  ///
  /// In fr, this message translates to:
  /// **'Complétez votre routine'**
  String get completeRoutine;

  /// No description provided for @boughtTogether.
  ///
  /// In fr, this message translates to:
  /// **'Achetés ensemble'**
  String get boughtTogether;

  /// No description provided for @bundleAddTotal.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter les deux · {amount}'**
  String bundleAddTotal(String amount);

  /// No description provided for @bundleAdded.
  ///
  /// In fr, this message translates to:
  /// **'Les deux produits ont été ajoutés au panier.'**
  String get bundleAdded;

  /// No description provided for @shareProduct.
  ///
  /// In fr, this message translates to:
  /// **'Partager le produit'**
  String get shareProduct;

  /// No description provided for @shareCopied.
  ///
  /// In fr, this message translates to:
  /// **'Lien du produit copié.'**
  String get shareCopied;

  /// No description provided for @brandLink.
  ///
  /// In fr, this message translates to:
  /// **'Voir la marque'**
  String get brandLink;

  /// No description provided for @starDistribution.
  ///
  /// In fr, this message translates to:
  /// **'Répartition des notes'**
  String get starDistribution;

  /// No description provided for @reviewSortRecent.
  ///
  /// In fr, this message translates to:
  /// **'Plus récents'**
  String get reviewSortRecent;

  /// No description provided for @reviewSortRating.
  ///
  /// In fr, this message translates to:
  /// **'Meilleures notes'**
  String get reviewSortRating;

  /// No description provided for @reviewSortHelpful.
  ///
  /// In fr, this message translates to:
  /// **'Plus utiles'**
  String get reviewSortHelpful;

  /// No description provided for @saleLabel.
  ///
  /// In fr, this message translates to:
  /// **'-{percent} %'**
  String saleLabel(int percent);

  /// No description provided for @newLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau'**
  String get newLabel;

  /// No description provided for @loyaltyPoints.
  ///
  /// In fr, this message translates to:
  /// **'{count} points fidélité'**
  String loyaltyPoints(int count);

  /// No description provided for @loginToVote.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour voter.'**
  String get loginToVote;

  /// No description provided for @cartTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mon panier ({count})'**
  String cartTitle(int count);

  /// No description provided for @emptyCartTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre panier est vide'**
  String get emptyCartTitle;

  /// No description provided for @emptyCartBody.
  ///
  /// In fr, this message translates to:
  /// **'Parcourez le catalogue et ajoutez vos essentiels beauté.'**
  String get emptyCartBody;

  /// No description provided for @discoverCatalogue.
  ///
  /// In fr, this message translates to:
  /// **'Découvrir le catalogue'**
  String get discoverCatalogue;

  /// No description provided for @freeDeliveryRemaining.
  ///
  /// In fr, this message translates to:
  /// **'Plus que {amount} pour la livraison offerte.'**
  String freeDeliveryRemaining(String amount);

  /// No description provided for @freeDeliveryReached.
  ///
  /// In fr, this message translates to:
  /// **'Livraison offerte débloquée !'**
  String get freeDeliveryReached;

  /// No description provided for @promoCode.
  ///
  /// In fr, this message translates to:
  /// **'Code promo'**
  String get promoCode;

  /// No description provided for @promoHint.
  ///
  /// In fr, this message translates to:
  /// **'BLOOM10 ou PARA20'**
  String get promoHint;

  /// No description provided for @remove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get remove;

  /// No description provided for @promoApplied.
  ///
  /// In fr, this message translates to:
  /// **'Code {code} appliqué : -{percent} %'**
  String promoApplied(String code, int percent);

  /// No description provided for @subtotal.
  ///
  /// In fr, this message translates to:
  /// **'Sous-total'**
  String get subtotal;

  /// No description provided for @discountLabel.
  ///
  /// In fr, this message translates to:
  /// **'Remise'**
  String get discountLabel;

  /// No description provided for @deliveryLabel.
  ///
  /// In fr, this message translates to:
  /// **'Livraison'**
  String get deliveryLabel;

  /// No description provided for @totalLabel.
  ///
  /// In fr, this message translates to:
  /// **'Total'**
  String get totalLabel;

  /// No description provided for @checkout.
  ///
  /// In fr, this message translates to:
  /// **'Passer la commande'**
  String get checkout;

  /// No description provided for @continueShopping.
  ///
  /// In fr, this message translates to:
  /// **'Continuer mes achats'**
  String get continueShopping;

  /// No description provided for @vatLine.
  ///
  /// In fr, this message translates to:
  /// **'Dont TVA ({rate} %) : {amount}'**
  String vatLine(String rate, String amount);

  /// No description provided for @clearCart.
  ///
  /// In fr, this message translates to:
  /// **'Vider'**
  String get clearCart;

  /// No description provided for @itemOne.
  ///
  /// In fr, this message translates to:
  /// **'{count} article'**
  String itemOne(int count);

  /// No description provided for @itemsMany.
  ///
  /// In fr, this message translates to:
  /// **'{count} articles'**
  String itemsMany(int count);

  /// No description provided for @checkoutTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commande'**
  String get checkoutTitle;

  /// No description provided for @stepReception.
  ///
  /// In fr, this message translates to:
  /// **'Réception'**
  String get stepReception;

  /// No description provided for @stepPayment.
  ///
  /// In fr, this message translates to:
  /// **'Paiement'**
  String get stepPayment;

  /// No description provided for @stepSummary.
  ///
  /// In fr, this message translates to:
  /// **'Confirmation'**
  String get stepSummary;

  /// No description provided for @receptionMode.
  ///
  /// In fr, this message translates to:
  /// **'Mode de réception'**
  String get receptionMode;

  /// No description provided for @deliveryOption.
  ///
  /// In fr, this message translates to:
  /// **'Livraison'**
  String get deliveryOption;

  /// No description provided for @pickupOption.
  ///
  /// In fr, this message translates to:
  /// **'Retrait'**
  String get pickupOption;

  /// No description provided for @freeInPharmacy.
  ///
  /// In fr, this message translates to:
  /// **'Gratuit en pharmacie'**
  String get freeInPharmacy;

  /// No description provided for @deliveryAddress.
  ///
  /// In fr, this message translates to:
  /// **'Adresse de livraison'**
  String get deliveryAddress;

  /// No description provided for @noAddressStored.
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'avez pas encore d\'adresse enregistrée. Ajoutez-en une pour continuer.'**
  String get noAddressStored;

  /// No description provided for @addAddress.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une adresse'**
  String get addAddress;

  /// No description provided for @pickupPointAddress.
  ///
  /// In fr, this message translates to:
  /// **'ParaBloom Pharmacie\n12 rue de la Santé, 75014 Paris'**
  String get pickupPointAddress;

  /// No description provided for @pickupHours.
  ///
  /// In fr, this message translates to:
  /// **'Retrait du lundi au samedi, 9 h – 19 h.'**
  String get pickupHours;

  /// No description provided for @paymentMode.
  ///
  /// In fr, this message translates to:
  /// **'Mode de paiement'**
  String get paymentMode;

  /// No description provided for @cardPayment.
  ///
  /// In fr, this message translates to:
  /// **'Carte bancaire'**
  String get cardPayment;

  /// No description provided for @walletPayment.
  ///
  /// In fr, this message translates to:
  /// **'Portefeuille ParaBloom'**
  String get walletPayment;

  /// No description provided for @codPayment.
  ///
  /// In fr, this message translates to:
  /// **'Paiement à la livraison'**
  String get codPayment;

  /// No description provided for @cardHint.
  ///
  /// In fr, this message translates to:
  /// **'Paiement simulé, aucun débit réel.'**
  String get cardHint;

  /// No description provided for @walletHint.
  ///
  /// In fr, this message translates to:
  /// **'Solde de démonstration.'**
  String get walletHint;

  /// No description provided for @codHint.
  ///
  /// In fr, this message translates to:
  /// **'Réglez le livreur en espèces.'**
  String get codHint;

  /// No description provided for @simulatedPayment.
  ///
  /// In fr, this message translates to:
  /// **'Le paiement est simulé pour cette démonstration : aucune carte n\'est débitée.'**
  String get simulatedPayment;

  /// No description provided for @orderSummary.
  ///
  /// In fr, this message translates to:
  /// **'Récapitulatif'**
  String get orderSummary;

  /// No description provided for @payAmount.
  ///
  /// In fr, this message translates to:
  /// **'Payer {amount}'**
  String payAmount(String amount);

  /// No description provided for @addressToConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Adresse à confirmer'**
  String get addressToConfirm;

  /// No description provided for @errorEmptyCart.
  ///
  /// In fr, this message translates to:
  /// **'Votre panier est vide.'**
  String get errorEmptyCart;

  /// No description provided for @chooseAddress.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une adresse de livraison.'**
  String get chooseAddress;

  /// No description provided for @backToCart.
  ///
  /// In fr, this message translates to:
  /// **'Panier'**
  String get backToCart;

  /// No description provided for @receptionLabel.
  ///
  /// In fr, this message translates to:
  /// **'Réception'**
  String get receptionLabel;

  /// No description provided for @paymentLabelCheckout.
  ///
  /// In fr, this message translates to:
  /// **'Paiement'**
  String get paymentLabelCheckout;

  /// No description provided for @pickupInPharmacy.
  ///
  /// In fr, this message translates to:
  /// **'Retrait en pharmacie'**
  String get pickupInPharmacy;

  /// No description provided for @deliveryFeeShort.
  ///
  /// In fr, this message translates to:
  /// **'{fee} · offerte dès {threshold}'**
  String deliveryFeeShort(String fee, String threshold);

  /// No description provided for @loginTitle.
  ///
  /// In fr, this message translates to:
  /// **'Connexion'**
  String get loginTitle;

  /// No description provided for @welcomeBack.
  ///
  /// In fr, this message translates to:
  /// **'Bon retour parmi nous'**
  String get welcomeBack;

  /// No description provided for @loginSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour retrouver vos commandes, vos adresses et vos favoris.'**
  String get loginSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get passwordLabel;

  /// No description provided for @forgotPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get forgotPassword;

  /// No description provided for @loginButton.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get loginButton;

  /// No description provided for @createAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get createAccount;

  /// No description provided for @accountCreated.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte ParaBloom est créé.'**
  String get accountCreated;

  /// No description provided for @welcomeMessage.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue chez ParaBloom !'**
  String get welcomeMessage;

  /// No description provided for @registerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Créez votre compte pour commander et suivre vos livraisons.'**
  String get registerSubtitle;

  /// No description provided for @registerHeading.
  ///
  /// In fr, this message translates to:
  /// **'Rejoignez ParaBloom'**
  String get registerHeading;

  /// No description provided for @fullName.
  ///
  /// In fr, this message translates to:
  /// **'Nom complet'**
  String get fullName;

  /// No description provided for @phoneOptional.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone (facultatif)'**
  String get phoneOptional;

  /// No description provided for @passwordMin.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe (8 caractères minimum)'**
  String get passwordMin;

  /// No description provided for @confirmPassword.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get confirmPassword;

  /// No description provided for @createMyAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer mon compte'**
  String get createMyAccount;

  /// No description provided for @alreadyAccount.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai déjà un compte'**
  String get alreadyAccount;

  /// No description provided for @nameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Le nom est obligatoire'**
  String get nameRequired;

  /// No description provided for @emailRequired.
  ///
  /// In fr, this message translates to:
  /// **'L\'e-mail est obligatoire'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail invalide'**
  String get emailInvalid;

  /// No description provided for @passwordRequired.
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe est obligatoire'**
  String get passwordRequired;

  /// No description provided for @passwordMinError.
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe doit contenir au moins 8 caractères'**
  String get passwordMinError;

  /// No description provided for @passwordsMismatch.
  ///
  /// In fr, this message translates to:
  /// **'Les mots de passe ne correspondent pas'**
  String get passwordsMismatch;

  /// No description provided for @forgotTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser votre mot de passe'**
  String get forgotTitle;

  /// No description provided for @forgotSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez l\'adresse e-mail de votre compte. Si elle existe, un lien de réinitialisation vous sera envoyé et votre demande sera transmise à l\'administrateur, qui peut aussi vous communiquer un nouveau mot de passe.'**
  String get forgotSubtitle;

  /// No description provided for @sendLink.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le lien'**
  String get sendLink;

  /// No description provided for @backToLogin.
  ///
  /// In fr, this message translates to:
  /// **'Retour à la connexion'**
  String get backToLogin;

  /// No description provided for @errorOccurred.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue.'**
  String get errorOccurred;

  /// No description provided for @apiTimeout.
  ///
  /// In fr, this message translates to:
  /// **'Le serveur met trop de temps à répondre.'**
  String get apiTimeout;

  /// No description provided for @apiOffline.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de joindre le serveur.'**
  String get apiOffline;

  /// No description provided for @apiInvalidRequest.
  ///
  /// In fr, this message translates to:
  /// **'La requête est invalide.'**
  String get apiInvalidRequest;

  /// No description provided for @apiAuthenticationRequired.
  ///
  /// In fr, this message translates to:
  /// **'Authentification requise.'**
  String get apiAuthenticationRequired;

  /// No description provided for @apiForbidden.
  ///
  /// In fr, this message translates to:
  /// **'Accès refusé.'**
  String get apiForbidden;

  /// No description provided for @apiNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Élément introuvable.'**
  String get apiNotFound;

  /// No description provided for @apiConflict.
  ///
  /// In fr, this message translates to:
  /// **'Un conflit est survenu.'**
  String get apiConflict;

  /// No description provided for @apiInvalidResponse.
  ///
  /// In fr, this message translates to:
  /// **'Réponse du serveur invalide.'**
  String get apiInvalidResponse;

  /// No description provided for @promoEnterCode.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez un code promo.'**
  String get promoEnterCode;

  /// No description provided for @promoInvalidCode.
  ///
  /// In fr, this message translates to:
  /// **'Code promo invalide.'**
  String get promoInvalidCode;

  /// No description provided for @standardVariant.
  ///
  /// In fr, this message translates to:
  /// **'Standard'**
  String get standardVariant;

  /// No description provided for @pointsShort.
  ///
  /// In fr, this message translates to:
  /// **'{points} pts'**
  String pointsShort(int points);

  /// No description provided for @myAccount.
  ///
  /// In fr, this message translates to:
  /// **'Mon compte'**
  String get myAccount;

  /// No description provided for @accountPromptTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte ParaBloom'**
  String get accountPromptTitle;

  /// No description provided for @accountPromptSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour suivre vos commandes, gérer vos adresses et vos favoris.'**
  String get accountPromptSubtitle;

  /// No description provided for @guestPerksFreeDelivery.
  ///
  /// In fr, this message translates to:
  /// **'Livraison offerte dès {amount}'**
  String guestPerksFreeDelivery(String amount);

  /// No description provided for @guestPerksPickup.
  ///
  /// In fr, this message translates to:
  /// **'Retrait gratuit en pharmacie'**
  String get guestPerksPickup;

  /// No description provided for @guestPerksFavourites.
  ///
  /// In fr, this message translates to:
  /// **'Favoris synchronisés'**
  String get guestPerksFavourites;

  /// No description provided for @statOrders.
  ///
  /// In fr, this message translates to:
  /// **'Commandes'**
  String get statOrders;

  /// No description provided for @statFavourites.
  ///
  /// In fr, this message translates to:
  /// **'Favoris'**
  String get statFavourites;

  /// No description provided for @statStatus.
  ///
  /// In fr, this message translates to:
  /// **'Statut'**
  String get statStatus;

  /// No description provided for @statusClient.
  ///
  /// In fr, this message translates to:
  /// **'Client'**
  String get statusClient;

  /// No description provided for @statusAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Admin'**
  String get statusAdmin;

  /// No description provided for @myOrders.
  ///
  /// In fr, this message translates to:
  /// **'Mes commandes'**
  String get myOrders;

  /// No description provided for @myOrdersSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Suivi et historique'**
  String get myOrdersSubtitle;

  /// No description provided for @myAddresses.
  ///
  /// In fr, this message translates to:
  /// **'Mes adresses'**
  String get myAddresses;

  /// No description provided for @myAddressesSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Livraison et facturation'**
  String get myAddressesSubtitle;

  /// No description provided for @myFavourites.
  ///
  /// In fr, this message translates to:
  /// **'Mes favoris'**
  String get myFavourites;

  /// No description provided for @favouritesCount.
  ///
  /// In fr, this message translates to:
  /// **'{count} produit enregistré'**
  String favouritesCount(int count);

  /// No description provided for @adminPanel.
  ///
  /// In fr, this message translates to:
  /// **'Panneau d\'administration'**
  String get adminPanel;

  /// No description provided for @adminPanelSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Accessible depuis le navigateur'**
  String get adminPanelSubtitle;

  /// No description provided for @adminDialogTitle.
  ///
  /// In fr, this message translates to:
  /// **'Administration ParaBloom'**
  String get adminDialogTitle;

  /// No description provided for @adminDialogBody.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrez le panneau d\'administration dans votre navigateur pour gérer les produits, les stocks et les commandes.'**
  String get adminDialogBody;

  /// No description provided for @settings.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get settings;

  /// No description provided for @settingsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Notifications et informations'**
  String get settingsSubtitle;

  /// No description provided for @logout.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get logout;

  /// No description provided for @logoutSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'À bientôt !'**
  String get logoutSubtitle;

  /// No description provided for @logoutConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter ?'**
  String get logoutConfirm;

  /// No description provided for @logoutBody.
  ///
  /// In fr, this message translates to:
  /// **'Vous pourrez vous reconnecter à tout moment.'**
  String get logoutBody;

  /// No description provided for @editProfile.
  ///
  /// In fr, this message translates to:
  /// **'Modifier mon profil'**
  String get editProfile;

  /// No description provided for @profileUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Profil mis à jour.'**
  String get profileUpdated;

  /// No description provided for @myInfo.
  ///
  /// In fr, this message translates to:
  /// **'Mes informations'**
  String get myInfo;

  /// No description provided for @currentPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe actuel'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe (8 caractères min.)'**
  String get newPassword;

  /// No description provided for @changePassword.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le mot de passe'**
  String get changePassword;

  /// No description provided for @sensitiveZone.
  ///
  /// In fr, this message translates to:
  /// **'Zone sensible'**
  String get sensitiveZone;

  /// No description provided for @deleteAccount.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer mon compte'**
  String get deleteAccount;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer définitivement votre compte ?'**
  String get deleteAccountConfirm;

  /// No description provided for @deleteAccountBody.
  ///
  /// In fr, this message translates to:
  /// **'Cette action est irréversible. Vos commandes sont anonymisées.'**
  String get deleteAccountBody;

  /// No description provided for @passwordChanged.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe modifié.'**
  String get passwordChanged;

  /// No description provided for @passwordMinSnack.
  ///
  /// In fr, this message translates to:
  /// **'Le nouveau mot de passe doit contenir au moins 8 caractères.'**
  String get passwordMinSnack;

  /// No description provided for @addressesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes adresses'**
  String get addressesTitle;

  /// No description provided for @addAddressShort.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get addAddressShort;

  /// No description provided for @noAddressesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune adresse enregistrée'**
  String get noAddressesTitle;

  /// No description provided for @noAddressesSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez une adresse pour vos livraisons.'**
  String get noAddressesSubtitle;

  /// No description provided for @deleteAddressTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cette adresse ?'**
  String get deleteAddressTitle;

  /// No description provided for @deleteAddressBody.
  ///
  /// In fr, this message translates to:
  /// **'Cette action est définitive.'**
  String get deleteAddressBody;

  /// No description provided for @editAddress.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l\'adresse'**
  String get editAddress;

  /// No description provided for @newAddress.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle adresse'**
  String get newAddress;

  /// No description provided for @labelField.
  ///
  /// In fr, this message translates to:
  /// **'Libellé (Maison, Bureau…)'**
  String get labelField;

  /// No description provided for @streetField.
  ///
  /// In fr, this message translates to:
  /// **'Adresse'**
  String get streetField;

  /// No description provided for @cityField.
  ///
  /// In fr, this message translates to:
  /// **'Ville'**
  String get cityField;

  /// No description provided for @postcodeField.
  ///
  /// In fr, this message translates to:
  /// **'Code postal'**
  String get postcodeField;

  /// No description provided for @useMyLocation.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser ma position'**
  String get useMyLocation;

  /// No description provided for @locating.
  ///
  /// In fr, this message translates to:
  /// **'Localisation en cours…'**
  String get locating;

  /// No description provided for @removeLocation.
  ///
  /// In fr, this message translates to:
  /// **'Retirer la position'**
  String get removeLocation;

  /// No description provided for @locationCaptured.
  ///
  /// In fr, this message translates to:
  /// **'Position enregistrée : {coords}'**
  String locationCaptured(String coords);

  /// No description provided for @locationServiceDisabled.
  ///
  /// In fr, this message translates to:
  /// **'Activez la localisation de votre appareil pour utiliser cette fonction.'**
  String get locationServiceDisabled;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In fr, this message translates to:
  /// **'Localisation refusée. Vous pouvez saisir l\'adresse manuellement.'**
  String get locationPermissionDenied;

  /// No description provided for @locationPermissionDeniedForever.
  ///
  /// In fr, this message translates to:
  /// **'Localisation bloquée. Autorisez-la dans les réglages du navigateur ou de l\'appareil.'**
  String get locationPermissionDeniedForever;

  /// No description provided for @locationTimeout.
  ///
  /// In fr, this message translates to:
  /// **'La position n\'a pas pu être obtenue. Réessayez.'**
  String get locationTimeout;

  /// No description provided for @locationUnsupported.
  ///
  /// In fr, this message translates to:
  /// **'La localisation n\'est pas disponible sur cet appareil.'**
  String get locationUnsupported;

  /// No description provided for @locationError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'obtenir votre position.'**
  String get locationError;

  /// No description provided for @locationMapAttribution.
  ///
  /// In fr, this message translates to:
  /// **'Carte © OpenStreetMap'**
  String get locationMapAttribution;

  /// No description provided for @phoneField.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone'**
  String get phoneField;

  /// No description provided for @saveAddress.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get saveAddress;

  /// No description provided for @labelRequired.
  ///
  /// In fr, this message translates to:
  /// **'Le libellé est obligatoire'**
  String get labelRequired;

  /// No description provided for @streetRequired.
  ///
  /// In fr, this message translates to:
  /// **'L\'adresse est obligatoire'**
  String get streetRequired;

  /// No description provided for @cityRequired.
  ///
  /// In fr, this message translates to:
  /// **'La ville est obligatoire'**
  String get cityRequired;

  /// No description provided for @phoneRequired.
  ///
  /// In fr, this message translates to:
  /// **'Le téléphone est obligatoire'**
  String get phoneRequired;

  /// No description provided for @settingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get settingsTitle;

  /// No description provided for @notificationsSection.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notificationsSection;

  /// No description provided for @orderUpdates.
  ///
  /// In fr, this message translates to:
  /// **'Suivi de commande'**
  String get orderUpdates;

  /// No description provided for @orderUpdatesSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Alertes à chaque changement de statut.'**
  String get orderUpdatesSubtitle;

  /// No description provided for @offersPromos.
  ///
  /// In fr, this message translates to:
  /// **'Offres et promotions'**
  String get offersPromos;

  /// No description provided for @offersPromosSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Codes promo et nouveautés ParaBloom.'**
  String get offersPromosSubtitle;

  /// No description provided for @applicationSection.
  ///
  /// In fr, this message translates to:
  /// **'Application'**
  String get applicationSection;

  /// No description provided for @versionLabel.
  ///
  /// In fr, this message translates to:
  /// **'Version'**
  String get versionLabel;

  /// No description provided for @serverLabel.
  ///
  /// In fr, this message translates to:
  /// **'Serveur'**
  String get serverLabel;

  /// No description provided for @languageLabel.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get languageLabel;

  /// No description provided for @marketLabel.
  ///
  /// In fr, this message translates to:
  /// **'Marché'**
  String get marketLabel;

  /// No description provided for @aboutSection.
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get aboutSection;

  /// No description provided for @aboutBody.
  ///
  /// In fr, this message translates to:
  /// **'Parapharmacie en ligne : soins visage et corps, cheveux, hygiène, bébé et compléments. Conseils et sélection réalisés avec des pharmaciens.'**
  String get aboutBody;

  /// No description provided for @demoLine.
  ///
  /// In fr, this message translates to:
  /// **'Paiement simulé · Livraison {fee} · Offerte dès {threshold} · Retrait gratuit'**
  String demoLine(String fee, String threshold);

  /// No description provided for @frenchLanguage.
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get frenchLanguage;

  /// No description provided for @englishLanguage.
  ///
  /// In fr, this message translates to:
  /// **'English'**
  String get englishLanguage;

  /// No description provided for @arabicLanguage.
  ///
  /// In fr, this message translates to:
  /// **'العربية'**
  String get arabicLanguage;

  /// No description provided for @marketFrance.
  ///
  /// In fr, this message translates to:
  /// **'France (EUR)'**
  String get marketFrance;

  /// No description provided for @marketUK.
  ///
  /// In fr, this message translates to:
  /// **'Royaume-Uni (GBP)'**
  String get marketUK;

  /// No description provided for @marketTunisia.
  ///
  /// In fr, this message translates to:
  /// **'Tunisie (TND)'**
  String get marketTunisia;

  /// No description provided for @languageChanged.
  ///
  /// In fr, this message translates to:
  /// **'Langue mise à jour.'**
  String get languageChanged;

  /// No description provided for @marketChanged.
  ///
  /// In fr, this message translates to:
  /// **'Marché mis à jour.'**
  String get marketChanged;

  /// No description provided for @ordersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes commandes'**
  String get ordersTitle;

  /// No description provided for @noOrdersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune commande pour le moment'**
  String get noOrdersTitle;

  /// No description provided for @noOrdersBody.
  ///
  /// In fr, this message translates to:
  /// **'Vos commandes et leur suivi apparaîtront ici.'**
  String get noOrdersBody;

  /// No description provided for @orderArticles.
  ///
  /// In fr, this message translates to:
  /// **'{count} article'**
  String orderArticles(int count);

  /// No description provided for @orderedOn.
  ///
  /// In fr, this message translates to:
  /// **'Commandé le {date}'**
  String orderedOn(String date);

  /// No description provided for @trackingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Suivi de commande'**
  String get trackingTitle;

  /// No description provided for @refresh.
  ///
  /// In fr, this message translates to:
  /// **'Actualiser'**
  String get refresh;

  /// No description provided for @orderNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Commande introuvable.'**
  String get orderNotFound;

  /// No description provided for @updateFailed.
  ///
  /// In fr, this message translates to:
  /// **'Actualisation impossible : {error}'**
  String updateFailed(String error);

  /// No description provided for @orderDeliveredTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commande livrée'**
  String get orderDeliveredTitle;

  /// No description provided for @orderDeliveredBody.
  ///
  /// In fr, this message translates to:
  /// **'Merci pour votre confiance. À bientôt sur ParaBloom !'**
  String get orderDeliveredBody;

  /// No description provided for @orderPreparingBody.
  ///
  /// In fr, this message translates to:
  /// **'Nous préparons votre commande avec soin. Cette page se met à jour automatiquement.'**
  String get orderPreparingBody;

  /// No description provided for @articlesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Articles'**
  String get articlesTitle;

  /// No description provided for @deliverySection.
  ///
  /// In fr, this message translates to:
  /// **'Livraison'**
  String get deliverySection;

  /// No description provided for @pickupAddress.
  ///
  /// In fr, this message translates to:
  /// **'Retrait en pharmacie\n12 rue de la Santé, 75014 Paris'**
  String get pickupAddress;

  /// No description provided for @paymentPrefix.
  ///
  /// In fr, this message translates to:
  /// **'Paiement : {method}'**
  String paymentPrefix(String method);

  /// No description provided for @statusReceived.
  ///
  /// In fr, this message translates to:
  /// **'Reçue'**
  String get statusReceived;

  /// No description provided for @statusPreparing.
  ///
  /// In fr, this message translates to:
  /// **'En préparation'**
  String get statusPreparing;

  /// No description provided for @statusInDelivery.
  ///
  /// In fr, this message translates to:
  /// **'En livraison'**
  String get statusInDelivery;

  /// No description provided for @statusDelivered.
  ///
  /// In fr, this message translates to:
  /// **'Livrée'**
  String get statusDelivered;

  /// No description provided for @notificationOrder.
  ///
  /// In fr, this message translates to:
  /// **'Commande {reference} · {status}'**
  String notificationOrder(String reference, String status);

  /// No description provided for @noNotificationsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune notification'**
  String get noNotificationsTitle;

  /// No description provided for @noNotificationsBody.
  ///
  /// In fr, this message translates to:
  /// **'Vous serez informé du suivi de vos commandes ici.'**
  String get noNotificationsBody;

  /// No description provided for @notificationsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @priceIncVat.
  ///
  /// In fr, this message translates to:
  /// **'Prix TTC · TVA {rate} %'**
  String priceIncVat(String rate);

  /// Shown when a guest tries to check out.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour finaliser votre commande.'**
  String get loginCheckout;

  /// wishlistGuestTitle
  ///
  /// In fr, this message translates to:
  /// **'Vos favoris vous attendent'**
  String get wishlistGuestTitle;

  /// wishlistGuestBody
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour retrouver les produits que vous avez enregistrés.'**
  String get wishlistGuestBody;

  /// noFavouritesTitle
  ///
  /// In fr, this message translates to:
  /// **'Aucun favori pour le moment'**
  String get noFavouritesTitle;

  /// noFavouritesBody
  ///
  /// In fr, this message translates to:
  /// **'Touchez le cœur d\'un produit pour le retrouver ici.'**
  String get noFavouritesBody;

  /// versionValue
  ///
  /// In fr, this message translates to:
  /// **'1.0.0 (démo)'**
  String get versionValue;

  /// No description provided for @statusCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulée'**
  String get statusCancelled;

  /// No description provided for @pointsLabel.
  ///
  /// In fr, this message translates to:
  /// **'Points fidélité'**
  String get pointsLabel;

  /// No description provided for @loyaltyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes points fidélité'**
  String get loyaltyTitle;

  /// No description provided for @loyaltySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Cumulez des points à chaque commande et échangez-les contre des remises.'**
  String get loyaltySubtitle;

  /// No description provided for @tierBronze.
  ///
  /// In fr, this message translates to:
  /// **'Bronze'**
  String get tierBronze;

  /// No description provided for @tierSilver.
  ///
  /// In fr, this message translates to:
  /// **'Argent'**
  String get tierSilver;

  /// No description provided for @tierGold.
  ///
  /// In fr, this message translates to:
  /// **'Or'**
  String get tierGold;

  /// No description provided for @loyaltyNextTier.
  ///
  /// In fr, this message translates to:
  /// **'{points} points avant le niveau {tier}'**
  String loyaltyNextTier(int points, String tier);

  /// No description provided for @loyaltyProgress.
  ///
  /// In fr, this message translates to:
  /// **'{current} / {goal} points'**
  String loyaltyProgress(int current, int goal);

  /// No description provided for @loyaltyRewards.
  ///
  /// In fr, this message translates to:
  /// **'Récompenses'**
  String get loyaltyRewards;

  /// No description provided for @loyaltyRewardDesc.
  ///
  /// In fr, this message translates to:
  /// **'-{percent} % avec le code {code}'**
  String loyaltyRewardDesc(int percent, String code);

  /// No description provided for @redeem.
  ///
  /// In fr, this message translates to:
  /// **'Échanger'**
  String get redeem;

  /// No description provided for @redeemConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Échanger {points} points ?'**
  String redeemConfirmTitle(int points);

  /// No description provided for @redeemConfirmBody.
  ///
  /// In fr, this message translates to:
  /// **'Vous obtiendrez un code promo de -{percent} %.'**
  String redeemConfirmBody(int percent);

  /// No description provided for @redeemSuccessTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre code promo'**
  String get redeemSuccessTitle;

  /// No description provided for @redeemSuccessBody.
  ///
  /// In fr, this message translates to:
  /// **'Utilisez le code {code} dans votre panier.'**
  String redeemSuccessBody(String code);

  /// No description provided for @copyCode.
  ///
  /// In fr, this message translates to:
  /// **'Copier le code'**
  String get copyCode;

  /// No description provided for @codeCopied.
  ///
  /// In fr, this message translates to:
  /// **'Code copié.'**
  String get codeCopied;

  /// No description provided for @loyaltyEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Passez une commande pour gagner vos premiers points.'**
  String get loyaltyEmpty;

  /// No description provided for @pointsEarned.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez gagné {points} points avec cette commande.'**
  String pointsEarned(int points);

  /// No description provided for @myEssentials.
  ///
  /// In fr, this message translates to:
  /// **'Mes essentiels'**
  String get myEssentials;

  /// No description provided for @essentialsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos produits les plus commandés.'**
  String get essentialsSubtitle;

  /// No description provided for @essentialsEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun essentiel pour le moment'**
  String get essentialsEmptyTitle;

  /// No description provided for @essentialsEmptyBody.
  ///
  /// In fr, this message translates to:
  /// **'Vos produits récurrents apparaîtront ici après vos commandes.'**
  String get essentialsEmptyBody;

  /// No description provided for @replenish.
  ///
  /// In fr, this message translates to:
  /// **'Réapprovisionner'**
  String get replenish;

  /// No description provided for @reorder.
  ///
  /// In fr, this message translates to:
  /// **'Recommander'**
  String get reorder;

  /// No description provided for @reorderAdded.
  ///
  /// In fr, this message translates to:
  /// **'{count} article(s) ajouté(s) au panier.'**
  String reorderAdded(int count);

  /// No description provided for @reorderReminderTitle.
  ///
  /// In fr, this message translates to:
  /// **'Il est temps de réapprovisionner'**
  String get reorderReminderTitle;

  /// No description provided for @reorderReminderBody.
  ///
  /// In fr, this message translates to:
  /// **'Votre dernière commande date de {days} jours. Pensez à vos essentiels.'**
  String reorderReminderBody(int days);

  /// No description provided for @reorderReminderAction.
  ///
  /// In fr, this message translates to:
  /// **'Voir mes essentiels'**
  String get reorderReminderAction;

  /// No description provided for @orderTimeline.
  ///
  /// In fr, this message translates to:
  /// **'Suivi détaillé'**
  String get orderTimeline;

  /// No description provided for @cancelOrder.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la commande'**
  String get cancelOrder;

  /// No description provided for @cancelOrderConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Annuler cette commande ?'**
  String get cancelOrderConfirm;

  /// No description provided for @cancelOrderBody.
  ///
  /// In fr, this message translates to:
  /// **'Les produits seront remis en stock et les points gagnés retirés.'**
  String get cancelOrderBody;

  /// No description provided for @orderCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Commande annulée.'**
  String get orderCancelled;

  /// No description provided for @downloadInvoice.
  ///
  /// In fr, this message translates to:
  /// **'Télécharger la facture'**
  String get downloadInvoice;

  /// No description provided for @invoiceUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Facture indisponible.'**
  String get invoiceUnavailable;

  /// No description provided for @invoiceDownloaded.
  ///
  /// In fr, this message translates to:
  /// **'Facture téléchargée.'**
  String get invoiceDownloaded;

  /// No description provided for @invoiceTitle.
  ///
  /// In fr, this message translates to:
  /// **'Facture {reference}'**
  String invoiceTitle(String reference);

  /// No description provided for @orderNotes.
  ///
  /// In fr, this message translates to:
  /// **'Note de commande'**
  String get orderNotes;

  /// No description provided for @orderNotesHint.
  ///
  /// In fr, this message translates to:
  /// **'Instructions de livraison, code d\'accès…'**
  String get orderNotesHint;

  /// No description provided for @pickupPointTitle.
  ///
  /// In fr, this message translates to:
  /// **'Point de retrait'**
  String get pickupPointTitle;

  /// No description provided for @pickupPointChoose.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une pharmacie'**
  String get pickupPointChoose;

  /// No description provided for @pickupPointRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un point de retrait.'**
  String get pickupPointRequired;

  /// No description provided for @pickupHoursLabel.
  ///
  /// In fr, this message translates to:
  /// **'Horaires : {hours}'**
  String pickupHoursLabel(String hours);

  /// No description provided for @deliveryStandard.
  ///
  /// In fr, this message translates to:
  /// **'Livraison standard'**
  String get deliveryStandard;

  /// No description provided for @deliveryExpress.
  ///
  /// In fr, this message translates to:
  /// **'Livraison express'**
  String get deliveryExpress;

  /// No description provided for @deliveryStandardFee.
  ///
  /// In fr, this message translates to:
  /// **'{fee} · sous 2 à 4 jours'**
  String deliveryStandardFee(String fee);

  /// No description provided for @deliveryExpressFee.
  ///
  /// In fr, this message translates to:
  /// **'+{fee} · sous 24 h'**
  String deliveryExpressFee(String fee);

  /// No description provided for @confirmationTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commande confirmée !'**
  String get confirmationTitle;

  /// No description provided for @confirmationBody.
  ///
  /// In fr, this message translates to:
  /// **'Merci {name}, votre commande {reference} est bien reçue.'**
  String confirmationBody(String name, String reference);

  /// No description provided for @confirmationEmail.
  ///
  /// In fr, this message translates to:
  /// **'Un e-mail de confirmation vient de vous être envoyé.'**
  String get confirmationEmail;

  /// No description provided for @confirmationTrack.
  ///
  /// In fr, this message translates to:
  /// **'Suivre ma commande'**
  String get confirmationTrack;

  /// No description provided for @confirmationContinue.
  ///
  /// In fr, this message translates to:
  /// **'Continuer mes achats'**
  String get confirmationContinue;

  /// No description provided for @freeDeliveryProgress.
  ///
  /// In fr, this message translates to:
  /// **'{remaining} avant la livraison offerte'**
  String freeDeliveryProgress(String remaining);

  /// No description provided for @saveForLater.
  ///
  /// In fr, this message translates to:
  /// **'Pour plus tard'**
  String get saveForLater;

  /// No description provided for @savedForLaterTitle.
  ///
  /// In fr, this message translates to:
  /// **'Gardés pour plus tard'**
  String get savedForLaterTitle;

  /// No description provided for @moveToCart.
  ///
  /// In fr, this message translates to:
  /// **'Remettre au panier'**
  String get moveToCart;

  /// No description provided for @priceChanged.
  ///
  /// In fr, this message translates to:
  /// **'Le prix de cet article a changé : {price}.'**
  String priceChanged(String price);

  /// No description provided for @priceChangedApply.
  ///
  /// In fr, this message translates to:
  /// **'Mettre à jour'**
  String get priceChangedApply;

  /// No description provided for @stockChanged.
  ///
  /// In fr, this message translates to:
  /// **'Stock disponible : {count}. Quantité ajustée.'**
  String stockChanged(int count);

  /// No description provided for @onlyXLeft.
  ///
  /// In fr, this message translates to:
  /// **'Plus que {count} en stock'**
  String onlyXLeft(int count);

  /// No description provided for @youMayAlsoLike.
  ///
  /// In fr, this message translates to:
  /// **'Complétez votre routine'**
  String get youMayAlsoLike;

  /// No description provided for @markAllRead.
  ///
  /// In fr, this message translates to:
  /// **'Tout marquer comme lu'**
  String get markAllRead;

  /// No description provided for @deviceNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications sur cet appareil'**
  String get deviceNotifications;

  /// No description provided for @deviceNotificationsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Alertes système lorsque l\'application est ouverte.'**
  String get deviceNotificationsSubtitle;

  /// No description provided for @notificationPermissionDenied.
  ///
  /// In fr, this message translates to:
  /// **'Notifications système refusées.'**
  String get notificationPermissionDenied;

  /// No description provided for @notificationDeviceBody.
  ///
  /// In fr, this message translates to:
  /// **'Votre commande {reference} est maintenant : {status}.'**
  String notificationDeviceBody(String reference, String status);

  /// No description provided for @onboardingTitle1.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue chez ParaBloom'**
  String get onboardingTitle1;

  /// No description provided for @onboardingBody1.
  ///
  /// In fr, this message translates to:
  /// **'Votre parapharmacie en ligne, avec des conseils de pharmaciens.'**
  String get onboardingBody1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In fr, this message translates to:
  /// **'Livraison ou retrait'**
  String get onboardingTitle2;

  /// No description provided for @onboardingBody2.
  ///
  /// In fr, this message translates to:
  /// **'Livraison offerte dès {amount}, ou retrait gratuit en pharmacie.'**
  String onboardingBody2(String amount);

  /// No description provided for @onboardingTitle3.
  ///
  /// In fr, this message translates to:
  /// **'Suivez et recommandez'**
  String get onboardingTitle3;

  /// No description provided for @onboardingBody3.
  ///
  /// In fr, this message translates to:
  /// **'Suivez vos commandes, téléchargez vos factures et recommandez en un geste.'**
  String get onboardingBody3;

  /// No description provided for @onboardingSkip.
  ///
  /// In fr, this message translates to:
  /// **'Passer'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get onboardingNext;

  /// No description provided for @onboardingStart.
  ///
  /// In fr, this message translates to:
  /// **'C\'est parti'**
  String get onboardingStart;

  /// No description provided for @onboardingPage.
  ///
  /// In fr, this message translates to:
  /// **'Page {current} sur {total}'**
  String onboardingPage(int current, int total);

  /// No description provided for @faqTitle.
  ///
  /// In fr, this message translates to:
  /// **'Questions fréquentes'**
  String get faqTitle;

  /// No description provided for @faqSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Livraison, retours, paiement…'**
  String get faqSubtitle;

  /// No description provided for @contactTitle.
  ///
  /// In fr, this message translates to:
  /// **'Contact'**
  String get contactTitle;

  /// No description provided for @contactSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Notre équipe vous répond.'**
  String get contactSubtitle;

  /// No description provided for @contactIntro.
  ///
  /// In fr, this message translates to:
  /// **'Une question ? Notre équipe vous répond sous 24 h ouvrées.'**
  String get contactIntro;

  /// No description provided for @contactName.
  ///
  /// In fr, this message translates to:
  /// **'Votre nom'**
  String get contactName;

  /// No description provided for @contactEmail.
  ///
  /// In fr, this message translates to:
  /// **'Votre e-mail'**
  String get contactEmail;

  /// No description provided for @contactMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre message'**
  String get contactMessage;

  /// No description provided for @contactSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le message'**
  String get contactSend;

  /// No description provided for @contactSent.
  ///
  /// In fr, this message translates to:
  /// **'Message envoyé. Nous vous répondons rapidement.'**
  String get contactSent;

  /// No description provided for @contactEmailUs.
  ///
  /// In fr, this message translates to:
  /// **'Écrire à {email}'**
  String contactEmailUs(String email);

  /// No description provided for @contactCallUs.
  ///
  /// In fr, this message translates to:
  /// **'Appeler {phone}'**
  String contactCallUs(String phone);

  /// No description provided for @faqQ1.
  ///
  /// In fr, this message translates to:
  /// **'Quels sont les délais de livraison ?'**
  String get faqQ1;

  /// No description provided for @faqA1.
  ///
  /// In fr, this message translates to:
  /// **'La livraison standard arrive sous 2 à 4 jours ouvrés. L\'express arrive sous 24 h. Le retrait en pharmacie est gratuit et disponible sous 2 h.'**
  String get faqA1;

  /// No description provided for @faqQ2.
  ///
  /// In fr, this message translates to:
  /// **'La livraison est-elle offerte ?'**
  String get faqQ2;

  /// No description provided for @faqA2.
  ///
  /// In fr, this message translates to:
  /// **'La livraison est offerte dès {amount} après remise. Le retrait en pharmacie reste gratuit sans minimum.'**
  String faqA2(String amount);

  /// No description provided for @faqQ3.
  ///
  /// In fr, this message translates to:
  /// **'Comment suivre ma commande ?'**
  String get faqQ3;

  /// No description provided for @faqA3.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrez Mes commandes pour voir la timeline détaillée, télécharger votre facture ou recommander en un geste.'**
  String get faqA3;

  /// No description provided for @faqQ4.
  ///
  /// In fr, this message translates to:
  /// **'Puis-je annuler ma commande ?'**
  String get faqQ4;

  /// No description provided for @faqA4.
  ///
  /// In fr, this message translates to:
  /// **'Oui, tant que la commande est au statut « Reçue ». Les produits sont alors remis en stock et les points retirés.'**
  String get faqA4;

  /// No description provided for @faqQ5.
  ///
  /// In fr, this message translates to:
  /// **'Le paiement est-il réel ?'**
  String get faqQ5;

  /// No description provided for @faqA5.
  ///
  /// In fr, this message translates to:
  /// **'Non. Cette démonstration simule le paiement : aucun montant n\'est débité.'**
  String get faqA5;

  /// No description provided for @legalTitle.
  ///
  /// In fr, this message translates to:
  /// **'Informations légales'**
  String get legalTitle;

  /// No description provided for @legalSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'CGV, mentions légales, confidentialité.'**
  String get legalSubtitle;

  /// No description provided for @termsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Conditions générales de vente'**
  String get termsTitle;

  /// No description provided for @mentionsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mentions légales'**
  String get mentionsTitle;

  /// No description provided for @privacyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Politique de confidentialité'**
  String get privacyTitle;

  /// No description provided for @cookiesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Cookies et consentement'**
  String get cookiesTitle;

  /// No description provided for @termsBody.
  ///
  /// In fr, this message translates to:
  /// **'ParaBloom est une démonstration. Les commandes, paiements et livraisons sont simulés. Les prix sont affichés TTC, la TVA est de 20 %. Le droit de rétractation de 14 jours s\'applique aux produits non ouverts. Les produits de parapharmacie ne remplacent pas un avis médical.'**
  String get termsBody;

  /// No description provided for @mentionsBody.
  ///
  /// In fr, this message translates to:
  /// **'ParaBloom — démonstration pédagogique. Siège fictif : 12 rue de la Santé, 75014 Paris. Directeur de publication : l\'équipe ParaBloom. Hébergement : environnement local de démonstration. Contact : contact@parabloom.fr.'**
  String get mentionsBody;

  /// No description provided for @privacyBody.
  ///
  /// In fr, this message translates to:
  /// **'Nous conservons votre nom, e-mail, téléphone, adresses et commandes pour traiter vos achats. Vous pouvez exporter ou supprimer vos données depuis Paramètres. Aucune donnée n\'est revendue. Les paiements sont simulés et aucune donnée bancaire n\'est collectée.'**
  String get privacyBody;

  /// No description provided for @cookiesBody.
  ///
  /// In fr, this message translates to:
  /// **'Les cookies essentiels gardent votre panier et votre session. Les cookies de mesure et de personnalisation sont optionnels et peuvent être refusés sans bloquer le site.'**
  String get cookiesBody;

  /// No description provided for @storesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nos points de retrait'**
  String get storesTitle;

  /// No description provided for @storesSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Trouvez la pharmacie la plus proche.'**
  String get storesSubtitle;

  /// No description provided for @acceptAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout accepter'**
  String get acceptAll;

  /// No description provided for @rejectOptional.
  ///
  /// In fr, this message translates to:
  /// **'Refuser les optionnels'**
  String get rejectOptional;

  /// No description provided for @savePreferences.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer mes choix'**
  String get savePreferences;

  /// No description provided for @cookieEssential.
  ///
  /// In fr, this message translates to:
  /// **'Cookies essentiels'**
  String get cookieEssential;

  /// No description provided for @cookieEssentialBody.
  ///
  /// In fr, this message translates to:
  /// **'Nécessaires au panier, à la connexion et à la sécurité.'**
  String get cookieEssentialBody;

  /// No description provided for @cookieAnalytics.
  ///
  /// In fr, this message translates to:
  /// **'Mesure d\'audience'**
  String get cookieAnalytics;

  /// No description provided for @cookieAnalyticsBody.
  ///
  /// In fr, this message translates to:
  /// **'Nous aide à améliorer les parcours, de façon anonyme.'**
  String get cookieAnalyticsBody;

  /// No description provided for @cookieMarketing.
  ///
  /// In fr, this message translates to:
  /// **'Personnalisation marketing'**
  String get cookieMarketing;

  /// No description provided for @cookieMarketingBody.
  ///
  /// In fr, this message translates to:
  /// **'Recommandations et offres adaptées à vos achats.'**
  String get cookieMarketingBody;

  /// No description provided for @cookieConsentSaved.
  ///
  /// In fr, this message translates to:
  /// **'Préférences enregistrées.'**
  String get cookieConsentSaved;

  /// No description provided for @cookieBannerBody.
  ///
  /// In fr, this message translates to:
  /// **'Nous utilisons des cookies essentiels et, avec votre accord, des cookies de mesure et de personnalisation.'**
  String get cookieBannerBody;

  /// No description provided for @cookieManage.
  ///
  /// In fr, this message translates to:
  /// **'Gérer'**
  String get cookieManage;

  /// No description provided for @cookieAccept.
  ///
  /// In fr, this message translates to:
  /// **'Accepter'**
  String get cookieAccept;

  /// No description provided for @privacySection.
  ///
  /// In fr, this message translates to:
  /// **'Données personnelles'**
  String get privacySection;

  /// No description provided for @downloadData.
  ///
  /// In fr, this message translates to:
  /// **'Télécharger mes données'**
  String get downloadData;

  /// No description provided for @downloadDataSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Export JSON de votre compte et de vos commandes.'**
  String get downloadDataSubtitle;

  /// No description provided for @deleteAccountSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Suppression définitive de votre compte et de vos données.'**
  String get deleteAccountSubtitle;

  /// No description provided for @deleteAccountDone.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte a été supprimé.'**
  String get deleteAccountDone;

  /// No description provided for @exportReady.
  ///
  /// In fr, this message translates to:
  /// **'Export téléchargé.'**
  String get exportReady;

  /// No description provided for @exportFailed.
  ///
  /// In fr, this message translates to:
  /// **'Export impossible : {error}'**
  String exportFailed(String error);

  /// No description provided for @reorderReminders.
  ///
  /// In fr, this message translates to:
  /// **'Rappels de réapprovisionnement'**
  String get reorderReminders;

  /// No description provided for @reorderRemindersSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Suggérer vos essentiels après 30 jours.'**
  String get reorderRemindersSubtitle;

  /// No description provided for @legalSection.
  ///
  /// In fr, this message translates to:
  /// **'Aide et informations'**
  String get legalSection;

  /// No description provided for @useCode.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser ce code'**
  String get useCode;

  /// No description provided for @notEnoughPoints.
  ///
  /// In fr, this message translates to:
  /// **'Pas assez de points.'**
  String get notEnoughPoints;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
