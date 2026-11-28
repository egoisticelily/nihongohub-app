# NihongoHub App

[简体中文](../zh-CN/README.zh-CN.md) | [English](../../README.md)

NihongoHub Appは、[NihongoHub](https://github.com/egoisticelily/nihongo-hub)のモバイルアプリです. FlutterとDartで開発しており、AndroidとiOSに対応しています

現在は開発の初期段階です. 最初の使えるデモ版を完成させるために、開発を進めています

## 現在実装されている機能

**以下はアプリの開発状況です. サーバー側の開発状況は含みません**

- **単語と単語帳の保存・管理・表示**
- **単語の簡単なテスト（テスト結果の保存と集計は、まだ実装されていません）**

## メインプロジェクトとの関係

NihongoHub Appは、メインプロジェクトNihongoHubの独立したモバイルアプリです. メインプロジェクトのサーバーと一緒に使用します

このリポジトリにはモバイルアプリのみがあります. サーバーは含まれておらず、公開サーバーも提供していません 

ユーザーは利用できるNihongoHubサーバーのアドレスを自分で設定する必要があります 

## 使用技術

- **開発フレームワーク：** Flutter / Dart
- **状態管理：** Riverpod
- **画面移動：** GoRouter
- **ネットワーク通信：** Dio
- **データの保存：** flutter_secure_storage, shared_preferences
- **手書き認識：** Google ML Kit Digital Ink Recognition
- **多言語対応：** Flutter gen_l10n / ARB（現在、簡体字中国語・英語・日本語に対応）

## ライセンス

本プロジェクトは[MIT License](../../LICENSE)のもとで公開されています 