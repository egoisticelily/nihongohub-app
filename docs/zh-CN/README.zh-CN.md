# NihongoHub App

[English](../../README.md) | [日本語](../ja-JP/README.ja.md)

NihongoHub App 是 [NihongoHub](https://github.com/egoisticelily/nihongo-hub) 项目的配套移动端应用. 使用 Flutter 与 Dart 开发. 支持 Android 与 iOS 平台

项目目前处于初版 Demo 阶段. 仍在持续开发中. 部分功能和界面可能在后续版本中发生变化

## 目前已实现的功能

**以下仅介绍 App 客户端的功能，不包含服务端功能**

- **单词与单词本管理：** 用户可以自行添加和管理单词与单词本
- **非选择式日语练习：** 用户可通过手写输入汉字或假名作答 而不是从选项中选择

## 下载与安装

本项目通过 GitHub Releases 发布应用安装包

[前往 GitHub Releases 下载](https://github.com/egoisticelily/nihongohub-app/releases)

- **Android：** 下载对应版本的 APK 文件并安装
- **iOS：** 下载未签名的 IPA 文件. 需要用户自行完成签名后安装

**系统要求：**
- Android 12（API 31）或更高版本
- iOS 18.0 或更高版本

请根据设备平台选择对应的安装包. iOS 安装需要使用支持侧载的签名工具. 本项目不提供开发者签名服务

## 使用前准备

NihongoHub App 需要配合 NihongoHub 服务端使用

使用前需要准备：

1. 一个可正常访问的 NihongoHub 服务端
2. 一个可用于登录的服务端账号
3. 在 App 中配置对应的服务端地址

本项目不包含服务端程序 也不提供公共服务器. 用户需要自行部署或使用其他可用的兼容服务端

公网访问的服务端建议使用 HTTPS. HTTP 仅建议用于可信的本地网络或测试环境

服务端项目：[NihongoHub](https://github.com/egoisticelily/nihongo-hub)

## 已知限制

- 目前仅支持单管理员账号模式
- 单词练习目前在客户端本地执行. 练习结果尚未保存至服务端，也没有练习统计功能
- 当前版本属于初版 Demo. 尚不代表正式稳定版本

## 与主项目的关系

NihongoHub App 是主项目 NihongoHub 的独立移动端客户端，通过 HTTP API 与主项目后端通信

本仓库仅包含移动端应用 不包含后端服务. App 与后端分别维护. 用户需要自行配置可用的服务端地址

## 技术栈

- **开发框架：** Flutter / Dart
- **状态管理：** Riverpod
- **路由管理：** GoRouter
- **网络请求：** Dio
- **本地存储：** flutter_secure_storage、shared_preferences
- **手写识别：** Google ML Kit Digital Ink Recognition
- **本地化：** Flutter gen_l10n / ARB，目前支持简体中文、英语和日语

## 问题反馈

遇到问题或希望提出功能建议 可以通过 GitHub Issues 提交：

[提交问题或建议](https://github.com/egoisticelily/nihongohub-app/issues)

## 许可证

本项目采用 [MIT License](../../LICENSE)