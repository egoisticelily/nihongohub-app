# Contributing

NihongoHub App is built with Flutter and Dart. Contributions are welcome through GitHub issues and pull requests.

## Requirements

- Use a Flutter SDK that satisfies `src/pubspec.yaml` (currently Dart 3.14 and Flutter 3.50.1).
- Run commands from the `src/` directory.
- For iOS builds, enable Swift Package Manager because the ML Kit plugin has no podspec:

```bash
flutter config --enable-swift-package-manager
```

## Before opening a pull request

Run:

```bash
dart format .
flutter analyze
flutter test
```

Some test files are placeholders and do not define `main`. If `flutter test` fails while loading them, run the test files relevant to your change explicitly.

## Guidelines

- Keep changes focused on one topic.
- Follow the existing code style and architecture.
- Update user-facing text in `lib/l10n/app_zh.arb`, `app_en.arb`, and `app_ja.arb`, then run `flutter gen-l10n`.
- Do not edit generated localization files by hand.
- Do not commit secrets, signing files, local configuration, keystores, provisioning profiles, or build output.
- Describe what changed, why it changed, and how it was tested in the pull request.
- Update documentation when behavior or setup changes.

## Reporting bugs and requesting features

Use the GitHub issue templates. For security issues, follow `SECURITY.md` instead of opening a public issue.
