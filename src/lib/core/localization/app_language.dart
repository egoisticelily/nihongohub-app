import 'package:material_ui/material_ui.dart';

/// Languages the app can display.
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

  static const AppLanguage defaultLanguage = AppLanguage.zhCN;

  static AppLanguage? fromLanguageCode(String? code) {
    final normalized = code?.trim().toLowerCase();
    if (normalized == null || normalized.isEmpty) {
      return null;
    }

    return switch (normalized.split(RegExp('[-_]')).first) {
      'zh' => AppLanguage.zhCN,
      'en' => AppLanguage.en,
      'ja' => AppLanguage.ja,
      _ => null,
    };
  }
}
