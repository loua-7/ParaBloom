// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'ParaBloom';

  @override
  String get appTagline => 'Your online drugstore';

  @override
  String get appFooter => 'ParaBloom · Online drugstore';

  @override
  String get appCopyright => '© 2026 ParaBloom — Demonstration';

  @override
  String get loading => 'Loading…';

  @override
  String get loadingCatalogue => 'Loading the catalog…';

  @override
  String get loadingProduct => 'Loading the product…';

  @override
  String get loadingReviews => 'Loading reviews…';

  @override
  String get loadingAddresses => 'Loading your addresses…';

  @override
  String get loadingOrders => 'Loading your orders…';

  @override
  String get loadingFavourites => 'Loading your favorites…';

  @override
  String get loadingOrder => 'Loading your order…';

  @override
  String get retry => 'Try again';

  @override
  String get errorTitle => 'Oops, something unexpected';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'DELETE';

  @override
  String get close => 'Close';

  @override
  String get edit => 'To modify';

  @override
  String get add => 'Add';

  @override
  String get seeAll => 'See all';

  @override
  String get back => 'Back';

  @override
  String get continueLabel => 'Continue';

  @override
  String get search => 'To research';

  @override
  String get clear => 'To erase';

  @override
  String get all => 'All';

  @override
  String get apply => 'Apply';

  @override
  String get free => 'Offered';

  @override
  String get view => 'See';

  @override
  String get share => 'Share';

  @override
  String get comingSoon => 'This page is coming soon.';

  @override
  String get requiredField => 'This field is required';

  @override
  String get navHome => 'Welcome';

  @override
  String get navCatalogue => 'Catalog';

  @override
  String get navCart => 'Basket';

  @override
  String get navProfile => 'Profile';

  @override
  String get notifications => 'Notifications';

  @override
  String homeGreeting(String name) {
    return 'Hello $name!';
  }

  @override
  String get homeGreetingGuest => 'Good morning!';

  @override
  String get homeSubtitle => 'Your online drugstore, delivered with care.';

  @override
  String get searchHint => 'Search for a product, a brand…';

  @override
  String get byNeed => 'By need';

  @override
  String get bestSellers => 'Best Sellers';

  @override
  String get flashSales => 'Flash sales';

  @override
  String get newArrivals => 'What\'s new';

  @override
  String get recommendedForYou => 'Recommended for you';

  @override
  String get recentlyViewed => 'Recently seen';

  @override
  String get ourBrands => 'Our homes';

  @override
  String trustFreeDelivery(String amount) {
    return 'Free delivery from $amount';
  }

  @override
  String get trustSecurePayment => 'Secure payment';

  @override
  String get trustPharmacist => 'Pharmacy advice';

  @override
  String get trustReturns => 'Easy returns within 30 days';

  @override
  String get newsletterTitle => 'Let\'s stay in touch';

  @override
  String get newsletterBody => 'Receive our advice and offers, without spam.';

  @override
  String get newsletterHint => 'Your email address';

  @override
  String get newsletterButton => 'I register';

  @override
  String get newsletterThanks => 'THANKS! Your registration is saved.';

  @override
  String get newsletterInvalid => 'Enter a valid email address.';

  @override
  String get footerAbout => 'About';

  @override
  String get footerHelp => 'Help';

  @override
  String get footerLegal => 'Legal information';

  @override
  String get footerContact => 'Contact';

  @override
  String get footerShipping => 'Delivery';

  @override
  String get footerReturns => 'Returns';

  @override
  String get footerPrivacy => 'Confidentiality';

  @override
  String get footerTerms => 'General Terms and Conditions';

  @override
  String flashEndsIn(String time) {
    return 'Ends in $time';
  }

  @override
  String get flashEnded => 'Offer ended';

  @override
  String get promoTitle => 'Up to -20%';

  @override
  String promoBody(String amount) {
    return 'With code PARA20 on your basket. Free delivery from $amount after discount.';
  }

  @override
  String get promoShopNow => 'I take advantage of it';

  @override
  String get categoryTitle => 'Categories';

  @override
  String get catalogueTitle => 'Catalog';

  @override
  String resultOne(int count) {
    return '$count product';
  }

  @override
  String resultsMany(int count) {
    return '$count products';
  }

  @override
  String get filters => 'Filters';

  @override
  String get clearAll => 'Clear all';

  @override
  String get filterCategories => 'Categories';

  @override
  String get filterBrands => 'Brands';

  @override
  String get filterNeeds => 'Needs';

  @override
  String get filterPrice => 'Price';

  @override
  String get inStockOnly => 'In stock only';

  @override
  String get onSaleOnly => 'On promotion';

  @override
  String get sortPopular => 'Popularity';

  @override
  String get sortPriceAsc => 'Increasing price';

  @override
  String get sortPriceDesc => 'Descending price';

  @override
  String get sortRating => 'Best rated';

  @override
  String get sortNewest => 'What\'s new';

  @override
  String get noResultsTitle => 'No products found';

  @override
  String get noResultsSubtitle => 'Try another keyword or remove filters.';

  @override
  String get recentSearches => 'Recent searches';

  @override
  String get clearHistory => 'Clear history';

  @override
  String get suggestionsProducts => 'Products';

  @override
  String get suggestionsBrands => 'Brands';

  @override
  String get suggestionsCategories => 'Categories';

  @override
  String get gridView => 'Grid';

  @override
  String get listView => 'List';

  @override
  String productsIn(String name) {
    return 'Products · $name';
  }

  @override
  String get activeFilters => 'Active filters';

  @override
  String get applyFilters => 'View products';

  @override
  String filterCount(int count) {
    return '$count';
  }

  @override
  String get quickFilters => 'Quick filters';

  @override
  String get onSale => 'On promotion';

  @override
  String get newIn => 'New';

  @override
  String get brandPageTitle => 'Brand';

  @override
  String get categoryPageTitle => 'Category';

  @override
  String get searchTapHint => 'Enter at least 2 characters';

  @override
  String get description => 'Description';

  @override
  String get ingredients => 'Ingredients (INCI)';

  @override
  String get usageAdvice => 'Directions for use';

  @override
  String get precautions => 'Precautions for use';

  @override
  String get sizeLabel => 'Capacity';

  @override
  String get quantityLabel => 'Quantity';

  @override
  String get inStockLabel => 'In stock';

  @override
  String lowStock(int count) {
    return 'Only $count left in stock';
  }

  @override
  String get outOfStock => 'Out of stock';

  @override
  String get addToCart => 'Add to cart';

  @override
  String get addedShort => 'Added';

  @override
  String get quantityDecrease => 'Decrease quantity';

  @override
  String get quantityIncrease => 'Increase quantity';

  @override
  String productCardLabel(String name, String brand, String price) {
    return '$name by $brand, $price';
  }

  @override
  String get unavailable => 'Product unavailable';

  @override
  String addedToCart(String name) {
    return '$name added to cart.';
  }

  @override
  String get viewCart => 'See';

  @override
  String get wishlistAdd => 'Add to favorites';

  @override
  String get wishlistRemove => 'Remove from favorites';

  @override
  String get loginWishlist => 'Log in to add a favorite.';

  @override
  String get loginReview => 'Log in to leave a review.';

  @override
  String ratingSummary(String rating, int count) {
    return '$rating · $count reviews';
  }

  @override
  String reviewsTitle(int count) {
    return 'Reviews ( $count )';
  }

  @override
  String get writeReview => 'Write a review';

  @override
  String get noReviewsTitle => 'No reviews yet';

  @override
  String get noReviewsSubtitle =>
      'Be the first person to share your experience.';

  @override
  String get verifiedPurchase => 'Verified Purchase';

  @override
  String helpfulCount(int count) {
    return 'Helpful ( $count )';
  }

  @override
  String get helpfulThanks => 'Thank you for your vote.';

  @override
  String get reviewDialogTitle => 'Your opinion';

  @override
  String get reviewHint => 'Share your experience…';

  @override
  String get publish => 'Publish';

  @override
  String get thanksReview => 'Thank you for your review!';

  @override
  String deliveryEstimate(String date) {
    return 'Estimated delivery on $date';
  }

  @override
  String get freePickup => 'Free withdrawal';

  @override
  String vatIncludedLabel(String rate) {
    return 'Price incl. VAT · VAT $rate %';
  }

  @override
  String get supplementDisclaimer =>
      'This product is a food supplement, it does not replace a varied and balanced diet.';

  @override
  String get pharmacistAdviceTitle => 'Advice from our pharmacists';

  @override
  String get pharmacistAdviceBody =>
      'Use this treatment as part of a regular routine. If in doubt, ask your pharmacist for advice.';

  @override
  String get completeRoutine => 'Complete your routine';

  @override
  String get boughtTogether => 'Purchased together';

  @override
  String bundleAddTotal(String amount) {
    return 'Add both · $amount';
  }

  @override
  String get bundleAdded => 'Both products have been added to the cart.';

  @override
  String get shareProduct => 'Share the product';

  @override
  String get shareCopied => 'Product link copied.';

  @override
  String get brandLink => 'See the brand';

  @override
  String get starDistribution => 'Grade distribution';

  @override
  String get reviewSortRecent => 'Most recent';

  @override
  String get reviewSortRating => 'Best grades';

  @override
  String get reviewSortHelpful => 'More useful';

  @override
  String saleLabel(int percent) {
    return '- $percent %';
  }

  @override
  String get newLabel => 'New';

  @override
  String loyaltyPoints(int count) {
    return '$count loyalty points';
  }

  @override
  String get loginToVote => 'Log in to vote.';

  @override
  String cartTitle(int count) {
    return 'My cart ( $count )';
  }

  @override
  String get emptyCartTitle => 'Your basket is empty';

  @override
  String get emptyCartBody =>
      'Browse the catalog and add your beauty essentials.';

  @override
  String get discoverCatalogue => 'Discover the catalog';

  @override
  String freeDeliveryRemaining(String amount) {
    return 'Only $amount left for free delivery.';
  }

  @override
  String get freeDeliveryReached => 'Free delivery unlocked!';

  @override
  String get promoCode => 'Promo code';

  @override
  String get promoHint => 'BLOOM10 or PARA20';

  @override
  String get remove => 'Withdraw';

  @override
  String promoApplied(String code, int percent) {
    return 'Code $code applied: - $percent %';
  }

  @override
  String get subtotal => 'Subtotal';

  @override
  String get discountLabel => 'Discount';

  @override
  String get deliveryLabel => 'Delivery';

  @override
  String get totalLabel => 'Total';

  @override
  String get checkout => 'Place order';

  @override
  String get continueShopping => 'Continue shopping';

  @override
  String vatLine(String rate, String amount) {
    return 'Including VAT ( $rate %): $amount';
  }

  @override
  String get clearCart => 'Empty';

  @override
  String itemOne(int count) {
    return '$count item';
  }

  @override
  String itemsMany(int count) {
    return '$count items';
  }

  @override
  String get checkoutTitle => 'Order';

  @override
  String get stepReception => 'Reception';

  @override
  String get stepPayment => 'Payment';

  @override
  String get stepSummary => 'Confirmation';

  @override
  String get receptionMode => 'Receiving mode';

  @override
  String get deliveryOption => 'Delivery';

  @override
  String get pickupOption => 'Withdrawal';

  @override
  String get freeInPharmacy => 'Free in pharmacy';

  @override
  String get deliveryAddress => 'Delivery address';

  @override
  String get noAddressStored =>
      'You do not yet have a registered address. Add one to continue.';

  @override
  String get addAddress => 'Add an address';

  @override
  String get pickupPointAddress =>
      'ParaBloom Pharmacy\n12 rue de la Santé, 75014 Paris';

  @override
  String get pickupHours => 'Collection Monday to Saturday, 9 a.m. – 7 p.m.';

  @override
  String get paymentMode => 'Payment method';

  @override
  String get cardPayment => 'Bank card';

  @override
  String get walletPayment => 'ParaBloom Wallet';

  @override
  String get codPayment => 'Cash on delivery';

  @override
  String get cardHint => 'Simulated payment, no real debit.';

  @override
  String get walletHint => 'Demo balance.';

  @override
  String get codHint => 'Pay the delivery person in cash.';

  @override
  String get simulatedPayment =>
      'Payment is simulated for this demonstration: no card is charged.';

  @override
  String get orderSummary => 'Summary';

  @override
  String payAmount(String amount) {
    return 'Pay $amount';
  }

  @override
  String get addressToConfirm => 'Address to be confirmed';

  @override
  String get errorEmptyCart => 'Your basket is empty.';

  @override
  String get chooseAddress => 'Choose a delivery address.';

  @override
  String get backToCart => 'Basket';

  @override
  String get receptionLabel => 'Reception';

  @override
  String get paymentLabelCheckout => 'Payment';

  @override
  String get pickupInPharmacy => 'Pharmacy collection';

  @override
  String deliveryFeeShort(String fee, String threshold) {
    return '$fee · free from $threshold';
  }

  @override
  String get loginTitle => 'Connection';

  @override
  String get welcomeBack => 'Welcome back with us';

  @override
  String get loginSubtitle =>
      'Log in to find your orders, addresses and favorites.';

  @override
  String get emailLabel => 'E-mail address';

  @override
  String get passwordLabel => 'Password';

  @override
  String get forgotPassword => 'Forgotten password?';

  @override
  String get loginButton => 'Log in';

  @override
  String get createAccount => 'Create an account';

  @override
  String get accountCreated => 'Your ParaBloom account is created.';

  @override
  String get welcomeMessage => 'Welcome to ParaBloom!';

  @override
  String get registerTitle => 'Create an account';

  @override
  String get registerSubtitle =>
      'Create your account to order and track your deliveries.';

  @override
  String get registerHeading => 'Join ParaBloom';

  @override
  String get fullName => 'Full name';

  @override
  String get phoneOptional => 'Telephone (optional)';

  @override
  String get passwordMin => 'Password (8 characters minimum)';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get createMyAccount => 'Create my account';

  @override
  String get alreadyAccount => 'I already have an account';

  @override
  String get nameRequired => 'Name is required';

  @override
  String get emailRequired => 'Email is required';

  @override
  String get emailInvalid => 'Invalid email address';

  @override
  String get passwordRequired => 'Password is required';

  @override
  String get passwordMinError => 'Password must contain at least 8 characters';

  @override
  String get passwordsMismatch => 'Passwords do not match';

  @override
  String get forgotTitle => 'Reset your password';

  @override
  String get forgotSubtitle =>
      'Enter your account email address. If it exists, a reset link will be sent to you and your request will be passed to the administrator, who can also give you a new password.';

  @override
  String get sendLink => 'Send link';

  @override
  String get backToLogin => 'Return to login';

  @override
  String get errorOccurred => 'An error has occurred.';

  @override
  String get apiTimeout => 'The server is taking too long to respond.';

  @override
  String get apiOffline => 'Unable to reach the server.';

  @override
  String get apiInvalidRequest => 'The request is invalid.';

  @override
  String get apiAuthenticationRequired => 'Authentication required.';

  @override
  String get apiForbidden => 'Access denied.';

  @override
  String get apiNotFound => 'Item not found.';

  @override
  String get apiConflict => 'A conflict occurred.';

  @override
  String get apiInvalidResponse => 'Invalid server response.';

  @override
  String get promoEnterCode => 'Enter a promo code.';

  @override
  String get promoInvalidCode => 'Invalid promo code.';

  @override
  String get standardVariant => 'Standard';

  @override
  String pointsShort(int points) {
    return '$points pts';
  }

  @override
  String get myAccount => 'My account';

  @override
  String get accountPromptTitle => 'Your ParaBloom account';

  @override
  String get accountPromptSubtitle =>
      'Log in to track your orders, manage your addresses and your favorites.';

  @override
  String guestPerksFreeDelivery(String amount) {
    return 'Free delivery from $amount';
  }

  @override
  String get guestPerksPickup => 'Free pharmacy collection';

  @override
  String get guestPerksFavourites => 'Favorites synced';

  @override
  String get statOrders => 'Orders';

  @override
  String get statFavourites => 'Favorites';

  @override
  String get statStatus => 'Status';

  @override
  String get statusClient => 'Customer';

  @override
  String get statusAdmin => 'Admin';

  @override
  String get myOrders => 'My orders';

  @override
  String get myOrdersSubtitle => 'Tracking and history';

  @override
  String get myAddresses => 'My addresses';

  @override
  String get myAddressesSubtitle => 'Delivery and invoicing';

  @override
  String get myFavourites => 'My favorites';

  @override
  String favouritesCount(int count) {
    return '$count saved product';
  }

  @override
  String get adminPanel => 'Admin Panel';

  @override
  String get adminPanelSubtitle => 'Accessible from the browser';

  @override
  String get adminDialogTitle => 'ParaBloom Administration';

  @override
  String get adminDialogBody =>
      'Open the admin panel in your browser to manage products, inventory and orders.';

  @override
  String get settings => 'Settings';

  @override
  String get settingsSubtitle => 'Notifications and information';

  @override
  String get logout => 'Log out';

  @override
  String get logoutSubtitle => 'See you soon!';

  @override
  String get logoutConfirm => 'Log out?';

  @override
  String get logoutBody => 'You can reconnect at any time.';

  @override
  String get editProfile => 'Edit my profile';

  @override
  String get profileUpdated => 'Profile updated.';

  @override
  String get myInfo => 'My information';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPassword => 'New password (8 characters min.)';

  @override
  String get changePassword => 'Change password';

  @override
  String get sensitiveZone => 'Sensitive area';

  @override
  String get deleteAccount => 'Delete my account';

  @override
  String get deleteAccountConfirm => 'Permanently delete your account?';

  @override
  String get deleteAccountBody =>
      'This cannot be undone. Your orders are anonymised.';

  @override
  String get passwordChanged => 'Password changed.';

  @override
  String get passwordMinSnack =>
      'The new password must contain at least 8 characters.';

  @override
  String get addressesTitle => 'My addresses';

  @override
  String get addAddressShort => 'Add';

  @override
  String get noAddressesTitle => 'No registered address';

  @override
  String get noAddressesSubtitle => 'Add an address for your deliveries.';

  @override
  String get deleteAddressTitle => 'Delete this address?';

  @override
  String get deleteAddressBody => 'This action is final.';

  @override
  String get editAddress => 'Change address';

  @override
  String get newAddress => 'New address';

  @override
  String get labelField => 'Label (Home, Office…)';

  @override
  String get streetField => 'Address';

  @override
  String get cityField => 'City';

  @override
  String get postcodeField => 'Postcode';

  @override
  String get useMyLocation => 'Use my location';

  @override
  String get locating => 'Locating…';

  @override
  String get removeLocation => 'Remove location';

  @override
  String locationCaptured(String coords) {
    return 'Location saved: $coords';
  }

  @override
  String get locationServiceDisabled =>
      'Turn on your device location to use this feature.';

  @override
  String get locationPermissionDenied =>
      'Location denied. You can enter the address manually.';

  @override
  String get locationPermissionDeniedForever =>
      'Location blocked. Allow it in your browser or device settings.';

  @override
  String get locationTimeout =>
      'The location could not be obtained. Try again.';

  @override
  String get locationUnsupported => 'Location is not available on this device.';

  @override
  String get locationError => 'Unable to get your location.';

  @override
  String get locationMapAttribution => 'Map © OpenStreetMap';

  @override
  String get phoneField => 'Phone';

  @override
  String get saveAddress => 'Save';

  @override
  String get labelRequired => 'The wording is required';

  @override
  String get streetRequired => 'Address is required';

  @override
  String get cityRequired => 'The city is required';

  @override
  String get phoneRequired => 'Telephone is obligatory';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get notificationsSection => 'Notifications';

  @override
  String get orderUpdates => 'Order tracking';

  @override
  String get orderUpdatesSubtitle => 'Alerts for each status change.';

  @override
  String get offersPromos => 'Offers and promotions';

  @override
  String get offersPromosSubtitle => 'Promo codes and ParaBloom news.';

  @override
  String get applicationSection => 'Application';

  @override
  String get versionLabel => 'Version';

  @override
  String get serverLabel => 'Server';

  @override
  String get languageLabel => 'Language';

  @override
  String get marketLabel => 'Walk';

  @override
  String get aboutSection => 'About';

  @override
  String get aboutBody =>
      'Online drugstore: face and body care, hair, hygiene, baby and supplements. Advice and selection carried out with pharmacists.';

  @override
  String demoLine(String fee, String threshold) {
    return 'Simulated payment · Delivery $fee · Free from $threshold · Free pickup';
  }

  @override
  String get frenchLanguage => 'French';

  @override
  String get englishLanguage => 'English';

  @override
  String get arabicLanguage => 'العربية';

  @override
  String get marketFrance => 'France (EUR)';

  @override
  String get marketUK => 'United Kingdom (GBP)';

  @override
  String get marketTunisia => 'Tunisia (TND)';

  @override
  String get languageChanged => 'Updated language.';

  @override
  String get marketChanged => 'Market updated.';

  @override
  String get ordersTitle => 'My orders';

  @override
  String get noOrdersTitle => 'No orders at the moment';

  @override
  String get noOrdersBody => 'Your orders and their tracking will appear here.';

  @override
  String orderArticles(int count) {
    return '$count item';
  }

  @override
  String orderedOn(String date) {
    return 'Ordered on $date';
  }

  @override
  String get trackingTitle => 'Order tracking';

  @override
  String get refresh => 'Refresh';

  @override
  String get orderNotFound => 'Order not found.';

  @override
  String updateFailed(String error) {
    return 'Refresh failed: $error';
  }

  @override
  String get orderDeliveredTitle => 'Order delivered';

  @override
  String get orderDeliveredBody =>
      'Thank you for your trust. See you soon on ParaBloom!';

  @override
  String get orderPreparingBody =>
      'We prepare your order with care. This page updates automatically.';

  @override
  String get articlesTitle => 'Items';

  @override
  String get deliverySection => 'Delivery';

  @override
  String get pickupAddress =>
      'Pharmacy collection\n12 rue de la Santé, 75014 Paris';

  @override
  String paymentPrefix(String method) {
    return 'Payment: $method';
  }

  @override
  String get statusReceived => 'Received';

  @override
  String get statusPreparing => 'In preparation';

  @override
  String get statusInDelivery => 'In delivery';

  @override
  String get statusDelivered => 'Livery';

  @override
  String notificationOrder(String reference, String status) {
    return 'Order $reference · $status';
  }

  @override
  String get noNotificationsTitle => 'No notifications';

  @override
  String get noNotificationsBody =>
      'You will be informed of the tracking of your orders here.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String priceIncVat(String rate) {
    return 'Price including VAT · VAT $rate %';
  }

  @override
  String get loginCheckout => 'Sign in to complete your order.';

  @override
  String get wishlistGuestTitle => 'Your favourites are waiting';

  @override
  String get wishlistGuestBody => 'Sign in to find the products you saved.';

  @override
  String get noFavouritesTitle => 'No favourites yet';

  @override
  String get noFavouritesBody => 'Tap the heart on a product to find it here.';

  @override
  String get versionValue => '1.0.0 (demo)';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get pointsLabel => 'Loyalty points';

  @override
  String get loyaltyTitle => 'My loyalty points';

  @override
  String get loyaltySubtitle =>
      'Earn points on every order and redeem them for discounts.';

  @override
  String get tierBronze => 'Bronze';

  @override
  String get tierSilver => 'Silver';

  @override
  String get tierGold => 'Gold';

  @override
  String loyaltyNextTier(int points, String tier) {
    return '$points points to reach $tier';
  }

  @override
  String loyaltyProgress(int current, int goal) {
    return '$current / $goal points';
  }

  @override
  String get loyaltyRewards => 'Rewards';

  @override
  String loyaltyRewardDesc(int percent, String code) {
    return '-$percent% with code $code';
  }

  @override
  String get redeem => 'Redeem';

  @override
  String redeemConfirmTitle(int points) {
    return 'Redeem $points points?';
  }

  @override
  String redeemConfirmBody(int percent) {
    return 'You will receive a -$percent% promo code.';
  }

  @override
  String get redeemSuccessTitle => 'Your promo code';

  @override
  String redeemSuccessBody(String code) {
    return 'Use the code $code in your cart.';
  }

  @override
  String get copyCode => 'Copy code';

  @override
  String get codeCopied => 'Code copied.';

  @override
  String get loyaltyEmpty => 'Place an order to earn your first points.';

  @override
  String pointsEarned(int points) {
    return 'You earned $points points with this order.';
  }

  @override
  String get myEssentials => 'My essentials';

  @override
  String get essentialsSubtitle => 'Your most ordered products.';

  @override
  String get essentialsEmptyTitle => 'No essentials yet';

  @override
  String get essentialsEmptyBody =>
      'Your recurring products will appear here after your orders.';

  @override
  String get replenish => 'Replenish';

  @override
  String get reorder => 'Reorder';

  @override
  String reorderAdded(int count) {
    return '$count item(s) added to the cart.';
  }

  @override
  String get reorderReminderTitle => 'Time to restock';

  @override
  String reorderReminderBody(int days) {
    return 'Your last order was $days days ago. Think about your essentials.';
  }

  @override
  String get reorderReminderAction => 'View my essentials';

  @override
  String get orderTimeline => 'Detailed tracking';

  @override
  String get cancelOrder => 'Cancel order';

  @override
  String get cancelOrderConfirm => 'Cancel this order?';

  @override
  String get cancelOrderBody =>
      'Products will be restocked and earned points removed.';

  @override
  String get orderCancelled => 'Order cancelled.';

  @override
  String get downloadInvoice => 'Download invoice';

  @override
  String get invoiceUnavailable => 'Invoice unavailable.';

  @override
  String get invoiceDownloaded => 'Invoice downloaded.';

  @override
  String invoiceTitle(String reference) {
    return 'Invoice $reference';
  }

  @override
  String get orderNotes => 'Order note';

  @override
  String get orderNotesHint => 'Delivery instructions, access code…';

  @override
  String get pickupPointTitle => 'Pickup point';

  @override
  String get pickupPointChoose => 'Choose a pharmacy';

  @override
  String get pickupPointRequired => 'Choose a pickup point.';

  @override
  String pickupHoursLabel(String hours) {
    return 'Opening hours: $hours';
  }

  @override
  String get deliveryStandard => 'Standard delivery';

  @override
  String get deliveryExpress => 'Express delivery';

  @override
  String deliveryStandardFee(String fee) {
    return '$fee · within 2–4 days';
  }

  @override
  String deliveryExpressFee(String fee) {
    return '+$fee · within 24 h';
  }

  @override
  String get confirmationTitle => 'Order confirmed!';

  @override
  String confirmationBody(String name, String reference) {
    return 'Thank you $name, your order $reference has been received.';
  }

  @override
  String get confirmationEmail => 'A confirmation email has just been sent.';

  @override
  String get confirmationTrack => 'Track my order';

  @override
  String get confirmationContinue => 'Continue shopping';

  @override
  String freeDeliveryProgress(String remaining) {
    return '$remaining away from free delivery';
  }

  @override
  String get saveForLater => 'Save for later';

  @override
  String get savedForLaterTitle => 'Saved for later';

  @override
  String get moveToCart => 'Move to cart';

  @override
  String priceChanged(String price) {
    return 'This item\'s price changed: $price.';
  }

  @override
  String get priceChangedApply => 'Update';

  @override
  String stockChanged(int count) {
    return 'Available stock: $count. Quantity adjusted.';
  }

  @override
  String onlyXLeft(int count) {
    return 'Only $count left in stock';
  }

  @override
  String get youMayAlsoLike => 'Complete your routine';

  @override
  String get markAllRead => 'Mark all as read';

  @override
  String get deviceNotifications => 'Device notifications';

  @override
  String get deviceNotificationsSubtitle =>
      'System alerts while the app is open.';

  @override
  String get notificationPermissionDenied =>
      'System notifications were refused.';

  @override
  String notificationDeviceBody(String reference, String status) {
    return 'Your order $reference is now: $status.';
  }

  @override
  String get onboardingTitle1 => 'Welcome to ParaBloom';

  @override
  String get onboardingBody1 =>
      'Your online drugstore, with pharmacist advice.';

  @override
  String get onboardingTitle2 => 'Delivery or pickup';

  @override
  String onboardingBody2(String amount) {
    return 'Free delivery from $amount, or free pharmacy pickup.';
  }

  @override
  String get onboardingTitle3 => 'Track and reorder';

  @override
  String get onboardingBody3 =>
      'Track orders, download invoices and reorder in one tap.';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingStart => 'Get started';

  @override
  String onboardingPage(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get faqTitle => 'Frequently asked questions';

  @override
  String get faqSubtitle => 'Delivery, returns, payment…';

  @override
  String get contactTitle => 'Contact';

  @override
  String get contactSubtitle => 'Our team replies to you.';

  @override
  String get contactIntro =>
      'A question? Our team replies within 24 business hours.';

  @override
  String get contactName => 'Your name';

  @override
  String get contactEmail => 'Your email';

  @override
  String get contactMessage => 'Your message';

  @override
  String get contactSend => 'Send message';

  @override
  String get contactSent => 'Message sent. We will reply shortly.';

  @override
  String contactEmailUs(String email) {
    return 'Email $email';
  }

  @override
  String contactCallUs(String phone) {
    return 'Call $phone';
  }

  @override
  String get faqQ1 => 'What are the delivery times?';

  @override
  String get faqA1 =>
      'Standard delivery arrives within 2–4 business days. Express arrives within 24 h. Pharmacy pickup is free and ready within 2 h.';

  @override
  String get faqQ2 => 'Is delivery free?';

  @override
  String faqA2(String amount) {
    return 'Delivery is free from $amount after discount. Pharmacy pickup stays free with no minimum.';
  }

  @override
  String get faqQ3 => 'How do I track my order?';

  @override
  String get faqA3 =>
      'Open My orders to see the detailed timeline, download your invoice or reorder in one tap.';

  @override
  String get faqQ4 => 'Can I cancel my order?';

  @override
  String get faqA4 =>
      'Yes, while the order is “Received”. Products are restocked and points removed.';

  @override
  String get faqQ5 => 'Is payment real?';

  @override
  String get faqA5 => 'No. This demo simulates payment: no amount is charged.';

  @override
  String get legalTitle => 'Legal information';

  @override
  String get legalSubtitle => 'Terms, legal notice, privacy.';

  @override
  String get termsTitle => 'Terms and conditions of sale';

  @override
  String get mentionsTitle => 'Legal notice';

  @override
  String get privacyTitle => 'Privacy policy';

  @override
  String get cookiesTitle => 'Cookies and consent';

  @override
  String get termsBody =>
      'ParaBloom is a demonstration. Orders, payments and deliveries are simulated. Prices include VAT at 20%. The 14-day right of withdrawal applies to unopened products. Drugstore products do not replace medical advice.';

  @override
  String get mentionsBody =>
      'ParaBloom — educational demonstration. Fictional office: 12 rue de la Santé, 75014 Paris. Publication manager: the ParaBloom team. Hosting: local demonstration environment. Contact: contact@parabloom.fr.';

  @override
  String get privacyBody =>
      'We keep your name, email, phone, addresses and orders to process your purchases. You can export or delete your data from Settings. No data is sold. Payments are simulated and no banking data is collected.';

  @override
  String get cookiesBody =>
      'Essential cookies keep your cart and session. Analytics and personalisation cookies are optional and can be refused without blocking the site.';

  @override
  String get storesTitle => 'Our pickup points';

  @override
  String get storesSubtitle => 'Find the nearest pharmacy.';

  @override
  String get acceptAll => 'Accept all';

  @override
  String get rejectOptional => 'Reject optional';

  @override
  String get savePreferences => 'Save my choices';

  @override
  String get cookieEssential => 'Essential cookies';

  @override
  String get cookieEssentialBody =>
      'Required for the cart, sign-in and security.';

  @override
  String get cookieAnalytics => 'Analytics';

  @override
  String get cookieAnalyticsBody => 'Helps us improve journeys anonymously.';

  @override
  String get cookieMarketing => 'Marketing personalisation';

  @override
  String get cookieMarketingBody =>
      'Recommendations and offers tailored to your purchases.';

  @override
  String get cookieConsentSaved => 'Preferences saved.';

  @override
  String get cookieBannerBody =>
      'We use essential cookies and, with your consent, analytics and personalisation cookies.';

  @override
  String get cookieManage => 'Manage';

  @override
  String get cookieAccept => 'Accept';

  @override
  String get privacySection => 'Personal data';

  @override
  String get downloadData => 'Download my data';

  @override
  String get downloadDataSubtitle => 'JSON export of your account and orders.';

  @override
  String get deleteAccountSubtitle =>
      'Permanently delete your account and data.';

  @override
  String get deleteAccountDone => 'Your account has been deleted.';

  @override
  String get exportReady => 'Export downloaded.';

  @override
  String exportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String get reorderReminders => 'Reorder reminders';

  @override
  String get reorderRemindersSubtitle =>
      'Suggest your essentials after 30 days.';

  @override
  String get legalSection => 'Help and information';

  @override
  String get useCode => 'Use this code';

  @override
  String get notEnoughPoints => 'Not enough points.';
}
