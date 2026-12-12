# ParaBloom status report

Date: 2026-12-04
Scope: Phase B CHUNK 1-4, status-only audit of the repository on disk.
Rule applied: no application code, tests, assets or configuration were changed. This report is the only new file.

## 1. Repository state

- Branch: `master`; starting `git status --short` was empty and `git ls-files --others --exclude-standard` returned nothing.
- HEAD: `9accc4e feat: add admin operations, hardening and B8 UX polish`.
- Chunk mapping: `cc2d32a` CHUNK 1 (media/catalogue foundation), `5fc0d9d` CHUNK 2 (market, home, search, product), `f27a514` CHUNK 3 (cart, checkout, retention, backend quality), `9accc4e` CHUNK 4 (admin operations, hardening, B8 UX).
- Supporting Phase B commits: `36822ee` spec, `9946de2` audit, plus the baseline and legacy-prototype cleanup commits below them.
- After writing this report, the only new path is `docs/STATUS.md`; no tracked file is modified.
- Legend: `DONE AND VERIFIED` = present and exercised by a command, test or API check here or in recorded live evidence; `DONE BUT NOT VERIFIED` = complete in code/data but visual, device, container, e-mail or browser execution was not possible; `PARTIAL` = implemented with a concrete gap; `NOT DONE` = absent.

## 2. Verification actually run

- Backend: `.\mvnw.cmd clean test` -> `Tests run: 55, Failures: 0, Errors: 0, Skipped: 0`, `BUILD SUCCESS`, `27.655 s`, exit `0`.
- Frontend analysis: `flutter analyze` -> `No issues found! (ran in 8.2s)`, exit `0`.
- Frontend tests: `flutter test` -> `+24: All tests passed!`, exit `0`; 19 unit tests and 5 widget tests.
- Frontend web build: `flutter build web` -> `Built build\web`, exit `0`; only non-blocking Wasm dry-run findings from `flutter_secure_storage_web` and icon tree-shaking notes.
- Not executable in this environment: Docker/Compose, MailHog, `psql`, browser automation, Android/iOS devices, remote GitHub Actions. Those items are labelled unverified below.
- Documentation drift found: `README.md` and `docs/ACCEPTANCE.md` say 25 Flutter tests, but the current suite and command output are 24; `README.md` also says migrations `V1-V7` in one structure block while `V8` exists.

## 3. Specification status, B1-B8

### B1. Market and language

Status: `PARTIAL`

- `MARKET=FR|UK|TN`, EUR/GBP/TND, French/English/Arabic locales, VAT-inclusive prices and VAT extraction are implemented and covered by Flutter tests. Proof: `frontend/lib/core/market/market_config.dart`, `frontend/lib/providers/market_provider.dart`, `frontend/test/widget_test.dart`.
- Real `gen-l10n` localisation exists with three ARB files and generated delegates. Proof: `frontend/lib/l10n/app_fr.arb`, `app_en.arb`, `app_ar.arb`, `frontend/lib/main.dart`.
- Arabic uses an RTL locale; automatic text tests pass, but the rendered RTL layout was not visually inspected here.
- `PARTIAL`: some user-visible fallback errors remain hard-coded in French instead of ARB strings. Proof: `frontend/lib/core/api/api_client.dart` lines 59, 83, 143, 148, 186-196 and `frontend/lib/providers/auth_provider.dart` line 194. No French literal was found under `frontend/lib/features/`.
- The old money helper is replaced by market-aware `intl` formatting and tested for FR, UK and TN. Proof: `frontend/lib/core/market/market_config.dart`, tests for comma/euro, pounds and three-decimal `DT`.

### B2. Photos and media

Status: `DONE BUT NOT VERIFIED`

- Seed/assets: 60 products (10 retained from `V2` plus 50 inserted by `V4`), 12 fictional brands, 7 categories, 120 variants, 195 gallery images, 5 banners, and 219 SVG + 219 PNG + 219 WebP files. Proof: `backend/src/main/resources/db/migration/V4__seed_fictional_catalogue.sql`, `backend/media/`, `tools/generate_assets.py`, `docs/ATTRIBUTIONS.md`.
- Backend media serving and media API are tested: `MediaApiIntegrationTest` has 3 passing tests; assets are licensed as original/generated in `docs/ATTRIBUTIONS.md`.
- Admin product/banner multipart upload, type/size validation and thumbnail generation are implemented. Proof: `backend/src/main/java/com/parabloom/backend/controller/AdminMediaController.java`, `backend/src/main/resources/static/admin/`. No live upload was exercised in this audit.
- Flutter uses `cached_network_image`, shimmer skeletons, Hero transitions, pinch-to-zoom, page indicators and error placeholders. Proof: `frontend/lib/core/widgets/common.dart`, `frontend/lib/features/product/product_screen.dart`, `frontend/lib/features/home/home_screen.dart`.
- Not verified: visual appearance of every product image on every screen and actual image replacement through the admin UI.

