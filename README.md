# ParaBloom

ParaBloom is a complete parapharmacy e-commerce demo: a Flutter application, a
Spring Boot REST API, a PostgreSQL 17 schema managed by Flyway, a static French
admin panel, transactional e-mails through MailHog and a full end-to-end
checkout, retention and loyalty flow.

All user-facing text is French by default and translated to English and Arabic
through ARB files (Arabic uses a right-to-left layout). Code, comments and
documentation are in English.

## Contents

| Folder | Description |
|---|---|
| `frontend/` | Flutter app (Android, iOS, web) |
| `backend/` | Spring Boot 3.5.7 API, Flyway migrations, admin panel, generated media, tests |
| `database/` | Docker Compose for PostgreSQL 17, ER diagram, backup/restore |
| `tools/` | Reproducible media / seed generator (Python + Pillow) |
| `docs/` | Audit, acceptance report, Phase B specification and media attributions |
| `.github/` | GitHub Actions CI (backend tests + Flutter analyse/test/build) |

## Features

### Catalogue and discovery

- Fictional catalogue of 60 parapharmacy products across 12 brands and 7
  categories, with 120 pack-size variants, 195 gallery photos, sale prices and
  stock levels.
- Home page with search, categories, best-sellers, promotions and generated
  promotional banners.
- Catalogue with server-side search, suggestions, category / brand / need
  filters, price range, in-stock filter, pagination and sorting.
- Product detail page with sale prices, stock, reviews with helpful votes,
  related products, variant selection, INCI ingredients, usage advice and a
  zoomable photo gallery served from `/media/**`.
- Public catalogue data carries `ETag` and `Cache-Control` headers.
- First-run onboarding (three screens, shown once), FAQ, contact, CGV,
  mentions légales, privacy policy, cookie settings and a store / pickup locator.
- Cookie consent banner with local persistence.

### Cart and checkout

- Cart with variant-aware pricing, stock-aware quantity limits, save-for-later,
  price / stock change warnings, an upsell block and a free-delivery progress
  bar.
- Promo codes (`BLOOM10` −10 %, `PARA20` −20 %) and market-aware free-delivery
  thresholds.
- Checkout stays exactly three steps: **Réception**, **Paiement**, **Résumé**.
  Standard, express (+4,90 €) and pickup delivery, a pickup-point list with
  opening hours, order notes and simulated payment only.
- Animated order confirmation with the `PB-<year><id>` reference.

### Orders, retention and loyalty

- Order history and a tracking page with a status timeline (timestamps), polled
  every 15 seconds.
- Backend-generated invoice PDF, downloadable from the tracking page.
- Cancellation while `RECEIVED`, restoring stock and reversing earned points.
- One-tap **Recommander** and a **Mes essentiels** page with
  **Réapprovisionner**; a 30-day reorder reminder is surfaced in the app.
- Loyalty points earned on every order, BRONZE / SILVER / GOLD tier badge and a
  points banner in the profile. Points can be redeemed as a personal promo code.
- In-app notifications plus local device notifications for order updates.
- HTML e-mails for order confirmation, status changes and password reset, sent
  to MailHog in development.
- Real tokenised forgot-password flow: a single-use hashed token, 30-minute
  expiry, and a reset page served by the backend at `/reset-password`.
- Working GDPR data export and account deletion (personal data anonymised,
  notifications and tokens removed).

### Admin and quality

- Static admin panel at `/admin`: login, sales dashboard (today / week / month,
  orders by status, top products, low-stock alerts), paginated product, brand,
  category, banner and promo-code management, multipart product / banner image
  uploads (validated and thumbnailed server side), order detail with internal
  notes and status updates, CSV export and a stock audit log.
- Stock movements are recorded in an immutable `stock_audit_log`.
- Login / register / reset rate limiting, password rules, input validation,
  security headers, structured logs, Actuator health and springdoc OpenAPI.
- French global error responses.
- Responsive layout: bottom `NavigationBar` on phones, `NavigationRail` from
  720 px wide. Flat design using the ParaBloom palette, no shadows or gradients.

## Prerequisites

