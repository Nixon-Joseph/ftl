# Contributing to FTL

Thanks for your interest. Bug reports, test feeds that FTL gets wrong, and pull requests are all welcome.

## Setting up
- **Flutter:** the exact version pinned in the root `pubspec.yaml` (`environment: flutter:`). `flutter pub get` refuses any other version. CI uses the same pin.
- **Android SDK** with a JDK (Android Studio's bundled one is fine). Run `flutter doctor` until the Android lines are clean.

```sh
flutter pub get                  # the whole workspace
dart format .                    # formatting
flutter analyze                  # lints
(cd packages/ansybl && dart test)
(cd app && flutter test)
(cd app && flutter run)          # on a phone or emulator
```

## Layout
- `app/`: the Flutter app (`com.devpirates.ftl`).
- `packages/ansybl/`: reading and checking Ansybl feeds, in plain Dart with no Flutter, so it's reusable and its tests run in seconds.

## Rules
- **Every Ansybl version FTL ever read stays readable.** Each version has test feeds (valid and deliberately broken) in `packages/ansybl/test/fixtures/`. A change that breaks an old feed's test is a bug. Never edit or delete an existing fixture to make a change pass: add new ones.
- **No stored data is lost on update.** Every database change ships a migration and a test upgrading from each released version.
- **Android and iOS only.** Don't add desktop or web targets.
- **No proprietary dependencies:** no Firebase, Google Play Services, or closed-source analytics or crash reporting.
- **Feeds are `https://` only.**
- A pull request must pass CI: formatting, analysis, and both test suites.

## Releases
Every merge into `main` is released automatically as a signed pre-release. The branch name sets the version: merging a `feat/…` branch raises the minor version (0.2.0 → 0.3.0); any other branch (`fix/…`, `ci/…`, Dependabot) raises the patch (0.3.0 → 0.3.1). To release a particular version, such as 1.0.0, set it in `app/pubspec.yaml`: the next merge is released as exactly that.
