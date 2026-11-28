# NihongoHub App

[简体中文](docs/zh-CN/README.zh-CN.md) | [日本語](docs/ja-JP/README.ja.md)

NihongoHub App is the companion mobile application for [NihongoHub](https://github.com/egoisticelily/nihongo-hub), built with Flutter and Dart for Android and iOS.

The project is currently in its early development stage. We are working on the first usable demo.

## Implemented Features

**The following describes the progress of the app only and does not include the backend.**

- **Saving, managing, and viewing vocabulary and vocabulary notebooks**
- **Basic vocabulary quizzes (saving and statistics for quiz results are not implemented yet)**

## Relationship to the Main Project

NihongoHub App is a standalone mobile client for the main NihongoHub project and works with its backend.

This repository contains only the mobile application. It does not include a backend or provide a public server.

Users need to configure the address of a working NihongoHub server.

## Technology Stack

- **Framework:** Flutter / Dart
- **State Management:** Riverpod
- **Routing:** GoRouter
- **Networking:** Dio
- **Local Storage:** flutter_secure_storage, shared_preferences
- **Handwriting Recognition:** Google ML Kit Digital Ink Recognition
- **Localization:** Flutter gen_l10n / ARB, currently supporting Simplified Chinese, English, and Japanese

## License

This project is licensed under the [MIT License](LICENSE).