- Flutter 3.47.x / Dart 3.13.x (the project targets Dart `^3.13.5`).
- Java 17 or newer and the Maven wrapper (included).
- PostgreSQL 17, either local or through Docker Compose.
- Chrome (or an Android emulator) to run the Flutter app.
- Optional: Docker Desktop for the full stack (`docker-compose.yml`).

## 1. Start the full stack with Docker

The root `docker-compose.yml` starts PostgreSQL 17, MailHog and the backend
(image built from `backend/Dockerfile`):

```powershell
copy .env.example .env
docker compose up --build
```

| Service | URL |
|---|---|
| API | `http://localhost:8080` |
| Swagger UI | `http://localhost:8080/swagger-ui.html` |
| Admin panel | `http://localhost:8080/admin` |
| Health | `http://localhost:8080/actuator/health` |
| MailHog UI | `http://localhost:8025` |
| PostgreSQL | `localhost:5432` |

Flyway applies the schema automatically when the backend starts. Stop with
`docker compose down` and keep the data with `docker compose down -v` to remove
it.

## 2. Start PostgreSQL alone

Docker (recommended when the rest runs on the host):

```powershell
cd database
docker compose up -d
```

macOS/Linux:

```bash
cd database && docker compose up -d
```

The compose service exposes `localhost:5432`, database `parabloom_db`, user
`parabloom`, password `parabloom`. To use a local PostgreSQL 17 instead, create
the `parabloom_db` database and keep the defaults from
`backend/src/main/resources/application.yml` (`postgres` / `parabloom`).

The schema is **not** generated by Hibernate. Flyway applies the immutable
migrations in `backend/src/main/resources/db/migration/` when the backend
starts, and Hibernate runs with `ddl-auto: validate`:

| Migration | Contents |
|---|---|
| `V1__init.sql` | Tables, constraints, indexes |
| `V2__seed_catalogue.sql` | Original 10-product demo seed (kept immutable) |
| `V3__media_catalogue_market_foundation.sql` | Brands, categories, product images/variants, banners, VAT, loyalty, delivery and locale fields |
| `V4__seed_fictional_catalogue.sql` | Fictional 60-product catalogue, variants, gallery images, needs, reviews, banners and promo codes |
| `V5__review_helpful_votes.sql` | Helpful votes on reviews |
| `V6__retention_communication.sql` | Order status history, notifications, password reset tokens, pickup points, personal promo codes and the `CANCELLED` order status |
| `V7__stock_audit.sql` | Immutable stock movement audit trail |
| `V8__admin_operations.sql` | Admin order notes, dashboard/report indexes and promo discount constraint |

V4 updates the ten V2 demo products in place instead of deleting them, so
existing orders and user data keep working. Never edit `V1` or `V2`: add a new
migration for every schema change.

### Generated media

The repository ships original, fictional, brand-neutral media under
`backend/media/`: 219 SVG sources, 219 PNG rasters and 219 WebP rasters (product
packshots in three views, category images, brand wordmarks and five promo
banners). The backend serves them publicly from `/media/**`. See
[docs/ATTRIBUTIONS.md](docs/ATTRIBUTIONS.md).

Regenerate everything from the repository root (Python 3 with Pillow):

```powershell
python tools/generate_assets.py
```

The generator is deterministic: re-running it produces byte-identical assets.
It can also rewrite the V4 seed (one-time maintenance, reviewed before commit):

```powershell
python tools/generate_assets.py --write-sql
```

Set `MEDIA_DIR` to serve an external upload directory instead of
`backend/media` (the default is `media`, relative to the backend working
directory). Keep that directory on a persistent volume in production.

See [database/README.md](database/README.md) for backup, restore and reset
commands, and [database/er-diagram.md](database/er-diagram.md) for the schema.

## 3. Start the backend on the host

From `backend/`, set the administrator credentials and start the API:

```powershell
cd backend
$env:ADMIN_EMAIL = "admin@parabloom.com"
$env:ADMIN_PASSWORD = "Admin123!"
$env:DB_USER = "parabloom"       # omit for a local postgres/parabloom install
$env:DB_PASSWORD = "parabloom"   # omit for a local postgres/parabloom install
.\mvnw.cmd spring-boot:run
```

