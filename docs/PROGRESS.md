# ParaBloom progress

Updated: 2026-12-05

## MUST-HAVE
- [x] 1. Windows PowerShell scripts in /scripts (setup-db, start-backend, start-frontend, check-all, build-apk) - done, not runtime-verified against a live DB/Chrome/Android SDK in this pass.
- [x] 2. Demo data opt-in (DEMO_DATA=true): demo customer, addresses, wishlist, loyalty points, reviews, 4 past orders + status history; single documented admin default. Verified live on PostgreSQL: demo login, 2 addresses, 2 wishlist items, 450 SILVER points, 2 verified reviews, 4 orders (DELIVERED, IN_DELIVERY, PREPARING, CANCELLED) with 4/3/2/2 history rows. Fixed a detached-entity wishlist 500 uncovered by the demo flow. `demo@parabloom.com` / `Demo123!`, disabled by default.
- [x] 3. Home footer real navigation to FAQ/contact/CGV/legal/privacy/shipping-pickup. All eight footer links now open the existing InfoScreen pages (new About page added); widget test opens Help and checks the FAQ title. Flutter suite 25/25, analyze clean.
- [x] 4. Product variants show variant-specific images when present (fallback product gallery); widget test. Added Flyway V9 (`product_images.variant_id`), API nests variant images and keeps them out of the gallery, Flutter prefers variant images. Verified live: product 1 gallery 2 images, 50 ml → view-3, 100 ml → view-4. Backend 57 tests, Flutter 26 tests, analyze clean.
- [x] 5. Search accent/case-insensitive (serum=Sérum=SERUM) for products/brands/suggestions; backend tests. Added `SearchText` folding (NFD, ligatures, whitespace), Flyway V10 `products.search_text` maintained by entity hooks, startup backfill for existing rows, and folded queries for catalogue + autocomplete. Verified live on PostgreSQL: 60 products indexed, `serum`=4, `crème`=11, `aureliane`=5, suggestions `LUMEA`=1 brand/4 products. Backend 62 tests.
- [x] 6. Localisation: remove remaining hard-coded user-visible strings; gen-l10n; test for ARB key parity. Added `RuntimeL10n` (locale-aware strings outside widgets), localized API/network fallbacks, invalid-auth response, promo validation, address postcode label, cart fallback size and loyalty `pts`, plus 12 new ARB keys in FR/EN/AR. Added ARB key-parity and locale-following tests. `flutter gen-l10n`, analyze clean, Flutter 28 tests.
- [x] 7. Security/config cleanup: remove real password/token/personal path from config/docs/scripts; JWT dummy dev fallback with warning; docs/SECURITY.md. Replaced the real-looking DB password with dummy `parabloom` in config/docs/scripts/AGENTS, confirmed no tracked personal path or token, made `JwtService` log a startup warning while the documented dev JWT fallback is used, and added `docs/SECURITY.md` (inventory, local setup, production checklist, verification limits). Backend 62 tests pass.

## SHOULD-HAVE
- [x] 8. Quality sweep: widget tests at 320/360/768/1024 in fr/ar, no overflow; fix overflows; no hard-coded colors outside palette. Added 24 responsive tests (home, catalogue, product page × 4 widths × fr/ar) and fixed four real overflows: `InfoPill` labels, the home app-bar title, the product purchase bar (now stacks under 340 px) and the review footer. Moved every remaining hex literal into `AppColors` (`border`, `shimmerBase`, `errorSurface`, `onDarkMuted`, `onDarkSubtle`, `darkAccent`, tier colors); only `app_theme.dart` contains `Color(0x...)`. Flutter 52 tests, analyze clean. Device/tablet rendering not verified.
- [x] 9. Checkout geolocation "Utiliser ma position" (geolocator, permission/errors), store lat/lng (new migration), optional map without API key; document simulation. Added `geolocator` 14, `LocationService` with explicit service/permission/timeout failures, a "Utiliser ma position" button in the checkout delivery step and the address form (auto-locate when opened from checkout), coordinate display/removal and a keyless OpenStreetMap tile preview with attribution. New `V11__address_coordinates.sql`, API `latitude`/`longitude` fields with range validation, `Permissions-Policy geolocation=(self)`, FR/EN/AR messages and 3 fake-service widget tests. `docs/GEOLOCATION.md` documents the flow and simulation. Backend 65 tests, Flutter 55 tests, analyze clean; live PostgreSQL verified `V11`, stored coordinates, 400 on out-of-range and optional coordinates. Real browser/device location not verified.
- [ ] 10. Android: flutter doctor/build apk; fix project-side issues (minSdk, permissions, name/icon/splash); docs/ANDROID.md; 10.0.2.2 as config value.

## DOCUMENTATION
- [ ] 11. README step-by-step Windows; fix drift (test count, migrations V1-V9). docs/PRESENTATION.md + docs/CAHIER_COVERAGE.md.
- [ ] 12. Final verification: run check-all, API exercise with DEMO_DATA=true, docs/FINAL_REPORT.md, end with FINAL COMPLETION DONE.

## Notes
- Docker/MailHog/browser/devices may be unverified depending on environment.
- Never edit Flyway V1-V8.
