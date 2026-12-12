# ParaBloom database

PostgreSQL 17, database `parabloom_db`, UTF-8.

The schema is **not** created by Hibernate. Flyway owns it:

```
backend/src/main/resources/db/migration/
├── V1__init.sql                                  tables, constraints, indexes
├── V2__seed_catalogue.sql                        original 10-product demo seed
├── V3__media_catalogue_market_foundation.sql     brands, categories, images,
│                                                 variants, banners, VAT,
│                                                 loyalty, delivery, locale
├── V4__seed_fictional_catalogue.sql              60 fictional products,
│                                                 120 variants, 195 gallery
│                                                 images, reviews, banners
├── V5__review_helpful_votes.sql                  helpful votes on reviews
├── V6__retention_communication.sql               order status history,
│                                                 notifications, reset tokens,
│                                                 pickup points, personal promos,
│                                                 CANCELLED status
└── V7__stock_audit.sql                           immutable stock audit log
```

The administrator account is created at backend start by `AdminBootstrap` from
the `ADMIN_EMAIL` / `ADMIN_PASSWORD` environment variables, because passwords are
BCrypt hashes and must never be hard-coded in a migration.

## 1. Start PostgreSQL with Docker

```powershell
cd database
docker compose --env-file ../.env up -d
docker compose ps
docker compose logs -f postgres
```

The compose file reads `POSTGRES_DB`, `POSTGRES_USER`, `POSTGRES_PASSWORD` and
`POSTGRES_PORT` (defaults: `parabloom_db`, `parabloom`, `parabloom`, `5432`).
Change `POSTGRES_PORT` if another PostgreSQL already listens on 5432.

The first start creates the database and runs `init/01-init.sql`, which fails
fast when the cluster encoding is not UTF-8.

Stop the container with `docker compose down`; data survives in the
`parabloom_pgdata` volume. Use `docker compose down -v` to wipe everything.

## 2. Local PostgreSQL 17 without Docker

```powershell
& "C:\Program Files\PostgreSQL\17\bin\createdb.exe" -U postgres parabloom_db
```

Then point the backend at it (`DB_URL`, `DB_USER`, `DB_PASSWORD` in `.env`).
Flyway creates the tables and seeds the fictional catalogue on the first
backend start. Generated media lives in `backend/media/` by default; set
`MEDIA_DIR` to a persistent directory in production.

## Environment variables

| Variable | Default (dev) | Meaning |
|---|---|---|
| `DB_URL` | `jdbc:postgresql://localhost:5432/parabloom_db` | JDBC URL |
| `DB_USER` | `postgres` (local) / `parabloom` (compose) | Database user |
| `DB_PASSWORD` | `parabloom` (dummy local/compose default) | Database password |
| `POSTGRES_DB` | `parabloom_db` | Database created by compose |
| `POSTGRES_USER` | `parabloom` | Role created by compose |
| `POSTGRES_PASSWORD` | `parabloom` | Password created by compose |
| `POSTGRES_PORT` | `5432` | Host port mapping |

## Accents and console encoding

Data is stored as UTF-8. The Windows `psql` console often uses code page 437 or
1252 and then displays `Crème` as `Cr├¿me`: that is a **display** problem, not
corrupted data. Check with:

```sql
SHOW server_encoding;          -- UTF8
SELECT name FROM products WHERE id = 1;
```

If needed, run `chcp 65001` before starting `psql`, or use a UTF-8 capable client
(pgAdmin, DBeaver, IntelliJ Database).

## Backup and restore

Docker (custom format, binary-safe, keeps accents intact):

```powershell
cd database
.\scripts\backup.ps1 -OutFile parabloom.dump
.\scripts\restore.ps1 -InFile parabloom.dump
```

Local PostgreSQL:

```powershell
& "C:\Program Files\PostgreSQL\17\bin\pg_dump.exe" -U postgres -d parabloom_db -Fc -f parabloom.dump
& "C:\Program Files\PostgreSQL\17\bin\pg_restore.exe" -U postgres -d parabloom_db --clean --if-exists parabloom.dump
```

Stop the backend before restoring (open connections block `--clean`).

## Reset the database

```powershell
# local PostgreSQL
& "C:\Program Files\PostgreSQL\17\bin\psql.exe" -U postgres -d parabloom_db -c "DROP SCHEMA public CASCADE; CREATE SCHEMA public;"
# then restart the backend: Flyway replays V1 to V7
```

## Diagram

See [er-diagram.md](er-diagram.md).
