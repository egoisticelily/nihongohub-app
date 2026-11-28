# Changelog

All notable changes to this project are documented in this file.

## [0.0.1-beta] - 2026-11-28

First beta release. The build version is `0.0.1+1`; `-beta` is the release label because iOS requires a numeric `CFBundleShortVersionString`.

### Added

- Account login, stored token sessions, heartbeat validation, server configuration, and server switching.
- Notebook and word management, global word search, and word-to-notebook associations.
- Batch word operations: delete, add to another notebook, and remove from the current notebook, with per-item results and error logs.
- Local practice with notebook/word scope selection, kana-kanji and meaning-kana directions, four question types, built-in kana and numeric accent keyboards, and handwriting input via ML Kit.
- Simplified Chinese, English, and Japanese UI with in-app language switching.
- About page with version, copyright, user agreement, privacy notice, and open-source licenses.
- Developer mode with a full self-test and an exportable standalone report.
- Persistent error logging with severity, server/user context, rotation, in-app viewing, deletion, and export.
- iOS project configuration for iOS 18 and arm64, including SwiftPM, Keychain entitlements, and local network permission.
- GitHub Actions workflow for building an unsigned iOS IPA.
- Android release builds are generated unsigned and are intended to be signed separately before distribution.

### Changed

- Changing the server now clears the stored token and requires a new sign-in.
- Server setup defaults to HTTPS and shows a risk confirmation before enabling HTTP.
- Password saving is opt-in on the login page; the preference is persisted and disabling it clears saved credentials.
- Android and iOS use the application ID `io.github.tsukasasakuraochi.nihongohub` and the display name `NihongoHub`.

### Fixed

- Android release startup crash caused by R8 stripping WorkManager and ML Kit classes.
- Handwriting canvas rendering and stroke quality issues.
- Practice scope selection and choice-question confirmation behavior.
- Localization fallback and log rotation issues found during development.

### Security

- Keychain data left after an iOS uninstall is cleared on a detected fresh install, with protection for existing installations.
- Error logs do not include passwords, tokens, or request bodies. Exported logs contain server and user identifiers; review them before sharing.

### Known limitations

- iOS has been built and tested on a physical device with developer-mode API checks and basic usage tests. Comprehensive regression testing has not yet been completed.
- Android APKs are signed separately before distribution. The iOS IPA is distributed unsigned and must be signed by users before installation.
- go_router deep-link and tab-back-stack regression testing is still pending.