### B3. Retailer home screen

Status: `PARTIAL`

- Top bar, rotating banners, category tiles, flash-sale countdown, best-sellers, new arrivals, brand carousel, recommendations, recently viewed, trust strip, newsletter, footer and pull-to-refresh are present. Proof: `frontend/lib/features/home/home_screen.dart`; `RefreshIndicator` is also used in 11 screens.
- Home widget test passes: `home renders the retailer sections`.
- `PARTIAL`: footer links display the `comingSoon` snackbar instead of navigating to real pages. Proof: `frontend/lib/features/home/home_screen.dart` lines 979-1004.
- Visual rotation, countdown and tap-through were not inspected in a browser.

### B4. Search and catalogue

Status: `DONE BUT NOT VERIFIED`

- Suggestions, recent searches, no-results suggestions, server-side pagination/infinite scroll, active filter chips and counts, sort, grid/list toggle, brand/category pages, in-stock and on-sale filters are implemented. Proof: `frontend/lib/features/search/search_screen.dart`, `frontend/lib/features/catalogue/catalogue_screen.dart`, `frontend/lib/features/catalogue/brand_page.dart`, `frontend/lib/features/catalogue/category_page.dart`, `frontend/lib/providers/catalogue_provider.dart`.
- Search backend is tested: `SearchIntegrationTest` has 7 passing tests; catalogue backend is covered by 4 passing tests. Proof: `backend/src/test/java/com/parabloom/backend/controller/SearchIntegrationTest.java`, `CatalogueIntegrationTest.java`.
- Known limitation: search is accent-sensitive (`serum` does not match `Sérum`); use `Sérum` or an unaccented term.
- Not verified: rendered UI behaviour, scrolling and filter-chip interaction in Chrome.

### B5. Product page

Status: `PARTIAL`

- Gallery, brand link, rating distribution, VAT/delivery/low-stock blocks, description/usage/INCI/precautions accordions, supplement disclaimer, pharmacist advice, verified reviews with sorting/helpful votes/form, cross-sell, bundle, share, wishlist and sticky basket are implemented. Proof: `frontend/lib/features/product/product_screen.dart`; widget test `product page switches variants and shows the B5 blocks`.
- `PARTIAL`: selecting a variant changes price and stock and advances the existing gallery, but it does not load a distinct per-variant image set. Proof: `frontend/lib/features/product/product_screen.dart` lines 151-160.
- Medical-claim wording and exact visual rendering were not reviewed by a pharmacist or in a browser.

### B6. Cart, checkout, account and retention

Status: `DONE BUT NOT VERIFIED`

- Cart retention features are implemented and tested: free-delivery progress, save for later, promo, upsell, stock caps and price/stock warnings. Proof: `frontend/lib/features/cart/cart_screen.dart`, `frontend/lib/providers/cart_provider.dart`, 12 passing cart tests in `frontend/test/widget_test.dart`.
- Checkout remains exactly three steps (`Réception`, `Paiement`, `Résumé`) with standard/express/pickup delivery, pickup points and opening hours, order notes and simulated payment. Proof: `frontend/lib/features/checkout/checkout_screen.dart` (`_step = 0..2`).
- Orders, status history, timeline, invoice PDF, cancellation with stock restore, one-tap reorder, essentials, loyalty points/tiers/redemption, onboarding, forgot-password token flow, notifications and GDPR export/deletion are implemented. Proof: `frontend/lib/features/orders/`, `frontend/lib/features/loyalty/`, `frontend/lib/features/onboarding/`, `frontend/lib/features/profile/settings_screen.dart`, `backend/src/test/java/com/parabloom/backend/controller/RetentionIntegrationTest.java` (5 passing tests), `OrderIntegrationTest.java` (9 passing tests).
- Historical live evidence in `docs/ACCEPTANCE.md` records a created order, PDF invoice, admin status update, timeline, reorder and GDPR deletion; those live checks were not re-run in this audit.
- Not verified here: MailHog delivery, rendered pickup/checkout flow, local device notifications and e-mail templates.