Start MailHog separately to receive e-mails:

```powershell
docker run --rm -p 1025:1025 -p 8025:8025 mailhog/mailhog:v1.0.1
```

Without MailHog the mail sender logs a warning and the business transaction
still commits.

Production-like run:

```powershell
cd backend
.\mvnw.cmd -DskipTests package
$env:JWT_SECRET = "<at least 32 random characters>"
java -jar target\parabloom-backend-1.0.0.jar
```

### Environment variables

| Variable | Default (development) | Purpose |
|---|---|---|
| `SERVER_PORT` | `8080` | HTTP port |
| `PUBLIC_URL` | `http://localhost:8080` | Base URL used in e-mailed links |
| `DB_URL` | `jdbc:postgresql://localhost:5432/parabloom_db` | JDBC URL |
| `DB_USER` | `postgres` | Database user |
| `DB_PASSWORD` | `parabloom` | Database password (dummy value; override it) |
| `JWT_SECRET` | dev fallback (warning logged) | JWT signing key, at least 32 characters |
| `JWT_EXPIRATION_HOURS` | `72` | Token lifetime |
| `CORS_ALLOWED_ORIGINS` | `*` | Comma-separated allowed origins |
| `RATE_LIMIT_PER_MINUTE` | `10` | Credential requests per minute and IP (`0` disables) |
| `ADMIN_EMAIL` | `admin@parabloom.com` | Seeded administrator e-mail |
| `ADMIN_PASSWORD` | empty | Seeded administrator password; bootstrap is skipped when empty |
| `DEMO_DATA` | `false` | Seed the demo customer, addresses, wishlist, reviews and four orders |
| `MEDIA_DIR` | `media` | Directory served under `/media/**` and used for admin uploads |
| `MARKET` | `FR` | Market switch `FR`, `UK` or `TN` (threshold and currency display) |
| `DELIVERY_FEE` | `3.00` | Delivery fee |
| `FREE_DELIVERY_FROM` | `50.00` | Free delivery threshold after discount |
| `MAIL_ENABLED` | `true` | Send transactional e-mails |
| `MAIL_HOST` | `localhost` | SMTP host (MailHog by default) |
| `MAIL_PORT` | `1025` | SMTP port |
| `MAIL_USERNAME` / `MAIL_PASSWORD` | empty | Optional SMTP credentials |
| `MAIL_FROM` | `no-reply@parabloom.local` | Sender address |
| `MAIL_HEALTH_ENABLED` | `false` | Include the SMTP server in Actuator health (set `true` with MailHog) |

Copy `.env.example` to `.env` for reference. Spring Boot does not read `.env`
automatically: export the variables in your shell before starting the backend.
`docker compose` does read `.env` from the repository root.

All committed passwords and secrets are obvious dummy values for local
demonstrations. Replace `DB_PASSWORD`, `JWT_SECRET`, `ADMIN_PASSWORD` and the
demo credentials before any shared deployment; the backend logs a warning while
the documented JWT fallback is in use. See `docs/SECURITY.md` for the full
checklist.

## 4. Start the Flutter app

```powershell
cd frontend
flutter pub get
flutter run -d chrome
```

The API base URL is defined once in `lib/core/config/app_config.dart`:

- Android emulator: `http://10.0.2.2:8080`
- iOS simulator, desktop and web: `http://localhost:8080`
- Physical device or remote backend:
  `flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8080`

Demo accounts and codes:

| Item | Value |
|---|---|
| Administrator | `admin@parabloom.com` / `Admin123!` (when started with the env vars above) |
| Demo customer | `demo@parabloom.com` / `Demo123!` (only with `DEMO_DATA=true`) |
| Promo −10 % | `BLOOM10` |
| Promo −20 % | `PARA20` |
| Delivery | `3,00 €`, free from `50,00 €` after discount, free pickup |
| Express | `+4,90 €` on home delivery |
| Loyalty tiers | BRONZE (< 300), SILVER (≥ 300), GOLD (≥ 800) |

