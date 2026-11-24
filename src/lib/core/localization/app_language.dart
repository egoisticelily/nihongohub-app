import 'package:material_ui/material_ui.dart';

/// Languages the app is designed to support.
///
/// Only [zhCN] is enabled for now. [en] and [ja] reserve the future
/// localization entry points; no translations are provided yet.
enum AppLanguage {
  zhCN('zh', 'CN'),
  en('en', null),
  ja('ja', null);

  const AppLanguage(this.languageCode, this.countryCode);

  final String languageCode;
  final String? countryCode;

  Locale get locale {
    final code = countryCode;
    return code == null ? Locale(languageCode) : Locale(languageCode, code);
  }

  bool get isSupported => this == AppLanguage.zhCN;

  static const AppLanguage current = AppLanguage.zhCN;
}