### B7. Backend and admin quality

Status: `DONE BUT NOT VERIFIED`

- Admin dashboard, product/brand/category/banner/promo management, order status/notes, CSV export, stock audit and the static purple admin panel exist. Proof: `backend/src/main/resources/static/admin/` (3 files), `backend/src/main/java/com/parabloom/backend/controller/Admin*Controller.java`, `AdminIntegrationTest` (6 passing tests).
- Pagination, cache headers/ETag, login/register rate limiting, password rules, security headers, structured logging, Actuator health, springdoc/OpenAPI, global French errors and stock audit are implemented. Proof: `backend/src/main/java/com/parabloom/backend/config/SecurityConfig.java`, `config/SecurityHeadersFilter.java`, `config/RequestLoggingFilter.java`, `security/RateLimitFilter.java`, `docs/ACCEPTANCE.md`.
- Input sanitisation is present through Bean Validation and admin JS escaping, but no dedicated penetration/security audit was run; treat that sub-item as `PARTIAL`.
- Dockerfile, root Compose stack, database Compose, `.env.example` and GitHub Actions CI exist. Proof: `backend/Dockerfile`, `docker-compose.yml`, `database/docker-compose.yml`, `.env.example`, `.github/workflows/ci.yml`.
- Not verified: Docker image build, Compose startup, MailHog, CI execution and a browser pass over the admin panel.

### B8. UX polish

Status: `DONE BUT NOT VERIFIED`

- Page transitions, add-to-cart feedback, badge animation, haptics, empty/error/offline states with retry, semantics labels, text-scaling clamp, 44 px minimum targets, safe areas, `NavigationRail`, multi-column grids and max content width are implemented. Proof: `frontend/lib/core/theme/app_theme.dart`, `frontend/lib/core/widgets/main_shell.dart`, `frontend/lib/core/widgets/common.dart`, `frontend/lib/main.dart`.
- `flutter analyze` and 5 widget tests pass; no `google_fonts`, `BoxShadow`, gradients or `withOpacity` use was found in `frontend/lib`.
- Not verified: visual smoothness, physical haptics, screen-reader behaviour, tablet/wide-window layout, and an overflow sweep from 320 px to tablet width.

## 4. Original requirements check

- Core 7-screen journey (home, catalogue, product, cart, checkout, orders, profile): `DONE BUT NOT VERIFIED`; all screen files exist under `frontend/lib/features/`, but the rendered journey was not clicked through.
- Exactly 3-step checkout: `DONE AND VERIFIED` for structure and API order creation; `frontend/lib/features/checkout/checkout_screen.dart` uses steps 0, 1 and 2, while the visual step walk remains unverified.
- Order tracking with history/timeline: `DONE BUT NOT VERIFIED`; `frontend/lib/features/orders/order_tracking_screen.dart` and `OrderIntegrationTest` provide code/API proof, no browser pass.
- Profile/account area: `DONE BUT NOT VERIFIED`; `frontend/lib/features/profile/profile_screen.dart` and its sub-screens exist, no browser pass.
- Admin panel: `DONE BUT NOT VERIFIED`; 3 static admin files and 6 admin tests exist, no browser or Compose run.
- Tablet layout: `DONE BUT NOT VERIFIED`; `NavigationRail`, grids and `CenteredBox` exist, no tablet/wide-window execution.
- Localisation: `PARTIAL`; 489 ARB messages per language, three locales and formatting tests pass, but some API fallback errors are still hard-coded French.

## 5. Inventory

### Frontend

- 15 feature folders, 29 Dart UI files (23 `*_screen.dart` plus pages, a dialog and reorder helpers), 14 `ChangeNotifier` providers, 3 ARB files with 489 messages each, and 4 generated localisation Dart files.
- Feature folders: auth, cart, catalogue, checkout, home, info, loyalty, notifications, onboarding, orders, product, profile, search, splash, wishlist.
- Providers: address, auth, cart, catalogue, history, home, loyalty, market, nav, notifications, orders, pickup, promo, wishlist.
- Shared core: API client, config, theme, widgets, formatters, preferences, consent, notifications and downloads under `frontend/lib/core/`.
- Tests: 24 passing in `frontend/test/widget_test.dart` (19 unit, 5 widget); categories: market/VAT 4, l10n 1, model/media 2, cart 12, widgets 5.

