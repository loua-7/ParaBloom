# ParaBloom Audit

Date: 2026-12-01 (session audit/upgrade)

## Scope

Audit of the existing `frontend/`, `backend/`, and `database/` workspace before
the production-realism upgrade. The goal was to identify broken state caused by
manual deletions, stale artifacts, schema risks, and gaps against the requested
acceptance criteria.

## Findings

### Repository / artifacts

- **Deleted legacy prototype still tracked as deletions**: `old para/` (206 files)
  was deleted on disk but still present in git index as deletions. **Fixed** by
  `git rm -r "old para"` and committed.
- **Stale build artifacts**: `backend/target/` and `frontend/build/` existed.
  **Fixed** by removing both before clean builds. These directories are not
  tracked by git.
- **Runtime logs/pids**: backend run logs/pid files were present from earlier
  manual runs. **Fixed** by adding ignores in `.gitignore` (`*.pid`,
  `backend/backend-run.log`, `backend/backend-run.err`, `frontend/webserver.log`,
  `frontend/webserver.err`).

### Backend

- **Build/test baseline**: `./mvnw.cmd clean test` passes (30 tests, 0 failures).
- **Schema management**: Flyway is enabled, `spring.jpa.hibernate.ddl-auto` is
  `validate`, migrations are versioned in `db/migration/V1__init.sql` and
  `V2__seed_catalogue.sql`. **No schema changes were made by editing old
  migrations.** New work must use `V3+`.
- **Database state**: local PostgreSQL `parabloom_db` contains the expected 10
  tables including `flyway_schema_history`; migrations applied cleanly. Docker
  CLI is unavailable in this environment, so fresh Docker compose startup could
  not be executed here (documented as environment limitation).
- **Security/config gaps for production target**:
  - CORS defaults to `*`.
  - JWT secret has a dev fallback.
  - No rate limiting on auth endpoints.
  - No Actuator health exposure/configuration.
  - No structured request/security logging/audit log for stock changes.
  - No `/media/**` static media serving.
  - No email/password-reset infrastructure.
- **Domain gaps**: product model lacks multi-image, variants/sizes with own
  price/stock, INCI ingredients, usage/precautions, brand/category/banner
  entities, VAT-aware pricing metadata, loyalty, invoice, notifications,
  pagination metadata, search suggestions, order status history timestamps,
  pickup points, CSV export.

### Frontend

- **Build/test baseline**: `flutter clean`, `flutter pub get`, `flutter analyze`
  (no issues), `flutter test` (7 passing), and `flutter build web --release`
  all passed before the upgrade.
- **Localization/market gaps**: all strings are hard-coded French; no gen-l10n
  ARB files; no MARKET config; `money()` uses a hard-coded French format.
- **Media gaps**: products use single optional image/placeholder; no
  cached image loading, no shimmer, no gallery/pinch-zoom, no hero transition.
- **UX/product gaps**: no onboarding, no autocomplete search, no infinite
  scroll/pagination UI, no variant selector, no VAT/delivery estimate blocks,
  no sticky add-to-basket, no cross-sell bundle, no loyalty UI, no legal/FAQ
  pages, no account deletion/export UI flow, no local notifications.
- **Deprecated/risky patterns**: no analyzer errors currently; upgrade must avoid
  introducing deprecated APIs (`withOpacity`, old Radio group APIs, etc.).

### Data / assets

- Current seed data uses real brand names in catalogue seed (`Avène`,
  `La Roche-Posay`, etc.) and only 10 products. **This conflicts with the
  requested fictional-brand, ~60-product, media-rich catalogue.** Replacement is
  planned through new Flyway migrations and generated assets.
- Product images are mostly missing/placeholder; banners/brand logos/category
  images are absent.

## Fixes applied in this audit phase

- Removed tracked deleted legacy prototype files from git index.
- Removed stale `backend/target/` and `frontend/build/` artifacts.
- Confirmed backend/frontend baseline checks pass before upgrade.
- Confirmed DB schema is Flyway-managed and current migration state is healthy.
- Created this audit document.

## Planned remediation (completed in CHUNK 1-4)

1. Add new Flyway migrations (`V3+`) for media/catalogue/market/loyalty/order
   history/notifications/auth-reset tables; keep old migrations immutable.
2. Replace seed data with fictional brands/products/media metadata and generated
3. Add market/localization config, VAT-aware pricing, and ARB localization.
4. Implement media pipeline (`tools/` generator), backend `/media/**`, admin
   uploads, Flutter cached gallery.
5. Upgrade home/search/product/cart/checkout/account/admin flows to production
   realism while preserving flat palette.
6. Add security hardening, Docker/CI/docs/attributions, and end-to-end tests.

## Environment limitations observed

- Docker CLI not available in this environment; Docker compose execution cannot be
  fully validated here. Docker files/config will still be added/updated.
- Android/iOS device builds not fully validated beyond what local SDK allows;
  web build is used as primary Flutter runtime check.

## Update 2026-12-04: CHUNK 4 result (B7/B8)

### Delivered

- **Admin panel**: dashboard (sales today/week/month, orders by status, top
  products, low-stock alerts), paginated management for products, brands,
  categories, banners and promo codes, order detail with status updates,
  customer and internal notes, and UTF-8/BOM CSV export. Same purple theme.
- **Backend hardening**: pagination on catalogue/admin lists, public cache
  headers with ETag/304, rate limiting on login/register, password rules,
  security headers, structured access logging, Actuator health, stock audit
  log, springdoc OpenAPI, global French error handling.
- **Delivery assets**: multi-stage `backend/Dockerfile`, root
  `docker-compose.yml` (PostgreSQL 17 + MailHog + backend), `.env.example` and
  `.github/workflows/ci.yml` (backend tests/package, Flutter analyse/test/build).
- **Migration**: `V8__admin_operations.sql` adds internal order notes, report
  indexes and the promo discount constraint. `V1`/`V2` were not modified.
- **B8 UX**: page transitions, add-to-cart/badge animations, haptics,
  accessibility labels, text scaling clamp, 44 px targets, safe areas and
  responsive grid/rail layout.
- **Admin note privacy**: customer order responses now return `null` for
  `adminNotes`; only `/api/admin/**` exposes internal notes.

### Verification

- Backend: 55 tests, 0 failures; `-DskipTests package` succeeds.
- Frontend: `flutter analyze` no issues, 25 tests pass, release web build
  succeeds.
- Live PostgreSQL 17 run: Flyway validated migrations `V1`-`V8`; 60 products,
  12 brands, 5 banners; cache/ETag/304, security headers, Actuator UP,
  dashboard, paginated admin lists, CSV export, admin CRUD, stock audit,
  order status/timeline, reorder, invoice PDF, GDPR export/deletion and rate
  limiting (429) were exercised.
- Full per-criterion status is in `docs/ACCEPTANCE.md`.

### Remaining limitations

- Docker, Compose and MailHog were unavailable, so container builds, the full
  stack and e-mail delivery were not executed here.
- No browser automation was available; the Flutter web UI and admin panel were
  not clicked through, only built and API-verified.
- Search is accent-sensitive (`serum` does not match `Sérum`).
- EN/AR translations were generated from FR and still benefit from native review.
