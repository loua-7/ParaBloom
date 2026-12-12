# Security and configuration

ParaBloom is a demonstration application. Every credential committed to this
repository is an obvious dummy value for local development. Nothing here should
be reused for a shared, staging or production deployment without the changes
below.

## 1. What is committed

| Item | Committed value | Status |
|---|---|---|
| Local PostgreSQL password | `parabloom` | Dummy default; override with `DB_PASSWORD` |
| Docker Compose database | `parabloom` / `parabloom` | Dummy default; override `POSTGRES_PASSWORD` |
| JWT signing key | `parabloom-local-dev-secret-change-me-0123456789abcdef` | Documented fallback; a warning is logged while it is used |
| Administrator | `admin@parabloom.com` + `ADMIN_PASSWORD` | The password is never stored in source; `AdminBootstrap` only runs when the variable is set |
| Demo customer | `demo@parabloom.com` / `Demo123!` | Only created when `DEMO_DATA=true` |
| Mail | empty SMTP credentials, MailHog on `localhost:1025` | Local development only |

There is no real password, personal access token, private key or personal
filesystem path in tracked files. Generated mobile files such as
`frontend/android/local.properties` and
`frontend/ios/Flutter/flutter_export_environment.sh` are ignored by Git.

## 2. Local development

PowerShell, from the repository root:

```powershell
$env:DB_USER = "postgres"
$env:DB_PASSWORD = "parabloom"          # dummy local default
$env:JWT_SECRET = [Convert]::ToBase64String((1..48 | ForEach-Object { Get-Random -Max 256 }))
$env:ADMIN_EMAIL = "admin@parabloom.com"
$env:ADMIN_PASSWORD = "choose-a-local-password"
$env:DEMO_DATA = "false"
.\scripts\start-backend.ps1
```

`start-backend.ps1` fills missing values with the same dummy defaults and
prints them (without passwords) before starting Spring Boot. The script is
convenient for a demo; exporting strong values yourself is always preferable.

## 3. Before any shared deployment

1. **JWT secret** — set `JWT_SECRET` to a random value of at least 32
   characters. Never reuse the committed fallback. Rotating it invalidates all
   existing sessions, which is expected.
2. **Database** — create a dedicated user with a strong password and grant it
   only the required schema privileges. Do not ship `postgres`/`parabloom`.
3. **Administrator** — set `ADMIN_EMAIL` and a strong `ADMIN_PASSWORD` in the
   deployment environment. `AdminBootstrap` updates the account on startup when
   those variables are present; remove them after the first boot if you manage
   the account elsewhere.
4. **Demo data** — keep `DEMO_DATA=false`. Enabling it creates a known customer
   with a known password.
5. **CORS** — replace `CORS_ALLOWED_ORIGINS=*` with the exact browser origins
   that serve the Flutter application.
6. **Transport** — terminate TLS in front of the API and the web build. JWTs
   and credentials must not travel over plain HTTP outside localhost.
7. **Mail** — configure a real SMTP provider with authentication enabled and a
   verified sender. The MailHog defaults accept unauthenticated mail.
8. **Rate limiting** — the limiter is in-memory and per instance. Use a shared
   store (Redis or the reverse proxy) when more than one backend instance runs.
9. **Uploads** — restrict `MEDIA_DIR` to a non-executable directory, keep the
   size limits, and serve media through the backend rather than the filesystem.
10. **Secrets manager** — inject `DB_PASSWORD`, `JWT_SECRET`, `ADMIN_PASSWORD`
    and `MAIL_PASSWORD` from the platform's secret store, not from a committed
    `.env` file.

## 4. Application protections already present

- BCrypt password hashes; passwords are never returned by the API.
- JWT validation on every protected route, `ADMIN` role checks on `/api/admin/**`.
- Login, registration and password-reset rate limiting.
- Security headers, request logging and Actuator health limited to
  `health,info`.
- Input validation and server-side recomputation of totals, prices, stock and
  promo discounts.
- GDPR export and account deletion endpoints; password-reset tokens are hashed,
  single-use and expire after 30 minutes.
- CORS configurable through `CORS_ALLOWED_ORIGINS`.

## 5. Verification status

- Backend automated tests cover 401/403 responses, user isolation, forged
  totals, weak passwords and rate limiting. They passed in this delivery.
- The JWT fallback warning is produced by `JwtService` at startup when the
  documented fallback is used.
- Docker/Compose, a real SMTP provider, TLS and a browser/device deployment were
  **not verified** in this environment; the checklist above remains manual.