### Backend

- 18 controllers and 82 route mappings. Counts: Product 13, AdminCatalogue 17, Order 7, AdminOrder 6, Address 5, AdminProduct 5, User 5, Auth 4, Wishlist 4, Notification 3, AdminPanel 3, Loyalty 2, Review 2, AdminMedia 2, Dashboard 1, StockAudit 1, PickupPoint 1, Promo 1.
- 17 JPA entities in `backend/src/main/java/com/parabloom/backend/model/`: Address, Banner, Brand, Category, Notification, Order, OrderItem, OrderStatusHistory, PasswordResetToken, PickupPoint, Product, ProductImage, ProductVariant, PromoCode, Review, StockAuditLog, User.
- 17 services, 16 repositories, 5 DTO files, 8 Flyway migrations (`V1`-`V8`), 4 filters (`JwtAuthFilter`, `RateLimitFilter`, `RequestLoggingFilter`, `SecurityHeadersFilter`).
- No `@Scheduled`, `EnableScheduling`, Quartz or cron job was found.
- 9 test classes / 55 tests: OrderPricing 10, Auth 9, Order 9, Search 7, Admin 6, Retention 5, Catalogue 4, Media 3, RateLimit 2.

### Database

- 19 application tables plus `flyway_schema_history`: users, addresses, products, product_variants, product_images, product_needs, brands, categories, banners, reviews, promo_codes, user_wishlist, orders, order_items, order_status_history, notifications, password_reset_tokens, pickup_points, stock_audit_log.
- Flyway owns the schema; Hibernate is `validate`. Migrations: `V1__init.sql` through `V8__admin_operations.sql`.

### Tools, delivery, CI and docs

- `tools/generate_assets.py` (deterministic Python/Pillow asset and V4 seed generator).
- `backend/Dockerfile`, root `docker-compose.yml` (PostgreSQL 17, MailHog, backend), `database/docker-compose.yml`, `.env.example`.
- `database/`: README, ER diagram, init SQL, PowerShell and shell backup/restore scripts.
- `.github/workflows/ci.yml`: backend `mvn clean test` + package/artifact, Flutter `pub get`, analyze, test and release web build.
- `docs/`: `AUDIT.md`, `ACCEPTANCE.md`, `ATTRIBUTIONS.md`, `UPGRADE_SPEC.md`, plus this `STATUS.md`.
- Admin static assets: `backend/src/main/resources/static/admin/index.html`, `admin.css`, `admin.js`.

## 6. Known problems and gaps

- No visual/browser/device verification: the app was built and widget-tested, not clicked through; no Chrome automation, tablet or phone was available.
- Docker/Compose/MailHog/psql and remote CI were unavailable; container builds and e-mail delivery are unverified.
- B1 gap: hard-coded French network/fallback errors in `api_client.dart` and `auth_provider.dart` bypass ARB localisation.
- B3 gap: footer links show `comingSoon` instead of navigating to real content.
- B5 gap: variant selection does not load distinct variant image sets.
- Search is accent-sensitive; `serum` does not match `Sérum`.
- EN/AR translations are machine-derived from FR; native review is still advisable.
- Rate limiting is in-memory per instance, CORS defaults to `*`, and a development JWT secret fallback exists.
- Admin uploads accept JPEG/PNG only; thumbnails are best-effort; no upload test was run in this audit.
- Payments are simulated and no payment provider is integrated.
- Documentation drift: 25 Flutter tests claimed versus 24 actual; README says `V1-V7` while `V8` exists.
- Android/iOS builds were not produced; the web build has optional Wasm dry-run incompatibilities from `flutter_secure_storage_web`.

## 7. Runbook and environment variables

