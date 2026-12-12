# Checkout geolocation

The address form and the checkout screen can capture the customer's device
position. Coordinates are **optional**: the address is still valid without
them, and every failure path falls back to manual entry with a French, English
or Arabic explanation.

## Where it appears

- Checkout, delivery step: **« Utiliser ma position »** (above
  **« Ajouter une adresse »**) opens the address form and immediately asks the
  device for its position.
- Address form: the same button can be pressed again, and the captured
  position can be removed with the cross icon.
- Once captured, the form shows the coordinates and a keyless
  OpenStreetMap preview with the required attribution.

The position is sent to the API with the rest of the address and stored in
`addresses.latitude` / `addresses.longitude` (Flyway `V11`).

## Flow

| Step | Behaviour |
| --- | --- |
| Location service off | `locationServiceDisabled` message, manual entry stays available |
| Permission denied once | `locationPermissionDenied`, the app can ask again on the next tap |
| Permission denied forever | `locationPermissionDeniedForever`, the message points to browser/device settings |
| No fix within 10 s | `locationTimeout` |
| Platform without location | `locationUnsupported` |
| Any other plugin error | `locationError` |

`LocationService` (`frontend/lib/core/location/location_service.dart`)
wraps `geolocator` and returns a sealed `LocationResult`
(`LocationSuccess` or `LocationError`). Widget tests inject a fake service, so
no platform channel, permission dialog or network image is required.

## Platform setup

### Web

- The page must be served from a **secure context**: `https://` or
  `http://localhost`. `flutter run -d chrome` uses localhost, so the prompt
  works.
- The backend now sends `Permissions-Policy: camera=(), microphone=(),
  geolocation=(self)`. The page host must allow geolocation too; do not send
  `geolocation=()` on the HTML response.
- Chromium remembers a denial per origin. Reset it from the site settings
  (lock icon in the address bar) before retrying.

### Android

`android/app/src/main/AndroidManifest.xml` must declare:

```xml
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
```

`geolocator` asks for the runtime permission on first use. Without these
entries the plugin returns a permanent denial. See `docs/ANDROID.md`.

### iOS

Add `NSLocationWhenInUseUsageDescription` to `ios/Runner/Info.plist` with a
French sentence, for example
`ParaBloom utilise votre position pour préremplir l'adresse de livraison.`
No iOS build was produced for this delivery.

### Windows / macOS / Linux

`geolocator` supports these desktop targets through their native location
APIs. Desktop builds are not part of the delivery checks.

## Simulating a position

- **Chrome DevTools**: open DevTools → ⋮ → More tools → Sensors → Location,
  choose a preset (for example Paris) or type custom coordinates, then press
  « Utiliser ma position ».
- **Android emulator**: Extended controls (⋯) → Location → set latitude /
  longitude → Send. Restart the app if the plugin cached a previous state.
- **Physical Android device**: enable Location in the quick settings; accept
  the runtime permission on first use.
- **No device available**: use the widget tests below, which exercise success
  and denial without any hardware.

## Map preview

The preview is a single tile from `tile.openstreetmap.org` at zoom 14, computed
with the Web Mercator formula. It needs no API key and no map SDK. The
`© OpenStreetMap` attribution is always displayed. If the tile cannot be
loaded (offline, tests, blocked network), a neutral placeholder icon is shown
instead. For a production traffic volume, switch to a tile provider with an
explicit usage agreement or a self-hosted tile server.

## Verification

- `AddressIntegrationTest` stores, returns and range-validates coordinates and
  keeps them optional.
- `widget_test.dart` → `address geolocation` covers capture, automatic capture
  from checkout and the denied-permission message.
- Live PostgreSQL check (`V11` applied, backend on port 8081): creating and
  reading an address returned `48.8566 / 2.3522`; a latitude of `91` was
  rejected with HTTP 400; an address without coordinates returned empty
  values.
- **Not verified**: real browser prompt, Android emulator, physical device.
  The steps above are the expected flow.