## Tests and checks

Backend (H2 in PostgreSQL mode, Flyway disabled for tests):

```powershell
cd backend
.\mvnw.cmd clean test
.\mvnw.cmd -DskipTests package
```

The backend suite contains 55 tests: pricing (totals, VAT, promo, delivery),
authentication and password reset, catalogue and search, media, orders and
stock restore, retention/loyalty/GDPR, admin dashboard/catalogue/orders/CSV,
pagination, cache/security headers and rate limiting.

Frontend:

```powershell
cd frontend
flutter analyze
flutter test
flutter build web
flutter build web --release
flutter build apk --release   # optional, requires the Android SDK
```

The Flutter suite contains 25 tests, including cart stock caps,
save-for-later, express fees, free-delivery progress, onboarding and the
catalogue/product flows. `flutter analyze` reports no issues.

The full acceptance checklist, with the commands used and every item that
could not be verified in this environment, is in
[docs/ACCEPTANCE.md](docs/ACCEPTANCE.md).

`backend/api-tests.http` contains ready-to-run requests for every endpoint and
the security rules (401/403, user isolation). Open it with IntelliJ HTTP Client
or the VS Code REST Client after starting the backend.

CI runs on every push and pull request (`.github/workflows/ci.yml`): backend
tests and packaging on Java 17, then `flutter analyze`, `flutter test` and a
release web build.

## API overview

| Method | Path | Access |
|---|---|---|
| POST | `/api/auth/register`, `/api/auth/login`, `/api/auth/forgot-password`, `/api/auth/reset-password` | Public |
| GET | `/api/products`, `/api/products/page`, `/api/products/{id}`, `/api/products/{id}/related`, `/api/products/{id}/reviews`, `/api/suggestions` | Public |
| GET | `/api/brands`, `/api/brands/detailed`, `/api/categories`, `/api/banners`, `/api/pickup-points` | Public |
| GET | `/media/**` | Public static media |
| POST | `/api/products/{id}/reviews` | Authenticated |
| POST | `/api/promo/validate` | Public |
| GET/PUT/DELETE | `/api/users/me`, `/api/users/me/password`, `/api/users/me/export` | Authenticated |
| GET/POST/PUT/DELETE | `/api/addresses`, `/api/addresses/{id}` | Authenticated, owner only |
| GET/PUT/DELETE | `/api/wishlist`, `/api/wishlist/{productId}` | Authenticated |
| POST/GET | `/api/orders`, `/api/orders/{id}`, `/api/orders/essentials` | Authenticated, owner only |
| POST | `/api/orders/{id}/cancel`, `/api/orders/{id}/reorder` | Authenticated, owner only |
| GET | `/api/orders/{id}/invoice` (PDF) | Authenticated, owner only |
| GET | `/api/loyalty`, `POST /api/loyalty/redeem` | Authenticated |
| GET | `/api/notifications`, `/api/notifications/count`, `POST /api/notifications/read` | Authenticated |
| GET/POST/PUT/DELETE | `/api/admin/products`, `/api/admin/products/{id}/stock` | ADMIN |
| GET | `/api/admin/products/page`, `/api/admin/dashboard` | ADMIN |
| GET/POST/PUT/DELETE | `/api/admin/brands`, `/api/admin/categories`, `/api/admin/banners`, `/api/admin/promo-codes` | ADMIN |
| GET | `/api/admin/stock-audit` | ADMIN |
| GET/POST | `/api/admin/password-requests` (`?status=PENDING\|DONE\|DISMISSED\|ALL`), `/api/admin/password-requests/pending-count`, `/api/admin/password-requests/{id}/reset` (optional body `newPassword`), `/api/admin/password-requests/{id}/dismiss` | ADMIN |
| POST | `/api/admin/products/{id}/images` (`multipart/form-data`, fields `file`, `alt`) | ADMIN |
| POST | `/api/admin/banners` (`multipart/form-data`, fields `file`, `title`, optional `subtitle`, `linkType`, `linkValue`, `position`, `active`) | ADMIN |
| GET/PATCH | `/api/admin/orders/page`, `/api/admin/orders/{id}`, `/api/admin/orders/{id}/notes`, `/api/admin/orders/{id}/status` | ADMIN |
| GET | `/api/admin/orders/export` (CSV) | ADMIN |

