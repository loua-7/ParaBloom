# Phase B acceptance report

Date: 2026-12-04
Scope: CHUNK 4 (spec B7 and B8), with regression checks for B1-B6.
Environment: Windows, Java 21 runtime building the Java 17 target, Flutter
3.47.7 / Dart 3.13.5, PostgreSQL 17.9 on `localhost:5432`.

Legend: **PASS** = executed and observed, **PARTIAL** = code/tests/build verified
but the visual or end-to-end path could not be exercised here, **NOT VERIFIED** =
could not be executed in this environment.

## Verdict against `docs/UPGRADE_SPEC.md`

| Acceptance criterion | Verdict | Evidence |
|---|---|---|
| Clean build and all tests pass for backend and frontend; `flutter analyze` has no errors | **PASS** | `mvnw.cmd clean test`: 55 tests, 0 failures. `mvnw.cmd -DskipTests package`: jar built (71.9 MB). `flutter analyze`: no issues. `flutter test`: 25 tests passed. `flutter build web --release`: built `build/web`. |
| App runs in Chrome against the real backend with the seeded catalogue | **PARTIAL** | Backend was started against PostgreSQL 17 and served 60 products, 12 brands, 5 banners and the admin panel. The web release build exists. No browser automation or manual click-through was possible in this environment, so the rendered Chrome UI itself was not exercised. |
| Every product shows real-looking images everywhere, with working gallery, skeletons and placeholders | **PARTIAL** | Product detail returned multiple WebP gallery images, `/media/products/.../view-1.webp` returned 200, and the Flutter code uses `cached_network_image`, shimmer skeletons, Hero transitions and error placeholders. A visual pass over every screen was not possible without a browser/device. |
| Switching language and market changes texts, currency, VAT and formatting | **PASS** | Automated Flutter tests cover FR/EN/AR translations, GBP conversion, TND with three decimals and VAT extraction; `flutter analyze` and `flutter test` pass. Manual visual confirmation of the language picker was not performed. |
| End-to-end flow: onboarding, register, search, filter, variants, cart, promo, 3-step checkout, confirmation, invoice, e-mail, admin status, timeline, reorder | **PARTIAL** | API and automated parts pass (see below). The MailHog e-mail step is **NOT VERIFIED** because MailHog/Docker are unavailable here, and the full flow was not clicked through in a browser. |
| Security: no cross-user data, 403 on admin routes, totals cannot be forged, rate limiting works | **PASS** | Live 404 for another customer's order/invoice, 403 for a normal user on `/api/admin/**`, 401 without a JWT, server recomputed a forged `total`, 429 after repeated bad logins, weak password rejected with 400. |
| `docs/AUDIT.md`, `docs/ATTRIBUTIONS.md` and `README.md` exist and are accurate | **PASS** | All three exist; this report was added and `README.md`/`AUDIT.md` were updated for CHUNK 4. |

## End-to-end evidence

| Step | Result |
|---|---|
| Onboarding (3 screens) | Widget test `onboarding walks through three pages and finishes` passes. |
| Register | Live `POST /api/auth/register` returned 201 with a USER token. |
| Search suggestions | Live `GET /api/suggestions?q=rose` returned 2 products. |
| Filters and pagination | Live `GET /api/products/page?category=Visage&onSale=true&sort=priceAsc` returned 3 items, all Visage and on sale. Catalogue page: 60 products, 5 pages at size 12. |
| Product variants | Live product 7 exposed `30 ml` (39.90) and `50 ml` (61.84); the created order used the variant price. |
| Cart, free-delivery bar, promo | Flutter tests cover free-delivery progress after promo, stock caps and save-for-later. Live promo validation: `BLOOM10` valid at 10 %. |
| 3-step checkout | Checkout code keeps the 3 steps; live `POST /api/orders` created a pickup order with a server-computed total. The UI steps were not walked in a browser. |
| Confirmation and reference | Live order reference `PB-2026004`; total 39.90, VAT 6.65, delivery 0.00. |
| Invoice PDF | Live `GET /api/orders/{id}/invoice` returned 200, 1557 bytes, starting with `%PDF-`. |
| Order e-mail in MailHog | **NOT VERIFIED**. The backend attempted the send and logged `Connection refused` to `localhost:1025`; MailHog is not installed here. MailHog is configured in `docker-compose.yml`. |
| Admin updates status and note | Live `PATCH /api/admin/orders/{id}/status` moved the order to `PREPARING`; `/notes` stored an internal note. |
| Customer sees timeline | Live customer read showed `PREPARING`, step 1, 2 history entries and 2 notifications. |
| Reorder / essentials | Live `GET /api/orders/{id}/reorder` returned the item with available stock; `/api/orders/essentials` returned 1 item. |
| GDPR export and deletion | Live `/api/users/me/export` returned the user, 2 orders, 0 addresses and 4 notifications. A throwaway account was deleted (200) and could no longer log in (401). |

## B7 backend and admin quality

