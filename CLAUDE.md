# CLAUDE.md — FTL code repository

FTL is an open-source Flutter reader for Ansybl feeds (Android first, iOS later). See `README.md` and `CONTRIBUTING.md`.

- **Planning docs:** if `docs/` exists (a gitignored symlink to the planning vault), read `docs/CLAUDE.md` and `docs/00 - FTL Overview.md` first. Decisions there (D-numbers) are settled; don't reopen them without a new reason.
- **Layout:** pub workspace. `app/` is the Flutter app; `packages/ansybl/` is plain Dart (no Flutter, no I/O besides an injected `http.Client`).
- **Flutter version:** pinned only in the root `pubspec.yaml` (`environment: flutter:`).
- **Checks before committing:** `dart format .`, `flutter analyze`, `dart test` in `packages/ansybl`, `flutter test` in `app`.
- **Never** edit or delete an existing test fixture to make a change pass; never drop support for an Ansybl version; never add desktop or web platforms; never add proprietary dependencies.
- Two kinds of version: *Ansybl 1.0 / 1.1* is the feed format; *FTL 0.1.0 / 1.0.0* is the app. Don't mix them up.
