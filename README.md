# Onetapp Mobile

Flutter app for Onetapp — mobile client with NFC support and backend integration.

## Features
- NFC business card support (read/write NDEF tags)
- Auth and profile screens
- Analytics and settings views
- REST API client for the Onetapp backend

## Requirements
- Flutter SDK (3.x+)
- Android Studio or Xcode toolchain
- Dart 3.x
- Optional: Firebase config if you use push or analytics

## Quick start
```bash
# from the repo root
flutter pub get
flutter run
```

## Android setup
- Min SDK and Gradle settings are managed under `android/`.
- To test NFC:
  - Use a device with NFC (emulators don’t support NFC)
  - Ensure NFC is enabled in system settings

## iOS setup
- Open `ios/Runner.xcworkspace` in Xcode for signing.
- Real device required for NFC testing (NFC not available on Simulator).

## NFC notes
- Writing a tag: store a short URL (recommended) or contact card using NDEF.
- Reading a tag: the app can scan and open profile links.
- iOS: tag read/write is supported for NDEF; card emulation is not allowed.
- Android: tag read/write supported; Host Card Emulation (HCE) possible with native service.

## Environment
If the app uses a backend, configure API base URL in `lib/services/api_client.dart` or an `.env` solution as appropriate.

## Build
```bash
# Android debug
flutter build apk

# iOS (requires macOS + Xcode)
flutter build ipa
```

## Project structure
- `lib/` Dart source (screens, widgets, services)
- `android/`, `ios/`, `macos/`, `linux/`, `windows/`, `web/` platform targets
- `assets/` images and static files

## Contributing
1. Create a branch
2. Make changes with clear commit messages
3. Open a pull request

## License
Proprietary — All rights reserved unless otherwise noted.
