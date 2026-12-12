import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:parabloom/core/api/api_client.dart';
import 'package:parabloom/core/config/app_config.dart';
import 'package:parabloom/core/l10n/runtime_l10n.dart';
import 'package:parabloom/core/location/location_service.dart';
import 'package:parabloom/core/market/market_config.dart';
import 'package:parabloom/core/theme/app_theme.dart';
import 'package:parabloom/core/widgets/common.dart';
import 'package:parabloom/core/widgets/product_card.dart';
import 'package:parabloom/features/catalogue/catalogue_screen.dart';
import 'package:parabloom/features/home/home_screen.dart';
import 'package:parabloom/features/onboarding/onboarding_screen.dart';
import 'package:parabloom/features/product/product_screen.dart';
import 'package:parabloom/features/profile/address_form_dialog.dart';
import 'package:parabloom/features/splash/splash_screen.dart';
import 'package:parabloom/l10n/app_localizations.dart';
import 'package:parabloom/models/product.dart';
import 'package:parabloom/providers/address_provider.dart';
import 'package:parabloom/providers/auth_provider.dart';
import 'package:parabloom/providers/cart_provider.dart';
import 'package:parabloom/providers/catalogue_provider.dart';
import 'package:parabloom/providers/history_provider.dart';
import 'package:parabloom/providers/home_provider.dart';
import 'package:parabloom/providers/market_provider.dart';
import 'package:parabloom/providers/nav_provider.dart';
import 'package:parabloom/providers/orders_provider.dart';
import 'package:parabloom/providers/wishlist_provider.dart';
import 'package:provider/provider.dart';

Product _product({
  int id = 1,
  double price = 24.90,
  double? oldPrice,
  String name = 'Crème hydratante visage 24 h',
  String category = 'Visage',
  int stock = 10,
  List<ProductVariant> variants = const [],
}) {
  return Product(
    id: id,
    name: name,
    brand: 'Auréliane',
    category: category,
    price: price,
    oldPrice: oldPrice,
    rating: 4.6,
    reviewCount: 12,
    stock: stock,
    inStock: stock > 0,
    variants: variants,
  );
}

Map<String, dynamic> _photo(int id, String url, {int? variantId}) {
  return {
    'id': id,
    'url': url,
    'alt': 'Photo $id',
    'position': id,
    'kind': 'gallery',
    'variantId': variantId,
  };
}

Map<String, dynamic> _productJson({
  int id = 1,
  double price = 24.90,
  bool withVariants = false,
  bool withImages = false,
  bool withVariantImages = false,
}) {
  return {
    'id': id,
    'name': 'Crème hydratante visage 24 h',
    'brand': 'Auréliane',
    'category': 'Visage',
    'price': price,
    'oldPrice': null,
    'rating': 4.6,
    'reviewCount': 12,
    'stock': 10,
    'inStock': true,
    'description': 'Une crème hydratante test.',
    'ingredients': 'Aqua, Glycerin.',
    'usageAdvice': 'Appliquer matin et soir.',
    'precautions': 'Usage externe.',
    'vatRate': 20.0,
    'loyaltyPoints': 12,
    'images': withImages
        ? [
            _photo(1, '/media/product-1.webp'),
            _photo(2, '/media/product-2.webp'),
          ]
        : <Map<String, dynamic>>[],
    'variants': withVariants
        ? [
            {
              'id': 10,
              'label': '50 ml',
              'price': 24.90,
              'oldPrice': null,
              'stock': 10,
              'inStock': true,
              'sku': 'CREME-50',
              'images': withVariantImages
                  ? [_photo(3, '/media/variant-50.webp', variantId: 10)]
                  : <Map<String, dynamic>>[],
            },
            {
              'id': 11,
              'label': '100 ml',
              'price': 39.90,
              'oldPrice': null,
              'stock': 2,
              'inStock': true,
              'sku': 'CREME-100',
              'images': withVariantImages
                  ? [_photo(4, '/media/variant-100.webp', variantId: 11)]
                  : <Map<String, dynamic>>[],
            },
          ]
        : <Map<String, dynamic>>[],
  };
}

