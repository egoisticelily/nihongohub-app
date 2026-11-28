# NihongoHub App

[简体中文](../zh-CN/README.zh-CN.md) | [English](../../README.md)

NihongoHub Appは、[NihongoHub](https://github.com/egoisticelily/nihongo-hub)のモバイルアプリです。FlutterとDartで開発しており、AndroidとiOSに対応しています。

現在は最初のDemo版です。開発はまだ続いています。これからのバージョンで、機能や画面の一部が変わることがあります。

## 現在使える機能

**以下はアプリの機能です。サーバー側の機能は含みません。**

- **単語と単語帳の管理：** ユーザーは自分で単語や単語帳を追加して管理できます。
- **選択肢を使わない日本語の練習：** 選択肢から選ぶのではなく、漢字やかなを手書きで入力して答えることができます。

## ダウンロードとインストール

このプロジェクトでは、GitHub Releasesでアプリのファイルを公開します。

[GitHub Releasesを見る](https://github.com/egoisticelily/nihongohub-app/releases)

- **Android：** 自分の端末に合ったAPKファイルをダウンロードして、インストールしてください。
- **iOS：** 署名されていないIPAファイルをダウンロードできます。インストールする前に、自分で署名する必要があります。

自分の端末に合ったファイルを選んでください。iOSでは、アプリの署名とサイドロードに対応したツールが必要です。このプロジェクトでは、開発者による署名サービスを提供していません。

## アプリを使う前に

NihongoHub Appを使うには、NihongoHubのサーバーが必要です。

使う前に、次のものを準備してください。

1. 正常に使えるNihongoHubサーバー
2. サーバーにログインできるアカウント
3. アプリに設定するサーバーのアドレス

このリポジトリにはサーバーのプログラムはありません。また、公開サーバーも提供していません。ユーザーは自分でサーバーを用意するか、利用できる別の対応サーバーを使う必要があります。

サーバーのプロジェクト：[NihongoHub](https://github.com/egoisticelily/nihongo-hub)

## 現在の制限

- 現在は、管理者アカウントを1つだけ使えます。
- 単語の練習は現在、アプリ内で行います。練習の結果はサーバーに保存されません。また、練習の集計機能もありません。
- このバージョンは最初のDemo版です。正式な安定版ではありません。

## メインプロジェクトとの関係

NihongoHub Appは、メインプロジェクトNihongoHubの独立したモバイルアプリです。HTTP APIを使って、メインプロジェクトのサーバーと通信します。

このリポジトリにはモバイルアプリのみがあります。サーバーは含まれていません。アプリとサーバーは別々に開発・管理しています。ユーザーは利用できるサーバーのアドレスを設定する必要があります。

## 使用技術

- **開発フレームワーク：** Flutter / Dart
- **状態管理：** Riverpod
- **画面移動：** GoRouter
- **ネットワーク通信：** Dio
- **データの保存：** flutter_secure_storage、shared_preferences
- **手書き認識：** Google ML Kit Digital Ink Recognition
- **多言語対応：** Flutter gen_l10n / ARB（現在、簡体字中国語・英語・日本語に対応）

## 問題や提案

問題を報告したい場合や、新しい機能を提案したい場合は、GitHub Issuesから送信できます。

[問題や提案を送る](https://github.com/egoisticelily/nihongohub-app/issues)

## ライセンス

このプロジェクトは[MIT License](../../LICENSE)のもとで公開されています。