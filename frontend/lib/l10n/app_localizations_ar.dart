// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'بارا بلوم';

  @override
  String get appTagline => 'الصيدلية الخاصة بك على الإنترنت';

  @override
  String get appFooter => 'ParaBloom · صيدلية على الإنترنت';

  @override
  String get appCopyright => '© 2026 ParaBloom — مظاهرة';

  @override
  String get loading => 'تحميل…';

  @override
  String get loadingCatalogue => 'جارٍ تحميل الكتالوج…';

  @override
  String get loadingProduct => 'جارٍ تحميل المنتج…';

  @override
  String get loadingReviews => 'جارٍ تحميل التقييمات…';

  @override
  String get loadingAddresses => 'جارٍ تحميل عناوينك…';

  @override
  String get loadingOrders => 'جارٍ تحميل طلباتك…';

  @override
  String get loadingFavourites => 'جارٍ تحميل المفضلة…';

  @override
  String get loadingOrder => 'جارٍ تحميل طلبك…';

  @override
  String get retry => 'حاول ثانية';

  @override
  String get errorTitle => 'عفوا، شيء غير متوقع';

  @override
  String get cancel => 'يلغي';

  @override
  String get save => 'يحفظ';

  @override
  String get delete => 'يمسح';

  @override
  String get close => 'يغلق';

  @override
  String get edit => 'للتعديل';

  @override
  String get add => 'يضيف';

  @override
  String get seeAll => 'شاهد الكل';

  @override
  String get back => 'خلف';

  @override
  String get continueLabel => 'يكمل';

  @override
  String get search => 'للبحث';

  @override
  String get clear => 'لمحو';

  @override
  String get all => 'الجميع';

  @override
  String get apply => 'يتقدم';

  @override
  String get free => 'عرضت';

  @override
  String get view => 'يرى';

  @override
  String get share => 'يشارك';

  @override
  String get comingSoon => 'هذه الصفحة قريبا.';

  @override
  String get requiredField => 'هذه الخانة مطلوبه';

  @override
  String get navHome => 'مرحباً';

  @override
  String get navCatalogue => 'كتالوج';

  @override
  String get navCart => 'سلة';

  @override
  String get navProfile => 'حساب تعريفي';

  @override
  String get notifications => 'إشعارات';

  @override
  String homeGreeting(String name) {
    return 'صباح الخير $name!';
  }

  @override
  String get homeGreetingGuest => 'صباح الخير!';

  @override
  String get homeSubtitle => 'صيدلية الإنترنت الخاصة بك، يتم تسليمها بعناية.';

  @override
  String get searchHint => 'ابحث عن منتج أو علامة تجارية...';

  @override
  String get byNeed => 'بالحاجة';

  @override
  String get bestSellers => 'أفضل البائعين';

  @override
  String get flashSales => 'مبيعات فلاش';

  @override
  String get newArrivals => 'ما هو الجديد';

  @override
  String get recommendedForYou => 'موصى به لك';

  @override
  String get recentlyViewed => 'شوهد مؤخرا';

  @override
  String get ourBrands => 'بيوتنا';

  @override
  String trustFreeDelivery(String amount) {
    return 'التوصيل مجاني من $amount';
  }

  @override
  String get trustSecurePayment => 'الدفع الآمن';

  @override
  String get trustPharmacist => 'نصيحة الصيدلة';

  @override
  String get trustReturns => 'إرجاع سهل خلال 30 يومًا';

  @override
  String get newsletterTitle => 'دعونا نبقى على اتصال';

  @override
  String get newsletterBody => 'احصل على نصائحنا وعروضنا، دون البريد العشوائي.';

  @override
  String get newsletterHint => 'عنوان بريدك الإلكتروني';

  @override
  String get newsletterButton => 'أنا أسجل';

  @override
  String get newsletterThanks => 'شكرًا! تم حفظ تسجيلك.';

  @override
  String get newsletterInvalid => 'أدخل عنوان بريد إلكتروني صالحًا.';

  @override
  String get footerAbout => 'عن';

  @override
  String get footerHelp => 'يساعد';

  @override
  String get footerLegal => 'المعلومات القانونية';

  @override
  String get footerContact => 'اتصال';

  @override
  String get footerShipping => 'توصيل';

  @override
  String get footerReturns => 'المرتجعات';

  @override
  String get footerPrivacy => 'السرية';

  @override
  String get footerTerms => 'الشروط والأحكام العامة';

  @override
  String flashEndsIn(String time) {
    return 'ينتهي في $time';
  }

  @override
  String get flashEnded => 'انتهى العرض';

  @override
  String get promoTitle => 'ما يصل إلى -20%';

  @override
  String promoBody(String amount) {
    return 'مع الرمز PARA20 في سلتك. التوصيل مجاني من $amount بعد الولادة.';
  }

  @override
  String get promoShopNow => 'أنا الاستفادة منه';

  @override
  String get categoryTitle => 'فئات';

  @override
  String get catalogueTitle => 'كتالوج';

  @override
  String resultOne(int count) {
    return '$count منتج';
  }

  @override
  String resultsMany(int count) {
    return '$count منتجات';
  }

  @override
  String get filters => 'المرشحات';

  @override
  String get clearAll => 'مسح الكل';

  @override
  String get filterCategories => 'فئات';

  @override
  String get filterBrands => 'العلامات التجارية';

  @override
  String get filterNeeds => 'الاحتياجات';

  @override
  String get filterPrice => 'سعر';

  @override
  String get inStockOnly => 'في المخزون فقط';

  @override
  String get onSaleOnly => 'على الترويج';

  @override
  String get sortPopular => 'شعبية';

  @override
  String get sortPriceAsc => 'زيادة السعر';

  @override
  String get sortPriceDesc => 'سعر تنازلي';

  @override
  String get sortRating => 'أفضل تقييم';

  @override
  String get sortNewest => 'ما هو الجديد';

  @override
  String get noResultsTitle => 'لم يتم العثور على منتجات';

  @override
  String get noResultsSubtitle =>
      'جرّب كلمة رئيسية أخرى أو قم بإزالة عوامل التصفية.';

  @override
  String get recentSearches => 'عمليات البحث الأخيرة';

  @override
  String get clearHistory => 'مسح التاريخ';

  @override
  String get suggestionsProducts => 'منتجات';

  @override
  String get suggestionsBrands => 'العلامات التجارية';

  @override
  String get suggestionsCategories => 'فئات';

  @override
  String get gridView => 'شبكة';

  @override
  String get listView => 'قائمة';

  @override
  String productsIn(String name) {
    return 'منتجات · $name';
  }

  @override
  String get activeFilters => 'مرشحات نشطة';

  @override
  String get applyFilters => 'عرض المنتجات';

  @override
  String filterCount(int count) {
    return '$count';
  }

  @override
  String get quickFilters => 'مرشحات سريعة';

  @override
  String get onSale => 'على الترويج';

  @override
  String get newIn => 'جديد';

  @override
  String get brandPageTitle => 'ماركة';

  @override
  String get categoryPageTitle => 'فئة';

  @override
  String get searchTapHint => 'أدخل حرفين على الأقل';

  @override
  String get description => 'وصف';

  @override
  String get ingredients => 'المكونات (إنسي)';

  @override
  String get usageAdvice => 'اتجاهات للاستخدام';

  @override
  String get precautions => 'احتياطات الاستخدام';

  @override
  String get sizeLabel => 'سعة';

  @override
  String get quantityLabel => 'كمية';

  @override
  String get inStockLabel => 'في الأوراق المالية';

  @override
  String lowStock(int count) {
    return 'أكثر من $count في الأوراق المالية';
  }

  @override
  String get outOfStock => 'Out of stock';

  @override
  String get addToCart => 'أضف إلى السلة';

  @override
  String get addedShort => 'تمت الإضافة';

  @override
  String get quantityDecrease => 'تقليل الكمية';

  @override
  String get quantityIncrease => 'زيادة الكمية';

  @override
  String productCardLabel(String name, String brand, String price) {
    return '$name من $brand، $price';
  }

  @override
  String get unavailable => 'المنتج غير متوفر';

  @override
  String addedToCart(String name) {
    return '$name تمت إضافتها إلى سلة التسوق.';
  }

  @override
  String get viewCart => 'يرى';

  @override
  String get wishlistAdd => 'أضف إلى المفضلة';

  @override
  String get wishlistRemove => 'إزالة من المفضلة';

  @override
  String get loginWishlist => 'قم بتسجيل الدخول لإضافة المفضلة.';

  @override
  String get loginReview => 'تسجيل الدخول لترك التعليق.';

  @override
  String ratingSummary(String rating, int count) {
    return '$rating · $count يلاحظ';
  }

  @override
  String reviewsTitle(int count) {
    return 'يلاحظ ( $count )';
  }

  @override
  String get writeReview => 'اكتب مراجعة';

  @override
  String get noReviewsTitle => 'لا توجد تعليقات حتى الآن';

  @override
  String get noReviewsSubtitle => 'كن أول شخص يشارك تجربتك.';

  @override
  String get verifiedPurchase => 'التحقق من الشراء';

  @override
  String helpfulCount(int count) {
    return 'مفيد ( $count )';
  }

  @override
  String get helpfulThanks => 'شكرا لتصويتك.';

  @override
  String get reviewDialogTitle => 'رأيك';

  @override
  String get reviewHint => 'شارك تجربتك…';

  @override
  String get publish => 'نشر';

  @override
  String get thanksReview => 'شكرا لمراجعتك!';

  @override
  String deliveryEstimate(String date) {
    return 'التسليم المقدر على $date';
  }

  @override
  String get freePickup => 'سحب مجاني';

  @override
  String vatIncludedLabel(String rate) {
    return 'السعر شامل ضريبة القيمة المضافة · ضريبة القيمة المضافة $rate %';
  }

  @override
  String get supplementDisclaimer =>
      'هذا المنتج عبارة عن مكمل غذائي، ولا يحل محل نظام غذائي متنوع ومتوازن.';

  @override
  String get pharmacistAdviceTitle => 'نصيحة من الصيادلة لدينا';

  @override
  String get pharmacistAdviceBody =>
      'استخدم هذا العلاج كجزء من روتين منتظم. إذا كنت في شك، اسأل الصيدلي للحصول على المشورة.';

  @override
  String get completeRoutine => 'أكمل روتينك';

  @override
  String get boughtTogether => 'تم شراؤها معًا';

  @override
  String bundleAddTotal(String amount) {
    return 'أضف كلاهما $amount';
  }

  @override
  String get bundleAdded => 'تمت إضافة كلا المنتجين إلى سلة التسوق.';

  @override
  String get shareProduct => 'شارك المنتج';

  @override
  String get shareCopied => 'تم نسخ رابط المنتج.';

  @override
  String get brandLink => 'انظر العلامة التجارية';

  @override
  String get starDistribution => 'توزيع الدرجات';

  @override
  String get reviewSortRecent => 'الأحدث';

  @override
  String get reviewSortRating => 'أفضل الدرجات';

  @override
  String get reviewSortHelpful => 'أكثر فائدة';

  @override
  String saleLabel(int percent) {
    return '- $percent %';
  }

  @override
  String get newLabel => 'جديد';

  @override
  String loyaltyPoints(int count) {
    return '$count نقاط الولاء';
  }

  @override
  String get loginToVote => 'تسجيل الدخول للتصويت.';

  @override
  String cartTitle(int count) {
    return 'سلتي ( $count )';
  }

  @override
  String get emptyCartTitle => 'سلتك فارغة';

  @override
  String get emptyCartBody => 'تصفح الكتالوج وأضف أساسيات الجمال الخاصة بك.';

  @override
  String get discoverCatalogue => 'اكتشف الكتالوج';

  @override
  String freeDeliveryRemaining(String amount) {
    return 'أكثر من $amount للتوصيل المجاني.';
  }

  @override
  String get freeDeliveryReached => 'Free delivery unlocked!';

  @override
  String get promoCode => 'الرمز الترويجي';

  @override
  String get promoHint => 'بلوم 10 أو بارا 20';

  @override
  String get remove => 'ينسحب';

  @override
  String promoApplied(String code, int percent) {
    return 'شفرة $code مُطبَّق: - $percent %';
  }

  @override
  String get subtotal => 'المجموع الفرعي';

  @override
  String get discountLabel => 'تخفيض';

  @override
  String get deliveryLabel => 'توصيل';

  @override
  String get totalLabel => 'المجموع';

  @override
  String get checkout => 'وضع النظام';

  @override
  String get continueShopping => 'مواصلة التسوق';

  @override
  String vatLine(String rate, String amount) {
    return 'شامل ضريبة القيمة المضافة ( $rate %): $amount';
  }

  @override
  String get clearCart => 'فارغ';

  @override
  String itemOne(int count) {
    return '$count شرط';
  }

  @override
  String itemsMany(int count) {
    return '$count أغراض';
  }

  @override
  String get checkoutTitle => 'طلب';

  @override
  String get stepReception => 'استقبال';

  @override
  String get stepPayment => 'قسط';

  @override
  String get stepSummary => 'تأكيد';

  @override
  String get receptionMode => 'وضع الاستلام';

  @override
  String get deliveryOption => 'توصيل';

  @override
  String get pickupOption => 'انسحاب';

  @override
  String get freeInPharmacy => 'مجانا في الصيدلية';

  @override
  String get deliveryAddress => 'عنوان التسليم';

  @override
  String get noAddressStored => 'ليس لديك عنوان مسجل بعد. أضف واحدًا للمتابعة.';

  @override
  String get addAddress => 'أضف عنوانا';

  @override
  String get pickupPointAddress =>
      'صيدلية بارابلوم\n12 شارع لا سانتي، 75014 باريس';

  @override
  String get pickupHours =>
      'الاستلام من الاثنين إلى السبت، من 9 صباحًا إلى 7 مساءً';

  @override
  String get paymentMode => 'طريقة الدفع';

  @override
  String get cardPayment => 'البطاقة المصرفية';

  @override
  String get walletPayment => 'محفظة بارابلوم';

  @override
  String get codPayment => 'نقدا عند التسليم';

  @override
  String get cardHint => 'محاكاة الدفع، لا يوجد خصم حقيقي.';

  @override
  String get walletHint => 'الرصيد التجريبي.';

  @override
  String get codHint => 'ادفع لشخص التوصيل نقدًا.';

  @override
  String get simulatedPayment =>
      'تتم محاكاة الدفع لهذا العرض التوضيحي: لا يتم شحن أي بطاقة.';

  @override
  String get orderSummary => 'ملخص';

  @override
  String payAmount(String amount) {
    return 'يدفع $amount';
  }

  @override
  String get addressToConfirm => 'سيتم تأكيد العنوان';

  @override
  String get errorEmptyCart => 'سلتك فارغة.';

  @override
  String get chooseAddress => 'اختر عنوان التسليم.';

  @override
  String get backToCart => 'سلة';

  @override
  String get receptionLabel => 'استقبال';

  @override
  String get paymentLabelCheckout => 'قسط';

  @override
  String get pickupInPharmacy => 'جمع الصيدلية';

  @override
  String deliveryFeeShort(String fee, String threshold) {
    return '$fee · متاح من $threshold';
  }

  @override
  String get loginTitle => 'اتصال';

  @override
  String get welcomeBack => 'مرحبا بكم مرة أخرى معنا';

  @override
  String get loginSubtitle =>
      'قم بتسجيل الدخول للعثور على طلباتك وعناوينك ومفضلاتك.';

  @override
  String get emailLabel => 'عنوان البريد الإلكتروني';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get forgotPassword => 'هل نسيت كلمة المرور؟';

  @override
  String get loginButton => 'تسجيل الدخول';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get accountCreated => 'تم إنشاء حساب ParaBloom الخاص بك.';

  @override
  String get welcomeMessage => 'مرحبا بكم في بارابلوم!';

  @override
  String get registerTitle => 'إنشاء حساب';

  @override
  String get registerSubtitle =>
      'قم بإنشاء حسابك لطلب وتتبع عمليات التسليم الخاصة بك.';

  @override
  String get registerHeading => 'انضم إلى بارابلوم';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get phoneOptional => 'الهاتف (اختياري)';

  @override
  String get passwordMin => 'كلمة المرور (8 أحرف على الأقل)';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get createMyAccount => 'إنشاء حسابي';

  @override
  String get alreadyAccount => 'لدي حساب بالفعل';

  @override
  String get nameRequired => 'الاسم مطلوب';

  @override
  String get emailRequired => 'البريد الإلكتروني مطلوب';

  @override
  String get emailInvalid => 'عنوان البريد الإلكتروني غير صالح';

  @override
  String get passwordRequired => 'كلمة المرور مطلوبة';

  @override
  String get passwordMinError =>
      'يجب أن تحتوي كلمة المرور على 8 أحرف على الأقل';

  @override
  String get passwordsMismatch => 'كلمات المرور غير متطابقة';

  @override
  String get forgotTitle => 'إعادة تعيين كلمة المرور الخاصة بك';

  @override
  String get forgotSubtitle =>
      'أدخل عنوان البريد الإلكتروني الخاص بحسابك. إذا كان موجودًا، فسيتم إرسال رابط إعادة التعيين إليك وسيتم تحويل طلبك إلى المسؤول، الذي يمكنه أيضًا تزويدك بكلمة مرور جديدة.';

  @override
  String get sendLink => 'إرسال الرابط';

  @override
  String get backToLogin => 'العودة إلى تسجيل الدخول';

  @override
  String get errorOccurred => 'لقد حدث خطأ.';

  @override
  String get apiTimeout => 'يستغرق الخادم وقتًا طويلاً للرد.';

  @override
  String get apiOffline => 'تعذر الوصول إلى الخادم.';

  @override
  String get apiInvalidRequest => 'الطلب غير صالح.';

  @override
  String get apiAuthenticationRequired => 'المصادقة مطلوبة.';

  @override
  String get apiForbidden => 'تم رفض الوصول.';

  @override
  String get apiNotFound => 'العنصر غير موجود.';

  @override
  String get apiConflict => 'حدث تعارض.';

  @override
  String get apiInvalidResponse => 'استجابة الخادم غير صالحة.';

  @override
  String get promoEnterCode => 'أدخل رمزًا ترويجيًا.';

  @override
  String get promoInvalidCode => 'رمز ترويجي غير صالح.';

  @override
  String get standardVariant => 'قياسي';

  @override
  String pointsShort(int points) {
    return '$points نقطة';
  }

  @override
  String get myAccount => 'حسابي';

  @override
  String get accountPromptTitle => 'حساب ParaBloom الخاص بك';

  @override
  String get accountPromptSubtitle =>
      'قم بتسجيل الدخول لتتبع طلباتك وإدارة عناوينك ومفضلاتك.';

  @override
  String guestPerksFreeDelivery(String amount) {
    return 'التوصيل مجاني من $amount';
  }

  @override
  String get guestPerksPickup => 'مجموعة صيدلية مجانية';

  @override
  String get guestPerksFavourites => 'تمت مزامنة المفضلة';

  @override
  String get statOrders => 'طلبات';

  @override
  String get statFavourites => 'المفضلة';

  @override
  String get statStatus => 'حالة';

  @override
  String get statusClient => 'عميل';

  @override
  String get statusAdmin => 'مسؤل';

  @override
  String get myOrders => 'أوامري';

  @override
  String get myOrdersSubtitle => 'التتبع والتاريخ';

  @override
  String get myAddresses => 'عناويني';

  @override
  String get myAddressesSubtitle => 'التسليم والفواتير';

  @override
  String get myFavourites => 'المفضلة';

  @override
  String favouritesCount(int count) {
    return '$count المنتج المسجل';
  }

  @override
  String get adminPanel => 'لوحة الإدارة';

  @override
  String get adminPanelSubtitle => 'يمكن الوصول إليها من المتصفح';

  @override
  String get adminDialogTitle => 'إدارة بارابلوم';

  @override
  String get adminDialogBody =>
      'افتح لوحة الإدارة في متصفحك لإدارة المنتجات والمخزون والطلبات.';

  @override
  String get settings => 'إعدادات';

  @override
  String get settingsSubtitle => 'الإخطارات والمعلومات';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get logoutSubtitle => 'نراكم قريبا!';

  @override
  String get logoutConfirm => 'تسجيل الخروج؟';

  @override
  String get logoutBody => 'يمكنك إعادة الاتصال في أي وقت.';

  @override
  String get editProfile => 'تحرير ملفي الشخصي';

  @override
  String get profileUpdated => 'تم تحديث الملف الشخصي.';

  @override
  String get myInfo => 'معلوماتي';

  @override
  String get currentPassword => 'كلمة المرور الحالية';

  @override
  String get newPassword => 'كلمة المرور الجديدة (8 أحرف على الأقل)';

  @override
  String get changePassword => 'تغيير كلمة المرور';

  @override
  String get sensitiveZone => 'المنطقة الحساسة';

  @override
  String get deleteAccount => 'Delete my account';

  @override
  String get deleteAccountConfirm => 'Permanently delete your account?';

  @override
  String get deleteAccountBody =>
      'This cannot be undone. Your orders are anonymised.';

  @override
  String get passwordChanged => 'تم تغيير كلمة المرور.';

  @override
  String get passwordMinSnack =>
      'يجب أن تحتوي كلمة المرور الجديدة على 8 أحرف على الأقل.';

  @override
  String get addressesTitle => 'عناويني';

  @override
  String get addAddressShort => 'يضيف';

  @override
  String get noAddressesTitle => 'لا يوجد عنوان مسجل';

  @override
  String get noAddressesSubtitle => 'أضف عنوانًا لعمليات التسليم الخاصة بك.';

  @override
  String get deleteAddressTitle => 'هل تريد حذف هذا العنوان؟';

  @override
  String get deleteAddressBody => 'هذا الإجراء نهائي.';

  @override
  String get editAddress => 'تغيير العنوان';

  @override
  String get newAddress => 'عنوان جديد';

  @override
  String get labelField => 'التسمية (المنزل، المكتب...)';

  @override
  String get streetField => 'عنوان';

  @override
  String get cityField => 'مدينة';

  @override
  String get postcodeField => 'شفرة البريد';

  @override
  String get useMyLocation => 'استخدم موقعي';

  @override
  String get locating => 'جارٍ تحديد الموقع…';

  @override
  String get removeLocation => 'إزالة الموقع';

  @override
  String locationCaptured(String coords) {
    return 'تم حفظ الموقع: $coords';
  }

  @override
  String get locationServiceDisabled =>
      'فعّل خدمة الموقع في جهازك لاستخدام هذه الميزة.';

  @override
  String get locationPermissionDenied =>
      'تم رفض الوصول إلى الموقع. يمكنك إدخال العنوان يدويًا.';

  @override
  String get locationPermissionDeniedForever =>
      'تم حظر الموقع. اسمح به من إعدادات المتصفح أو الجهاز.';

  @override
  String get locationTimeout => 'تعذر الحصول على الموقع. حاول مرة أخرى.';

  @override
  String get locationUnsupported => 'خدمة الموقع غير متاحة على هذا الجهاز.';

  @override
  String get locationError => 'تعذر الحصول على موقعك.';

  @override
  String get locationMapAttribution => 'الخريطة © OpenStreetMap';

  @override
  String get phoneField => 'هاتف';

  @override
  String get saveAddress => 'يحفظ';

  @override
  String get labelRequired => 'الصياغة مطلوبة';

  @override
  String get streetRequired => 'العنوان مطلوب';

  @override
  String get cityRequired => 'المدينة مطلوبة';

  @override
  String get phoneRequired => 'الهاتف إلزامي';

  @override
  String get settingsTitle => 'إعدادات';

  @override
  String get notificationsSection => 'إشعارات';

  @override
  String get orderUpdates => 'تتبع الطلب';

  @override
  String get orderUpdatesSubtitle => 'تنبيهات لكل تغيير الحالة.';

  @override
  String get offersPromos => 'العروض والحملات الترويجية';

  @override
  String get offersPromosSubtitle => 'الرموز الترويجية وأخبار ParaBloom.';

  @override
  String get applicationSection => 'طلب';

  @override
  String get versionLabel => 'إصدار';

  @override
  String get serverLabel => 'الخادم';

  @override
  String get languageLabel => 'لغة';

  @override
  String get marketLabel => 'يمشي';

  @override
  String get aboutSection => 'عن';

  @override
  String get aboutBody =>
      'صيدلية على الإنترنت: العناية بالوجه والجسم والشعر والنظافة والطفل والمكملات الغذائية. يتم إجراء المشورة والاختيار مع الصيادلة.';

  @override
  String demoLine(String fee, String threshold) {
    return 'محاكاة الدفع · التسليم $fee · متاح من $threshold · السحب المجاني';
  }

  @override
  String get frenchLanguage => 'فرنسي';

  @override
  String get englishLanguage => 'إنجليزي';

  @override
  String get arabicLanguage => 'العربية';

  @override
  String get marketFrance => 'فرنسا (يورو)';

  @override
  String get marketUK => 'المملكة المتحدة (جنيه استرليني)';

  @override
  String get marketTunisia => 'تونس (TND)';

  @override
  String get languageChanged => 'اللغة المحدثة.';

  @override
  String get marketChanged => 'تم تحديث السوق.';

  @override
  String get ordersTitle => 'أوامري';

  @override
  String get noOrdersTitle => 'لا توجد أوامر في الوقت الراهن';

  @override
  String get noOrdersBody => 'ستظهر طلباتك وتتبعها هنا.';

  @override
  String orderArticles(int count) {
    return '$count شرط';
  }

  @override
  String orderedOn(String date) {
    return 'أمر على $date';
  }

  @override
  String get trackingTitle => 'تتبع الطلب';

  @override
  String get refresh => 'ينعش';

  @override
  String get orderNotFound => 'لم يتم العثور على الطلب.';

  @override
  String updateFailed(String error) {
    return 'غير قادر على التحديث: $error';
  }

  @override
  String get orderDeliveredTitle => 'تم تسليم الطلب';

  @override
  String get orderDeliveredBody => 'شكرا لثقتكم. نراكم قريبا على ParaBloom!';

  @override
  String get orderPreparingBody =>
      'نحن نجهز طلبك بعناية. يتم تحديث هذه الصفحة تلقائيا.';

  @override
  String get articlesTitle => 'أغراض';

  @override
  String get deliverySection => 'توصيل';

  @override
  String get pickupAddress => 'جمع الصيدلية\n12 شارع لا سانتي، 75014 باريس';

  @override
  String paymentPrefix(String method) {
    return 'قسط: $method';
  }

  @override
  String get statusReceived => 'تلقى';

  @override
  String get statusPreparing => 'قيد الإعداد';

  @override
  String get statusInDelivery => 'في التسليم';

  @override
  String get statusDelivered => 'كسوة';

  @override
  String notificationOrder(String reference, String status) {
    return 'طلب $reference · $status';
  }

  @override
  String get noNotificationsTitle => 'لا الإخطارات';

  @override
  String get noNotificationsBody => 'سيتم إعلامك بتتبع طلباتك هنا.';

  @override
  String get notificationsTitle => 'إشعارات';

  @override
  String priceIncVat(String rate) {
    return 'السعر شامل ضريبة القيمة المضافة · ضريبة القيمة المضافة $rate %';
  }

  @override
  String get loginCheckout => 'يرجى تسجيل الدخول لإتمام طلبك.';

  @override
  String get wishlistGuestTitle => 'قائمة مفضلاتك في انتظارك';

  @override
  String get wishlistGuestBody =>
      'سجّل الدخول للعثور على المنتجات التي حفظتها.';

  @override
  String get noFavouritesTitle => 'لا توجد مفضلات بعد';

  @override
  String get noFavouritesBody => 'اضغط على القلب في أي منتج لتجده هنا.';

  @override
  String get versionValue => '1.0.0 (تجريبي)';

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
