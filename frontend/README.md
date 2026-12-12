# ParaBloom Flutter app

Connected Flutter client for the ParaBloom parapharmacy API. Requires the
Spring Boot backend from `../backend` to be running.

## Run

```powershell
flutter pub get
flutter run -d chrome
```

The API base URL is defined once in `lib/core/config/app_config.dart`. It uses
`http://10.0.2.2:8080` on the Android emulator and `http://localhost:8080`
everywhere else. Override it for a device or remote backend:

```powershell
flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8080
```

## Check

```powershell
flutter analyze
flutter test
flutter build web
```

## Demo data

- Promo codes: `BLOOM10` (−10 %) and `PARA20` (−20 %).
- Delivery: `3,00 €`, free from `50,00 €` after discount, free pickup.
- Register a customer from the login screen, or use the API directly. The
  administrator account is created by the backend from `ADMIN_EMAIL` /
  `ADMIN_PASSWORD`.

## Structure

```text
lib/core/       API client, config, theme, formatters, shared widgets
lib/features/   auth, home, catalogue, product, cart, checkout, orders,
                profile, wishlist, notifications, splash
lib/models/     JSON-to-model mapping
lib/providers/  ChangeNotifier state and business calculations
test/           unit and widget tests
```
