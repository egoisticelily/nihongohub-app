import '../../../../core/localization/app_language.dart';
import '../../../../l10n/generated/app_localizations.dart';

String languageDisplayName(AppLocalizations l10n, AppLanguage language) {
  return switch (language) {
    AppLanguage.zhCN => l10n.languageChinese,
    AppLanguage.en => l10n.languageEnglish,
    AppLanguage.ja => l10n.languageJapanese,
  };
}