List<String?> _galleryUrls(WidgetTester tester) {
  return tester
      .widgetList<ProductImage>(find.byType(ProductImage))
      .map((image) => image.url)
      .toList();
}

Map<String, dynamic> _page(List<Map<String, dynamic>> content) {
  return {
    'content': content,
    'page': 0,
    'size': 12,
    'totalElements': content.length,
    'totalPages': content.isEmpty ? 0 : 1,
    'hasNext': false,
    'first': true,
    'last': true,
  };
}

http.Response _json(Object? body) {
  return http.Response(
    jsonEncode(body),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

/// Minimal fake backend covering the endpoints used by the tested screens.
ApiClient _fakeApi({
  bool productWithVariants = false,
  bool productWithVariantImages = false,
}) {
  return ApiClient(
    httpClient: MockClient((request) async {
      final path = request.url.path;
      final query = request.url.queryParameters;

      if (path == '/api/products/page') {
        if (query['onSale'] == 'true' || query['sort'] == 'newest') {
          return _json(_page([]));
        }
        return _json(_page([_productJson()]));
      }
      if (path == '/api/products/1') {
        return _json(_productJson(
          withVariants: productWithVariants,
          withImages: true,
          withVariantImages: productWithVariantImages,
        ));
      }
      if (path == '/api/products/1/reviews') {
        return _json([
          {
            'id': 5,
            'productId': 1,
            'authorName': 'Camille',
            'stars': 5,
            'content': 'Très agréable à utiliser.',
            'verified': true,
            'helpfulCount': 4,
            'createdAt': '2026-11-20T10:00:00Z',
          },
        ]);
      }
      if (path == '/api/products/1/related') {
        return _json([]);
      }
      if (path == '/api/products/facets') {
        return _json({'categories': {}, 'brands': {}, 'needs': {}});
      }
      if (path == '/api/categories') {
        return _json([
          {'id': 1, 'name': 'Visage', 'slug': 'visage'},
        ]);
      }
      if (path == '/api/brands' || path == '/api/brands/detailed') {
        return _json([]);
      }
      if (path == '/api/banners') {
        return _json([]);
      }
      return _json([]);
    }),
  );
}

Widget _app(ApiClient api, {required Widget home, Market? market}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(
        create: (_) => MarketProvider(market: market ?? Market.fr),
      ),
      ChangeNotifierProvider(create: (_) => AuthProvider(api)),
      ChangeNotifierProvider(create: (_) => AddressProvider(api)),
      ChangeNotifierProvider(create: (_) => CatalogueProvider(api)),
      ChangeNotifierProvider(create: (_) => HomeProvider(api)),
      ChangeNotifierProvider(create: (_) => HistoryProvider()),
      ChangeNotifierProvider(create: (_) => CartProvider()),
      ChangeNotifierProvider(create: (_) => WishlistProvider(api)),
      ChangeNotifierProvider(create: (_) => OrdersProvider(api)),
      ChangeNotifierProvider(create: (_) => NavProvider()),
    ],
    child: Consumer<MarketProvider>(
      builder: (context, market, _) => MaterialApp(
        theme: AppTheme.light,
        locale: market.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: home,
      ),
    ),
  );
}

/// Location service double: never touches a platform channel.
class _FakeLocationService extends LocationService {
  const _FakeLocationService(this.result);

  final LocationResult result;

  @override
  Future<LocationResult> locate() async => result;
}

