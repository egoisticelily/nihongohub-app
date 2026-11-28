import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/app/providers.dart';
import 'package:nihongohub_app/app/theme/app_theme.dart';
import 'package:nihongohub_app/core/localization/app_language.dart';
import 'package:nihongohub_app/core/localization/app_language_controller.dart';
import 'package:nihongohub_app/core/storage/local_config_storage.dart';
import 'package:nihongohub_app/features/settings/presentation/pages/language_settings_page.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

class _FakeLocalConfigStorage extends LocalConfigStorage {
  AppLanguage? savedLanguage;

  @override
  Future<void> writeAppLanguage(AppLanguage language) async {
    savedLanguage = language;
  }
}

class _LanguageHost extends ConsumerWidget {
  const _LanguageHost();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      theme: AppTheme.light,
      locale: ref.watch(appLanguageProvider).locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: const LanguageSettingsPage(),
    );
  }
}

void main() {
  testWidgets('switches the interface language and saves the choice', (
    tester,
  ) async {
    final storage = _FakeLocalConfigStorage();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appLanguageProvider.overrideWith(
            () => AppLanguageController(AppLanguage.zhCN, storage),
          ),
        ],
        child: const _LanguageHost(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('语言'), findsOneWidget);
    expect(find.text('当前界面语言'), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Current app language'), findsOneWidget);
    expect(storage.savedLanguage, AppLanguage.en);

    await tester.tap(find.text('日本語'));
    await tester.pumpAndSettle();

    expect(find.text('言語'), findsOneWidget);
    expect(find.text('今の表示言語'), findsOneWidget);
    expect(storage.savedLanguage, AppLanguage.ja);
  });
}