| Requirement | Verdict | Evidence |
|---|---|---|
| Dashboard: sales today/week/month, orders by status, top products, low stock | **PASS** | Live `/api/admin/dashboard` returned sales today 0, week/month 98.64, 3 orders by status, 1 top product and 6 low-stock products. |
| Product / brand / category / banner / promo management | **PASS** | Live CRUD for brands, categories, banners and promo codes (create, update, activate, delete). Product admin endpoints are covered by `AdminIntegrationTest`. |
| Order management with status updates and notes | **PASS** | Live status/note updates; customer-facing responses no longer expose internal admin notes (regression assertion added). |
| CSV export | **PASS** | 570-byte UTF-8 file with BOM `efbbbf`; header `Référence;Date;Client;E-mail;Statut;…;Note interne`. |
| Pagination | **PASS** | Public catalogue and admin products/orders/stock-audit return `content`, `page`, `size`, `totalElements`, `totalPages`, `hasNext`. |
| Cache headers / ETag | **PASS** | `Cache-Control: public, max-age=60, must-revalidate`; ETag present; conditional request returned 304. |
| Rate limiting on login/register | **PASS** | 14 bad logins -> 401 ×7 then 429 ×7; French 429 message. |
| Password rules | **PASS** | `abc` rejected with 400 and a French error; valid 8-72 char letter+digit passwords accepted. |
| Input sanitisation | **PARTIAL** | Bean Validation on requests and HTML escaping in the admin JS. No dedicated penetration/security audit was run. |
| Security headers | **PASS** | `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy`, `Permissions-Policy` on API and admin responses. |
| Structured logging | **PASS** | Access log lines such as `method=GET path=/api/products status=200 duration_us=… remote=…`. |
| Actuator health | **PASS** | `/actuator/health` returned `{"status":"UP"}`. |
| Stock-change audit log | **PASS** | Live audit rows: `ADMIN_ADJUSTMENT` (+1/-1), `ORDER_CANCELLED` (+2), with product id, delta, resulting stock and timestamp. |
| springdoc OpenAPI | **PASS** | `/swagger-ui.html` redirects to 200; `/v3/api-docs` returned 200 (45 KB). |
| Dockerfile, compose (db/backend/MailHog), `.env.example`, CI | **NOT VERIFIED** | Files exist and were reviewed: `backend/Dockerfile`, root `docker-compose.yml`, `.env.example`, `.github/workflows/ci.yml`. Docker CLI is unavailable here, so no image build, Compose start or MailHog delivery was executed. |
| Tests added for pricing/VAT/promo/stock, pagination, filters, auth/admin, widget flows | **PASS** | 55 backend tests across 9 classes; 25 Flutter tests. |

## B8 UX polish

| Requirement | Verdict | Evidence |
|---|---|---|
| Page transitions and subtle animations | **PARTIAL** | `BloomPageTransitionsBuilder`, badge pop and add-to-cart pulse/check implemented; `flutter analyze`/tests pass. Not visually inspected. |
| Haptic feedback | **PARTIAL** | Haptics on navigation, add-to-cart, wishlist and quantity changes; no physical-device test. |
| Empty / error / offline states with retry | **PARTIAL** | Implemented in the existing screens and covered indirectly by tests; no offline simulation run. |
| Accessibility labels | **PARTIAL** | `Semantics` labels on product cards/images, quantity buttons and ARB strings for FR/EN/AR. No screen-reader audit. |
| Text scaling support | **PASS (code)** | Global clamp 0.9-1.4 in `main.dart`; responsive grids use the scaler. No large-font visual pass. |
| Tap targets >= 44 px | **PASS (code)** | `MaterialTapTargetSize.padded`, 44 px minimum icon/quantity controls, 52 px primary buttons. |
| Safe areas | **PASS (code)** | `SafeArea` and safe-area padding in the main shell; no notch/device test. |
| Tablet layout | **PARTIAL** | NavigationRail, multi-column grids and max content width implemented; not run on a tablet or wide browser window. |
| No overflow from 320 px to tablet | **NOT VERIFIED** | Widget tests run at the default test surface; no systematic 320 px-to-tablet sweep was performed. |

## Known limitations

1. **Docker / MailHog / CI execution**: Docker Desktop, `docker compose`, MailHog
   and `psql` are not available in this environment. The Dockerfile, Compose
   stack, `.env.example` and GitHub Actions workflow are delivered but not run
   here. The backend was tested against a local PostgreSQL 17 instead, and
   e-mails deliberately fail until MailHog (or a real SMTP server) is started.
2. **No browser/device automation**: the Flutter web build and admin static
   assets are verified, and their APIs are exercised live, but no automated
   browser harness clicked through the rendered screens.
3. **Accent-sensitive search**: a query such as `serum` does not match `Sérum`;
   use `Sérum` or another unaccented term such as `rose`. Suggestions work, but
   accent folding is not implemented.
4. **Translations**: EN and AR values were produced from the FR source and keep
   the same placeholders; a native review is still advisable.
5. **Deployment defaults**: rate limiting is in-memory per instance, CORS
   defaults to `*`, and the JWT secret has a development fallback. These are
   documented in `README.md` and must be overridden for production.
6. **Admin notes**: internal notes are stored in `admin_notes` and are now only
   returned by admin endpoints; customer responses receive `null`.

## How to reproduce

```powershell
# Backend (H2 test profile)
cd backend
.\mvnw.cmd clean test
.\mvnw.cmd -DskipTests package

# Backend against local PostgreSQL 17
$env:ADMIN_PASSWORD='Admin123!'
$env:ADMIN_EMAIL='admin@parabloom.com'
.\mvnw.cmd spring-boot:run

# Frontend
cd ..\frontend
flutter pub get
flutter analyze
flutter test
flutter build web --release
```

Useful live checks:

```powershell
Invoke-WebRequest http://localhost:8080/actuator/health
Invoke-WebRequest 'http://localhost:8080/api/products/page?page=0&size=12'
Invoke-WebRequest 'http://localhost:8080/api/products/7'
# Admin: POST /api/auth/login with admin@parabloom.com / ADMIN_PASSWORD,
# then call /api/admin/dashboard, /api/admin/orders/page, /api/admin/orders/export.
```

Full stack:

```powershell
docker compose up --build   # PostgreSQL + MailHog + backend (Docker required)
# Admin panel: http://localhost:8080/admin
# MailHog UI:  http://localhost:8025
```