Security rules: public `/api/auth/**`, `/api/promo/validate`, product / brand /
category / banner / suggestion / pickup-point GETs, `/media/**` and the static
admin panel; `/api/admin/**` requires the `ADMIN` role; every other `/api/**`
route requires a Bearer JWT. Missing or invalid tokens return `401` and
insufficient roles return `403`, both as `{"error": "..."}` in French.

Downloads (`/api/orders/{id}/invoice`, `/api/users/me/export`) may also pass the
JWT as an `access_token` query parameter, because a browser cannot set an
`Authorization` header on a direct download; the header still wins when both are
present.

Admin image uploads accept JPEG or PNG up to 5 MB. Files are stored under
`MEDIA_DIR` (`products/` or `banners/`), the original is returned as a
`/media/...` URL, and a 320 px JPEG thumbnail is written next to it on a
best-effort basis. WebP is intentionally not accepted for uploads because the
JDK ImageIO reader used for validation and thumbnails cannot decode it; the
generated WebP catalogue assets are still served normally.

Order prices are always recomputed server side with `BigDecimal` (HALF_UP):
prices include VAT at 20 %, the VAT amount is extracted from the total, delivery
is free once the discounted subtotal reaches the market threshold, and express
adds `4,90 €`. Stock is decremented under a pessimistic lock and a concurrent
order returns `409`. The client cart total is only an estimate.

## Project structure

```text
frontend/
  lib/core/          config, API client, theme, shared widgets, formatters,
                     preferences, consent, notifications, file downloads
  lib/features/      auth, onboarding, home, catalogue, product, cart, checkout,
                     orders, loyalty, info, profile, wishlist, notifications, splash
  lib/models/        Product, User, Address, Order, Review, CartItem, PickupPoint…
  lib/l10n/          generated ARB localisations (fr, en, ar)
  lib/providers/     ChangeNotifier state (auth, catalogue, cart, promo, loyalty…)
backend/
  Dockerfile         multi-stage image (Maven build + JRE 17 runtime)
  media/             generated SVG/PNG/WebP catalogue media (served at /media/**)
  src/main/java/com/parabloom/backend/
    config/          security, headers, media handler, JWT bootstrap, OpenAPI
    controller/      REST endpoints, admin uploads + static admin panel route
    dto/             Java records (no Lombok)
    model/           JPA entities
    repository/      Spring Data JPA
    service/         business rules, pricing, mail, invoices, loyalty, audit
    security/        JWT filter, service, rate limiter, current user
  src/main/resources/
    db/migration/    Flyway V1-V7 schema and seeds
    static/admin/    admin panel (HTML/CSS/JS)
    static/reset-password.html
tools/
  generate_assets.py deterministic media + V4 seed generator
database/
  docker-compose.yml PostgreSQL 17
  init/01-init.sql   UTF-8 checks
  scripts/           backup / restore (PowerShell and shell)
  er-diagram.md      Mermaid ER diagram
docker-compose.yml   PostgreSQL 17 + MailHog + backend
.github/workflows/ci.yml
```

## Known limitations

- Payments are simulated; no payment provider is integrated.
- Rate limiting is in-memory and per instance; a multi-instance deployment
  needs a shared store such as Redis.
- E-mails target MailHog by default. A real SMTP provider needs
  `MAIL_HOST` / `MAIL_PORT` / credentials and STARTTLS settings.
- All product names, brands and images are fictional and generated for the
  demo. Admin uploads are the supported way to replace them with real photos.
- Admin uploads accept JPEG/PNG only (see the media rules above) and thumbnails
  are best-effort; there is no image CDN or responsive variant pipeline yet.
- Docker was not available in the build environment used to create this project,
  so the Compose stack and `Dockerfile` were delivered and reviewed but not
  executed there. Flyway migrations were verified against PostgreSQL 17 in
  earlier chunks and the backend suite runs on H2 with Flyway disabled.
