import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nihongohub_app/app/providers.dart';
import 'package:nihongohub_app/core/localization/app_language.dart';
import 'package:nihongohub_app/core/localization/app_language_controller.dart';
import 'package:nihongohub_app/core/storage/local_config_storage.dart';

class _FakeLocalConfigStorage extends LocalConfigStorage {
  AppLanguage? savedLanguage;

  @override
  Future<AppLanguage?> readAppLanguage() async => savedLanguage;

  @override
  Future<void> writeAppLanguage(AppLanguage language) async {
    savedLanguage = language;
  }
}

void main() {
  group('AppLanguage.fromLanguageCode', () {
    test('maps supported language tags', () {
      expect(AppLanguage.fromLanguageCode('zh'), AppLanguage.zhCN);
      expect(AppLanguage.fromLanguageCode('zh-CN'), AppLanguage.zhCN);
      expect(AppLanguage.fromLanguageCode('zh_CN'), AppLanguage.zhCN);
      expect(AppLanguage.fromLanguageCode('en-US'), AppLanguage.en);
      expect(AppLanguage.fromLanguageCode('ja_JP'), AppLanguage.ja);
    });

    test('returns null for empty or unsupported tags', () {
      expect(AppLanguage.fromLanguageCode(null), isNull);
      expect(AppLanguage.fromLanguageCode(''), isNull);
      expect(AppLanguage.fromLanguageCode('fr'), isNull);
    });
  });

  test(
    'controller starts with the supplied language and persists changes',
    () async {
      final storage = _FakeLocalConfigStorage();
      final container = ProviderContainer(
        overrides: [
          appLanguageProvider.overrideWith(
            () => AppLanguageController(AppLanguage.en, storage),
          ),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(appLanguageProvider), AppLanguage.en);

      await container.read(appLanguageProvider.notifier).select(AppLanguage.ja);

      expect(container.read(appLanguageProvider), AppLanguage.ja);
      expect(storage.savedLanguage, AppLanguage.ja);
    },
  );
}
