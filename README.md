# prv2 · UniVerse mobile

This is a separate Flutter **Android/iOS app**, not a web app. The UI
uses local demo data and does not connect to the original UniVerse repo,
its API or any account provider. No browser, `.env`, real email or app credentials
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

- Start in **Community** after sign-in. Open **Explore** for Cab Pool, Buy & Sell,
  Lost & Found, Announcements, Events and Study Resources.
- **Buy & Sell** only opens a chat. **Cab Pool** unlocks chat after approval in the
  sample organizer flow.
- Turn on **Profile → Demo admin mode** to preview announcement publishing or
  attach photos under **Explore → Events → Event photos**. Only demo admins
  see the controls; selected images stay in this preview's memory.
- Everything is demo state. Reset it under **Profile**, or restart the app.

## Project layout

- `lib/main.dart` and `lib/campus_*.dart`: Flutter UI, navigation and in-memory demo state.
- `android/` and `ios/`: Flutter-generated mobile host projects.
- `test/`: Widget flow tests.
- `CONTEXT.md`: Dated decisions and progress. `FEATURES.md`: scope inventory.

```sh
flutter analyze
flutter test
```