Widget _addressFormHost(LocationService service, {bool autoLocate = false}) {
  return _app(
    _fakeApi(),
    home: Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: ElevatedButton(
            onPressed: () => showAddressEditor(
              context,
              locationService: service,
              autoLocate: autoLocate,
            ),
            child: const Text('open-address-form'),
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('MarketConfig', () {
    test('formats French prices with a comma and the euro sign', () {
      final config = MarketConfig(Market.fr);
      expect(config.money(24.9), '24,90 €');
      expect(config.money(3), '3,00 €');
      expect(config.money(0), '0,00 €');
    });

    test('converts to pounds for the UK market', () {
      final config = MarketConfig(Market.uk);
      expect(config.money(24.9), '£21.41');
      expect(config.money(100), '£86.00');
      expect(config.locale.languageCode, 'en');
      expect(config.market.freeDeliveryThreshold, 30);
    });

    test('uses three decimals and the DT symbol for Tunisia', () {
      final config = MarketConfig(Market.tn);
      expect(config.money(24.9), '83,415 DT');
      expect(config.locale.languageCode, 'fr');
      expect(config.market.freeDeliveryThreshold, 150);
    });

    test('computes the VAT contained in a VAT-inclusive amount', () {
      final config = MarketConfig(Market.fr);
      expect(config.vatAmount(24.9), '4,15 €');
      expect(config.market.vatRate, 20);
    });
  });

  group('localisations', () {
    test('ships French, English and Arabic translations', () async {
      final fr = await AppLocalizations.delegate.load(const Locale('fr'));
      final en = await AppLocalizations.delegate.load(const Locale('en'));
      final ar = await AppLocalizations.delegate.load(const Locale('ar'));

      expect(fr.addToCart, 'Ajouter au panier');
      expect(en.addToCart, 'Add to cart');
      expect(ar.addToCart, isNot(fr.addToCart));
      expect(ar.addToCart, isNot(en.addToCart));
      expect(AppLocalizations.supportedLocales, hasLength(3));
    });

    test('ARB files share the same message keys', () {
      Set<String> keys(String file) {
        final json =
            jsonDecode(File('lib/l10n/$file').readAsStringSync())
                as Map<String, dynamic>;
        return json.keys.where((key) => !key.startsWith('@')).toSet();
      }

      final french = keys('app_fr.arb');
      expect(keys('app_en.arb'), french);
      expect(keys('app_ar.arb'), french);
    });

    test('provider and API fallbacks follow the selected locale', () {
      addTearDown(() => RuntimeL10n.locale = const Locale('fr'));

      RuntimeL10n.locale = const Locale('en');
      expect(RuntimeL10n.current.apiTimeout, contains('server'));
      expect(RuntimeL10n.current.promoEnterCode, contains('promo'));

      RuntimeL10n.locale = const Locale('fr');
      expect(RuntimeL10n.current.apiTimeout, contains('serveur'));
      expect(RuntimeL10n.current.promoEnterCode, contains('code promo'));
    });
  });

  group('Product.fromJson', () {
    test('maps media, variants and catalogue metadata', () {
      final product = Product.fromJson({
        'id': 3,
        'name': 'Sérum',
        'brand': 'Luméa Skin',
        'category': 'Visage',
        'price': 19.9,
        'oldPrice': 24.9,
        'discountPercent': 20,
        'rating': 4.5,
        'reviewCount': 8,
        'stock': 4,
        'inStock': true,
        'description': 'Test',
        'ingredients': 'Aqua, Glycerin.',
        'imageUrl': '/media/products/serum/view-1.webp',
        'images': [
          {
            'id': 1,
            'url': '/media/products/serum/view-1.webp',
            'alt': 'Sérum',
            'position': 0,
            'kind': 'front',
          },
        ],
        'variants': [
          {
            'id': 7,
            'label': '50 ml',
            'price': 19.9,
            'oldPrice': 24.9,
            'discountPercent': 20,
            'stock': 4,
            'inStock': true,
            'sku': 'SERUM-50',
          },
        ],
        'vatRate': 20.0,
        'needs': ['Hydratation'],
      });

      expect(product.id, 3);
      expect(product.onSale, isTrue);
      expect(product.discountPercent, 20);
      expect(product.needs, ['Hydratation']);
      expect(product.primaryImageUrl, '/media/products/serum/view-1.webp');
      expect(product.images, hasLength(1));
      expect(product.variants.single.price, 19.9);
      expect(product.findVariant('50 ml')?.id, 7);
      expect(product.vatRate, 20.0);
    });
  });

  group('AppConfig.mediaUrl', () {
    test('prefixes backend-relative media paths', () {
      expect(
        AppConfig.mediaUrl('/media/products/test.webp'),
        '${AppConfig.mediaBaseUrl}/media/products/test.webp',
      );
      expect(
        AppConfig.mediaUrl('https://example.com/photo.webp'),
        'https://example.com/photo.webp',
      );
    });
  });

  group('CartProvider', () {
    test('merges identical products and sizes', () {
      final cart = CartProvider();
      cart.add(_product(), '50 ml', quantity: 2);
      cart.add(_product(), '50 ml');

      expect(cart.items, hasLength(1));
      expect(cart.itemCount, 3);
      expect(cart.subtotal, 74.70);
    });

    test('uses the selected variant price for the line total', () {
      final cart = CartProvider();
      cart.add(
        _product(),
        '100 ml',
        quantity: 2,
        variantId: 9,
        unitPrice: 39.90,
      );

      expect(cart.items.single.variantId, 9);
      expect(cart.subtotal, 79.80);
    });

    test('applies the promo before the free delivery threshold', () {
      final cart = CartProvider();
      cart.add(_product(), '50 ml', quantity: 2);

      expect(cart.discount(10), 4.98);
      expect(cart.delivery(pickup: false, promoPercent: 10), 3.00);
      expect(cart.total(pickup: false, promoPercent: 10), 47.82);
    });

    test('is free above 50 € after discount and always free on pickup', () {
      final cart = CartProvider();
      cart.add(_product(price: 60), '50 ml');

      expect(cart.delivery(pickup: false), 0);
      expect(cart.total(pickup: false), 60);
      expect(cart.delivery(pickup: true), 0);

      cart.add(_product(id: 2, price: 10), '100 ml');
      expect(cart.discount(20), 14);
      expect(cart.delivery(pickup: false, promoPercent: 20), 0);
    });

    test('accepts the market threshold in catalogue euros', () {
      final cart = CartProvider()..freeDeliveryFrom = 34.88;
      cart.add(_product(price: 30), '50 ml');
      expect(cart.delivery(pickup: false), 3.00);

      cart.add(_product(id: 2, price: 10), '50 ml');
      expect(cart.delivery(pickup: false), 0);
    });

    test('never exceeds the available stock', () {
      final cart = CartProvider();
      cart.add(_product(stock: 3), '50 ml', quantity: 5);

      expect(cart.items.single.quantity, 3);
      expect(cart.maxQuantity(cart.items.single), 3);
      expect(cart.isAtMax(cart.items.single), isTrue);

      cart.increment(cart.items.single);
      expect(cart.items.single.quantity, 3);

      cart.add(_product(stock: 3), '50 ml', quantity: 2);
      expect(cart.items.single.quantity, 3);
    });

    test('refuses a product that is out of stock', () {
      final cart = CartProvider();
      cart.add(_product(stock: 0), '50 ml');

      expect(cart.items, isEmpty);
      expect(cart.itemCount, 0);
    });

    test('caps quantities using the selected variant stock', () {
      final cart = CartProvider();
      final product = _product(
        stock: 10,
        variants: const [
          ProductVariant(
            id: 11,
            label: '100 ml',
            price: 39.90,
            stock: 2,
            inStock: true,
          ),
        ],
      );
      cart.add(product, '100 ml', variantId: 11, unitPrice: 39.90, quantity: 4);

      expect(cart.items.single.quantity, 2);
      expect(cart.availableStock(cart.items.single), 2);
    });

    test('moves a line to save-for-later and back', () {
      final cart = CartProvider();
      cart.add(_product(), '50 ml', quantity: 2);

      final item = cart.items.single;
      cart.saveForLater(item);

      expect(cart.items, isEmpty);
      expect(cart.savedItems, hasLength(1));
      expect(cart.savedCount, 1);
      expect(cart.subtotal, 0);

      cart.moveToCart(cart.savedItems.single);
      expect(cart.savedItems, isEmpty);
      expect(cart.items.single.quantity, 2);
      expect(cart.subtotal, 49.80);
    });

    test('restores a saved line within the current stock limit', () {
      final cart = CartProvider();
      cart.add(_product(stock: 5), '50 ml', quantity: 5);
      cart.saveForLater(cart.items.single);

      final item = cart.savedItems.single;
      cart.applyLatestProduct(item, _product(stock: 2));
      expect(item.quantity, 2);

      cart.moveToCart(item);
      expect(cart.items.single.quantity, 2);
    });

    test('adds the express fee only when delivery is charged', () {
      final cart = CartProvider();
      cart.add(_product(price: 20), '50 ml');

      expect(cart.delivery(pickup: false, express: true), 7.90);
      expect(cart.total(pickup: false, express: true), 27.90);

      cart.add(_product(id: 2, price: 40), '50 ml');
      expect(cart.delivery(pickup: false), 0);
      expect(cart.delivery(pickup: false, express: true), 0);
      expect(cart.delivery(pickup: true, express: true), 0);
    });

    test('tracks progress towards free delivery after promo', () {
      final cart = CartProvider();
      cart.add(_product(price: 30), '50 ml');

      expect(cart.remainingForFreeDelivery(0), 20.00);
      expect(cart.freeDeliveryProgress(0), closeTo(0.6, 0.001));

      expect(cart.discount(10), 3.00);
      expect(cart.remainingForFreeDelivery(10), 23.00);
      expect(cart.freeDeliveryProgress(10), closeTo(0.54, 0.001));

      cart.add(_product(id: 2, price: 40), '50 ml');
      expect(cart.remainingForFreeDelivery(0), 0);
      expect(cart.freeDeliveryProgress(0), 1);
    });
  });

  testWidgets('onboarding walks through three pages and finishes', (tester) async {
    var done = false;
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _app(
        _fakeApi(),
        home: OnboardingScreen(onDone: () => done = true),
      ),
    );

    expect(find.text('Bienvenue chez ParaBloom'), findsOneWidget);
    expect(find.text('Page 1 sur 3'), findsOneWidget);
    expect(done, isFalse);

    await tester.tap(find.text('Suivant'));
    await tester.pumpAndSettle();
    expect(find.text('Livraison ou retrait'), findsOneWidget);
    expect(find.text('Page 2 sur 3'), findsOneWidget);

    await tester.tap(find.text('Suivant'));
    await tester.pumpAndSettle();
    expect(find.text('Suivez et recommandez'), findsOneWidget);
    expect(find.text("C'est parti"), findsOneWidget);

    await tester.tap(find.text("C'est parti"));
    await tester.pump();
    expect(done, isTrue);
  });

  testWidgets('splash screen shows the brand', (tester) async {
    await tester.pumpWidget(
      _app(_fakeApi(), home: const SplashScreen()),
    );

    expect(find.text('ParaBloom'), findsOneWidget);
    expect(find.text('Votre parapharmacie en ligne'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('product card follows the selected market and language',
      (tester) async {
    await tester.pumpWidget(
      _app(
        _fakeApi(),
        home: const Scaffold(
          body: SizedBox(
            width: 220,
            height: 320,
            child: ProductCard(product: _testProduct),
          ),
        ),
      ),
    );

    expect(find.text('24,90 €'), findsOneWidget);

    final market = tester
        .element(find.byType(ProductCard))
        .read<MarketProvider>();
    market.setMarket(Market.uk);
    await tester.pumpAndSettle();

    expect(find.text('£21.41'), findsOneWidget);
    expect(find.text('24,90 €'), findsNothing);

    market.setLanguage('ar');
    await tester.pumpAndSettle();
    expect(find.text('£21.41'), findsOneWidget);
  });

  testWidgets('home renders the retailer sections', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _app(_fakeApi(), home: const HomeScreen()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Bonjour !'), findsOneWidget);
    expect(find.text('Catégories'), findsOneWidget);
    expect(find.text('Meilleures ventes'), findsOneWidget);
    expect(find.text('Recommandé pour vous'), findsOneWidget);
    expect(find.text('Paiement sécurisé'), findsOneWidget);
    expect(find.text('Restons en contact'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('home footer opens the help pages', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _app(_fakeApi(), home: const HomeScreen()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.dragUntilVisible(
      find.text('Aide'),
      find.byType(CustomScrollView),
      const Offset(0, -400),
    );
    await tester.tap(find.text('Aide'));
    await tester.pumpAndSettle();

    expect(find.text('Questions fréquentes'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('product page switches variants and shows the B5 blocks',
      (tester) async {
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _app(
        _fakeApi(productWithVariants: true),
        home: ProductScreen(product: _product()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('24,90 €'), findsWidgets);
    expect(find.text('50 ml'), findsOneWidget);
    expect(find.text('100 ml'), findsOneWidget);
    expect(find.text('Avis (12)'), findsOneWidget);
    expect(find.text('Utile (4)'), findsOneWidget);
    expect(find.text('Complétez votre routine'), findsNothing);
    expect(find.text('Le conseil de nos pharmaciens'), findsOneWidget);

    await tester.tap(find.text('100 ml'));
    await tester.pump();

    expect(find.text('39,90 €'), findsWidgets);
    expect(find.text('Plus que 2 en stock'), findsOneWidget);

    await tester.tap(find.text('Utile (4)'));
    await tester.pump();

    expect(find.text('Connectez-vous pour voter.'), findsOneWidget);
  });

  testWidgets('product gallery prefers variant images and falls back',
      (tester) async {
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _app(
        _fakeApi(
          productWithVariants: true,
          productWithVariantImages: true,
        ),
        home: ProductScreen(product: _product()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(_galleryUrls(tester), contains('/media/variant-50.webp'));

    await tester.tap(find.text('100 ml'));
    await tester.pump();

    expect(_galleryUrls(tester), contains('/media/variant-100.webp'));

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      _app(
        _fakeApi(productWithVariants: true),
        home: ProductScreen(product: _product()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(_galleryUrls(tester), contains('/media/product-1.webp'));
    expect(_galleryUrls(tester), isNot(contains('/media/variant-50.webp')));

    await tester.tap(find.text('100 ml'));
    await tester.pump();

    expect(_galleryUrls(tester), contains('/media/product-1.webp'));
  });

  group('responsive layout', () {
    const widths = [320.0, 360.0, 768.0, 1024.0];

    Future<void> pumpAt(
      WidgetTester tester,
      Widget home,
      double width,
      String language,
    ) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_app(_fakeApi(), home: home));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      if (language != 'fr') {
        final market = tester
            .element(find.byType(Scaffold).first)
            .read<MarketProvider>();
        market.setLanguage(language);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      }

      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }

    for (final width in widths) {
      for (final language in const ['fr', 'ar']) {
        final label = '${width.toInt()} px in $language';

        testWidgets('home has no overflow at $label', (tester) async {
          await pumpAt(tester, const HomeScreen(), width, language);
        });

        testWidgets('catalogue has no overflow at $label', (tester) async {
          await pumpAt(tester, const CatalogueScreen(), width, language);
        });

        testWidgets('product page has no overflow at $label', (tester) async {
          await pumpAt(tester, ProductScreen(product: _product()), width, language);
        });
      }
    }
  });

  group('address geolocation', () {
    testWidgets('captures coordinates from the device location', (tester) async {
      await tester.pumpWidget(
        _addressFormHost(
          const _FakeLocationService(LocationSuccess(48.8566, 2.3522)),
        ),
      );
      await tester.tap(find.text('open-address-form'));
      await tester.pumpAndSettle();

      final button = find.text('Utiliser ma position');
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();

      expect(find.textContaining('48.85660'), findsOneWidget);
      expect(find.textContaining('2.35220'), findsOneWidget);
    });

    testWidgets('locates automatically when opened from checkout', (
      tester,
    ) async {
      await tester.pumpWidget(
        _addressFormHost(
          const _FakeLocationService(LocationSuccess(48.8566, 2.3522)),
          autoLocate: true,
        ),
      );
      await tester.tap(find.text('open-address-form'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Position enregistrée'), findsOneWidget);
    });

    testWidgets('explains a denied location permission', (tester) async {
      await tester.pumpWidget(
        _addressFormHost(
          const _FakeLocationService(
            LocationError(LocationFailure.permissionDenied),
          ),
        ),
      );
      await tester.tap(find.text('open-address-form'));
      await tester.pumpAndSettle();

      final button = find.text('Utiliser ma position');
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();

      expect(
        find.text(
          "Localisation refusée. Vous pouvez saisir l'adresse manuellement.",
        ),
        findsOneWidget,
      );
    });
  });
}

const _testProduct = Product(
  id: 1,
  name: 'Crème hydratante visage 24 h',
  brand: 'Auréliane',
  category: 'Visage',
  price: 24.90,
  rating: 4.6,
  reviewCount: 12,
  stock: 10,
  inStock: true,
);
