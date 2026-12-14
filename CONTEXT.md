# prv2 context and timeline

| Time (IST) | What happened |
| --- | --- |
| 2026-12-15 00:28 IST | Agreed that UI work must stay separate from the existing UniVerse app and repository work. |
| 2026-12-15 00:55 IST | Sagar clarified that the target is a mobile app, not the browser preview, and requested a new repository named `prv2`. |
| 2026-12-15 00:58 IST | Generated Android and iOS targets with Flutter 3.44.0. Carried over the first UI flow, set the app name to UniVerse, and added Fresh Emerald launcher icons. No web target or backend integration. |
| 2026-12-15 00:59 IST | Verified Dart formatting, Flutter analysis, and all four UI widget tests. Android APK build requires an Android SDK; iOS device/simulator build was not run on this Linux machine. |

| 2026-12-15 01:51 IST | Sagar authorized GitHub access for the private `sagar-69/prv2` repository. Prepared the native starter for publication there, with no changes to the existing UniVerse repo. |

| 2026-12-15 02:06 IST | Expanded the Android/iOS frontend in `prv2` with interactive Community, Anonymous Rooms, Buy & Sell, Lost & Found, Announcements, Events and Study Resources. Connected core tabs, search, notifications and additional Cab Pool screens. |

| 2026-12-15 02:08 IST | Flutter analysis and all 11 widget tests passed. The Android-targeted Flutter bundle compiled; an APK remains unverified because this environment has no Android SDK. iOS runtime checks still need a Mac or device. |

## Scope and decisions

- Keep all new work in `prv2`. Do not modify the existing UniVerse repository or browser-preview branch.
- Use real Flutter widgets and local demo state while the UI is being reviewed. Never pass demo OTP or role switching off as real authentication or authorization.
- The signed-in destination is Community; other campus modules appear under Explore. Cab Pool was the first implementation slice; the other Explore modules now have interactive main flows.
- A request does not reserve a seat. Organizer approval confirms the seat and unlocks local ride chat. No in-app payment or dispatch.
- Review on a mobile simulator or device before integrating any live services. Record future implementations and verification here and in [FEATURES.md](FEATURES.md).

- Event photo selection uses Flutter’s [image_picker](https://pub.dev/packages/image_picker). Demo admin mode gates the UI only. Picked images stay in memory; there is no cloud upload.
