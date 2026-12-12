# ParaBloom (OGparabloom) - quick start (Windows PowerShell)

Open the project root (the `OGparabloom` folder, which contains `frontend`, `backend`, `scripts`) in VS Code.
Interface notes for your professor: `docs/NOTES_INTERFACES.md`.
Use two terminals: one for the backend, one for the frontend.

## 0. Prerequisites
- PostgreSQL 17 running (Windows service) and its `bin` folder on PATH (for `psql`)
- Java 17+ (`java -version`), Flutter 3.47+ (`flutter doctor`), Chrome
- Windows **Developer Mode** ON (Settings > System > For developers), needed by Flutter plugins

## 1. Database (once)
```powershell
$env:DB_PASSWORD = 'barcaloua'   # the password you chose when installing PostgreSQL
.\scripts\setup-db.ps1
```
Creates `parabloom_db` if it does not exist. The tables are created by the backend itself (Flyway).

## 2. Backend (terminal 1)
```powershell
$env:DB_PASSWORD = 'barcaloua'   # again, every new terminal
.\scripts\start-backend.ps1
```
Wait for `Started BackendApplication`. Check: http://localhost:8080/api/products

The script turns demo data ON (`DEMO_DATA=true`) and creates the admin account from `ADMIN_EMAIL` / `ADMIN_PASSWORD`.
The admin password is refreshed at every start, so if the admin login fails just restart with the password you want.

## 3. Frontend (terminal 2)
```powershell
.\scripts\start-frontend.ps1
```
Chrome opens the app. Keys: `r` hot reload, `R` hot restart, `q` quit.

## Accounts and codes
| What | Value |
|---|---|
| Customer (demo data) | demo@parabloom.com / Demo123! |
| Admin panel | http://localhost:8080/admin , admin@parabloom.com / Admin123! |
| Promo codes | BLOOM10 (-10 %), PARA20 (-20 %) |
| API docs | http://localhost:8080/swagger-ui.html |

## Check everything (stop the backend first)
```powershell
.\scripts\check-all.ps1
```
Runs backend tests, `flutter analyze`, `flutter test` and `flutter build web`.

## Android
See `docs/ANDROID.md`. Build the APK with `.\scripts\build-apk.ps1`.

## Common problems
| Message | Fix |
|---|---|
| `password authentication failed` | wrong `DB_PASSWORD` (set it in this terminal) |
| `database "parabloom_db" does not exist` | run `.\scripts\setup-db.ps1` |
| `Port 8080 was already in use` | an old backend is running: close it, or `netstat -ano \| findstr :8080` |
| Building with plugins requires symlink support | turn Windows Developer Mode ON |
| App shows connection error | backend not started, or wrong API address (`docs/ANDROID.md`) |
| Old screen after a code change | stop and rerun `flutter run -d chrome`, then Ctrl+Shift+R in Chrome |
