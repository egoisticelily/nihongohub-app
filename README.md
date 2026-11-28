# NihongoHub App

[简体中文](docs/zh-CN/README.zh-CN.md) | [日本語](docs/ja-JP/README.ja.md)

NihongoHub App is the companion mobile application for the [NihongoHub](https://github.com/egoisticelily/nihongo-hub) project. It is built with Flutter and Dart and supports Android and iOS.

The project is currently at its initial Demo stage and is still under development. Some features and parts of the user interface may change in future versions.

## Implemented Features

**The following describes the features of the App only. It does not include server-side features.**

- **Vocabulary and Vocabulary Notebook Management:** Users can add and manage their own words and vocabulary notebooks.
- **Japanese Practice Without Multiple-Choice Questions:** Users can also answer by handwriting kanji or kana, rather than selecting from multiple-choice options.

## Download and Installation

This project distributes application packages through GitHub Releases.

[Go to GitHub Releases](https://github.com/egoisticelily/nihongohub-app/releases)

- **Android:** Download and install the APK file for your device.
- **iOS:** Download the unsigned IPA file. You need to sign it yourself before installation.

**System Requirements:**
- Android 12 (API 31) or later
- iOS 18.0 or later

Choose the package for your device. iOS installation requires a tool that supports sideloading and app signing. This project does not provide a developer signing service.

## Before You Use the App

NihongoHub App requires a NihongoHub server.

Before using the App, you need:

1. A working NihongoHub server.
2. An account that can log in to the server.
3. The server address configured in the App.

This repository does not include the server program or provide a public server. Users need to deploy their own server or use another compatible server.

For servers accessed over the public internet, use HTTPS. HTTP is recommended only for trusted local networks or testing.

Server project: [NihongoHub](https://github.com/egoisticelily/nihongo-hub)

## Known Limitations

- Currently, only a single administrator account is supported.
- Vocabulary practice currently runs locally in the App. Practice results are not saved to the server, and there are no practice statistics.
- This is an initial Demo version and should not be considered a stable release.

## Relationship to the Main Project

NihongoHub App is an independent mobile client for the main NihongoHub project. It communicates with the backend through an HTTP API.

This repository contains only the mobile application and does not include the backend service. The App and backend are maintained separately. Users need to configure a compatible server address.

## Technology Stack

- **Framework:** Flutter / Dart
- **State Management:** Riverpod
- **Routing:** GoRouter
- **Networking:** Dio
- **Local Storage:** flutter_secure_storage, shared_preferences
- **Handwriting Recognition:** Google ML Kit Digital Ink Recognition
- **Localization:** Flutter gen_l10n / ARB, currently supporting Simplified Chinese, English, and Japanese

## Feedback

To report a problem or suggest a feature, you can submit an issue through GitHub Issues:

[Submit an Issue or Suggestion](https://github.com/egoisticelily/nihongohub-app/issues)

## License

This project is licensed under the [MIT License](LICENSE).