- Backend checks: `cd D:\ParaBloom\backend`; `.\mvnw.cmd clean test`; `.\mvnw.cmd -DskipTests package`.
- Backend run: `$env:ADMIN_EMAIL='admin@parabloom.com'`; `$env:ADMIN_PASSWORD='Admin123!'`; `.\mvnw.cmd spring-boot:run`.
- Frontend: `cd D:\ParaBloom\frontend`; `flutter pub get`; `flutter analyze`; `flutter test`; `flutter build web`; `flutter build web --release`; `flutter run -d chrome`.
- Full stack: `cd D:\ParaBloom`; `copy .env.example .env`; `docker compose up --build`; stop with `docker compose down`, or remove volumes with `docker compose down -v`.
- Application variables: `SERVER_PORT`, `PUBLIC_URL`, `DB_URL`, `DB_USER`, `DB_PASSWORD`, `JWT_SECRET`, `JWT_EXPIRATION_HOURS`, `CORS_ALLOWED_ORIGINS`, `RATE_LIMIT_PER_MINUTE`, `ADMIN_EMAIL`, `ADMIN_PASSWORD`, `MEDIA_DIR`, `MARKET`, `DELIVERY_FEE`, `FREE_DELIVERY_FROM`, `MAIL_ENABLED`, `MAIL_HOST`, `MAIL_PORT`, `MAIL_USERNAME`, `MAIL_PASSWORD`, `MAIL_FROM`, `MAIL_HEALTH_ENABLED`.
- Compose-only variables: `POSTGRES_DB`, `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_PORT`, `MAIL_UI_PORT`.
- Local PostgreSQL default: `parabloom_db` at `localhost:5432`, user `postgres`, password `parabloom` (dummy value, override it); Compose defaults to `parabloom`/`parabloom`.
- Admin e-mail: `admin@parabloom.com`; password is whatever `ADMIN_PASSWORD` is exported. Local documentation and scripts use the dummy value `Admin123!`.
- Customer accounts are not seeded: register one in the app. An account from an earlier live run was `alice1796306652787@example.com` / `Passw0rd!`, but it is not guaranteed on a fresh database.
- Promo codes: `BLOOM10` (-10%) and `PARA20` (-20%). Delivery: `3.00`, free from `50.00` after discount, express `+4.90`, pickup free. Loyalty: BRONZE, SILVER, GOLD.

## 8. Demo data and seed counts

- 60 products, 12 fictional brands, 7 categories, 120 variants, 195 gallery images, 5 promo banners and 120 seeded review rows, according to the Flyway seed.
- 219 generated SVG, 219 PNG and 219 WebP files under `backend/media/`, including 195 product images, 7 category images, 12 brand wordmarks and 5 banners.
- Order references use `PB-<year><id>`; invoice PDF, CSV export and MailHog e-mail templates are implemented.

## 9. Ten recommended next steps for a school demo

1. Start the full stack with Docker and MailHog, or document the exact local PostgreSQL/MailHog alternative, then verify admin login and one real e-mail delivery.
2. Click through all seven core screens in Chrome and capture screenshots for the report or presentation.
3. Replace the home footer `comingSoon` actions with the existing FAQ, legal, privacy, contact and shipping pages.
4. Load distinct image sets when a product variant changes, and demonstrate the gallery plus pinch-to-zoom.
5. Add accent-insensitive search normalisation so `serum`, `Serum` and `Sérum` return the same results.
6. Have a French/English/Arabic speaker review the ARB values and inspect the Arabic RTL layout manually.
7. Test 320 px, 360 px, 768 px and 1024 px widths, plus tablet `NavigationRail` and large text scaling.
8. Exercise one admin product/banner upload, verify the thumbnail and replace one generated asset.
9. Reconcile the README/ACCEPTANCE test counts and migration range, then refresh the acceptance evidence after the final run.
10. For a production-like demo, set a strong `JWT_SECRET`, restrict CORS, use MailHog or SMTP deliberately, and move rate limiting to a shared store if multiple instances are used.

## 10. Bottom line

- The codebase is substantial and the automated baseline is healthy: 55/55 backend tests pass, 24/24 Flutter tests pass, `flutter analyze` is clean, and the web build succeeds.
- The strongest verified areas are the backend API, pricing/VAT/promo logic, security rules, localisation formatting and the Flutter model/cart tests.
- The main remaining risks are verification gaps, not missing major features: no browser click-through, no Docker/MailHog/CI execution, no device/tablet pass, plus the B1 hard-coded fallback errors, B3 footer shortcuts and B5 variant-image limitation.
- Overall Phase B verdict: implementation is largely complete, but the demonstration should be treated as `DONE BUT NOT VERIFIED` end to end until the browser, Docker and MailHog checks are run.

STATUS REPORT COMPLETE
