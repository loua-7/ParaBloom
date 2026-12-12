# Android

## What was fixed in the project
`frontend/android/app/src/main/AndroidManifest.xml` now declares:
- `INTERNET` (release builds had no network access: the template only grants it in debug)
- `ACCESS_COARSE_LOCATION` / `ACCESS_FINE_LOCATION` (the "Utiliser ma position" button)
- `usesCleartextTraffic="true"` (the demo API is plain http; Android blocks http by default)
- app name `ParaBloom`

## One-time machine setup
1. Install Android Studio. Open **More actions > SDK Manager > SDK Tools** and tick
   **Android SDK Command-line Tools (latest)**, then Apply.
2. `flutter doctor --android-licenses` and answer `y` to everything.
3. `flutter doctor -v` must show a green Android toolchain.
4. Android Studio > **Device Manager > Create device** (a Pixel), start it.

## Run on the emulator
Start the backend first, then:
```powershell
cd frontend
flutter run
```
The emulator reaches your PC through `http://10.0.2.2:8080` (set once in
`frontend/lib/core/config/app_config.dart`).

## Run on a real phone
1. Phone and PC on the same Wi-Fi, USB debugging ON.
2. Find the PC address with `ipconfig` (for example 192.168.1.20).
3. Allow port 8080 in the Windows firewall (or answer "Allow" when Windows asks).
4. `flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8080`

## Build the APK
```powershell
.\scripts\build-apk.ps1
```
Result: `frontend\build\app\outputs\flutter-apk\app-release.apk`
(signed with the debug key: fine for a demo, not for the Play Store).
For an APK that talks to a PC on the network, add `--dart-define=API_BASE_URL=http://<pc-ip>:8080`
to the `flutter build apk --release` command.

## Limits
- iOS cannot be built on Windows (needs a Mac and Xcode); the Dart code is the same.
- Native push notifications are not implemented on Android: the app shows in-app notifications
  (browser notifications only on web). Real push needs Firebase Cloud Messaging.
- The launcher icon is still the Flutter default. Optional: add `flutter_launcher_icons`
  with `assets/images/logo.png`.
