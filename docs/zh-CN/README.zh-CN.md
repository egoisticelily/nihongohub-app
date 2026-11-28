# NihongoHub App

[English](../../README.md) | [日本語](../ja-JP/README.ja.md)

NihongoHub App 是 [NihongoHub](https://github.com/egoisticelily/nihongo-hub) 项目的配套移动端应用 使用 Flutter 与 Dart 开发 面向 Android 与 iOS 平台

项目目前处于初步开发阶段 正在完善首个可用 Demo

## 目前已实现的功能

**以下仅介绍 App 客户端的开发进度 不包含服务端进度**

- **单词与单词本的保存 管理与查看**
- **单词的简单测验（暂未实现测验结果的保存与统计）**

## 与主项目的关系

NihongoHub App 是主项目 NihongoHub 的独立移动端客户端 与主项目后端配合使用

本仓库仅包含移动端应用 不包含后端服务 也不提供公共服务器

用户需要自行配置可用的 NihongoHub 服务端地址

## 技术栈

- **开发框架：** Flutter / Dart
- **状态管理：** Riverpod
- **路由管理：** GoRouter
- **网络请求：** Dio
- **本地存储：** flutter_secure_storage,shared_preferences
- **手写识别：** Google ML Kit Digital Ink Recognition
- **本地化：** Flutter gen_l10n / ARB 目前支持简体中文 英语和日语

## 许可证

本项目采用 [MIT License](../../LICENSE)