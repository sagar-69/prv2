# prv2 · UniVerse mobile

This is a separate Flutter **Android/iOS app**, not a web app. The first UI
flow uses local demo data and does not connect to the original UniVerse repo,
its API or any account provider. No browser, `.env`, real email or credentials
are needed. The app name on the device is **UniVerse**; the repo/project is **prv2**.

## Run on a Mac

Use Flutter **3.44.0** (see `.fvmrc`). Run everything here from the `prv2` folder.

1. **iOS Simulator:** Install and finish setting up Xcode and an iOS simulator runtime, then run `open -a Simulator`.
2. **Android Emulator:** Install Android Studio/Android SDK and start an Android virtual device. You can also connect an Android phone with USB debugging enabled.
3. Select the mobile device printed by Flutter:

```sh
flutter doctor -v
flutter pub get
flutter devices
flutter run -d <device-id>
```

Replace `<device-id>` with the identifier shown by `flutter devices`.
For a physical iPhone instead, select an Apple signing team under the Runner
project in Xcode; do not share signing credentials. To build an Android debug APK
locally, with the Android SDK configured, run `flutter build apk --debug`.

Preview account: `student@campus.example`, demo code `123456`.
Try **Community → Explore → Cab Pool → Request a seat**. Switch to the demo
organizer to approve or decline, then return to the ride. Chat unlocks after
approval. The OTP, requests and messages stay in the app until reset/exit.

## Project layout

- `lib/main.dart`: Flutter UI, navigation and in-memory demo state.
- `android/` and `ios/`: Flutter-generated mobile host projects.
- `test/`: Widget flow tests.
- `CONTEXT.md`: Dated decisions and progress. `FEATURES.md`: scope inventory.

```sh
flutter analyze
flutter test
```
