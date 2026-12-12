# ParaBloom

## Layout

There is no root build. Run commands from inside the relevant subdirectory.

- `frontend/` — connected Flutter app (API client, providers, all screens).
- `backend/` — Spring Boot 3.5.7 REST API, Flyway migrations, static admin panel.
- `database/` — Docker Compose for PostgreSQL 17, ER diagram, backup/restore.
- `parabloom/`, `parabloom-backend/backend/` — original prototypes kept for
  reference only. They are not part of the current application.

## Flutter (`frontend/`)

From `frontend/`: `flutter pub get`, `flutter run -d chrome`, `flutter analyze`,
`flutter test`, `flutter build web`. Local Flutter 3.47.7 / Dart 3.13.5 works.
`flutter analyze` currently reports no issues.

- All API traffic goes through `lib/core/api/api_client.dart`; the base URL is
  defined once in `lib/core/config/app_config.dart`.
- All user-facing copy is French. State lives in `lib/providers/`; screens live
  in `lib/features/`; DTO-to-model mapping lives in `lib/models/`.
- The app uses `flutter_secure_storage` for JWTs, `provider` for state, and
  Material 3 with a flat palette. Do not add `google_fonts`, shadows or gradients.
- Rebuild platform assets after changing the logo/splash config in
  `pubspec.yaml`:
  `dart run flutter_launcher_icons` and `dart run flutter_native_splash:create`.
- `test/widget_test.dart` contains the real unit/widget suite (7 tests).

## Backend (`backend/`)

Java 17 target, Spring Boot 3.5.7, Maven wrapper included. On Windows use
`.\mvnw.cmd`; there is no parent/root pom.

- Quick verification: `.\mvnw.cmd test` then `.\mvnw.cmd -q -DskipTests package`.
- Flyway owns the schema (`src/main/resources/db/migration/`); Hibernate runs
  with `ddl-auto: validate`. Never switch to `update` or `create`.
- To run, start PostgreSQL and set `ADMIN_PASSWORD` before
  `.\mvnw.cmd spring-boot:run`. The admin is seeded by `AdminBootstrap` from
  `ADMIN_EMAIL` / `ADMIN_PASSWORD`, never from SQL.
- Default local DB: `parabloom_db` at `localhost:5432`, user `postgres`,
  password `parabloom` (dummy local default; override with `DB_*` environment
  variables).
- JWT secret falls back to a dev value in `application.yml`; override with
  `JWT_SECRET` (>= 32 chars) outside local development.
- Security: `/api/auth/**`, `/api/promo/**` and `GET /api/products/**` are public;
  `/api/admin/**` requires ADMIN; all other `/api/**` routes require a JWT.
  401/403 responses are `{"error": "..."}` in French.
- The static admin panel is served at `/admin`; API docs at `/swagger-ui.html`.

## Database (`database/`)

```powershell
cd database
docker compose up -d
```

The compose service uses database `parabloom_db`, user/password
`parabloom`/`parabloom` by default. Schema and seed are applied by backend
Flyway migrations, not by `init/01-init.sql` (that script only checks UTF-8).
See `database/README.md` for backup/restore details.

## Synchronisation

Demo values are intentionally mirrored in both projects: promo codes
`BLOOM10` / `PARA20`, delivery fee `3.00`, free delivery from `50.00` after
discount, and French UI copy. Keep both sides in sync when changing these.
