import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/app/providers.dart';
import 'package:nihongohub_app/app/theme/app_theme.dart';
import 'package:nihongohub_app/core/app_info/app_info.dart';
import 'package:nihongohub_app/core/storage/local_config_storage.dart';
import 'package:nihongohub_app/features/settings/presentation/pages/about_page.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

class _FakeConfigStorage extends LocalConfigStorage {
  bool developerMode = false;

  @override
  Future<bool> readDeveloperMode() async => developerMode;

  @override
  Future<void> writeDeveloperMode(bool enabled) async {
    developerMode = enabled;
  }
}

Widget _buildAbout(_FakeConfigStorage storage) {
  return ProviderScope(
    overrides: [
      localConfigStorageProvider.overrideWithValue(storage),
      appInfoProvider.overrideWith(
        (ref) async => const AppInfo(version: '9.9.9', buildNumber: '42'),
      ),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      locale: const Locale('zh'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: const AboutPage(),
    ),
  );
}

void main() {
  testWidgets(
    'seven version taps enable and the button disables developer mode',
    (tester) async {
      final storage = _FakeConfigStorage();
      await tester.pumpWidget(_buildAbout(storage));
      await tester.pumpAndSettle();

      expect(find.textContaining('版本 9.9.9'), findsOneWidget);
      expect(find.text('测试所有内容'), findsNothing);

      final version = find.byKey(const ValueKey('about-version'));
      for (var index = 0; index < 7; index++) {
        await tester.tap(version);
        await tester.pump();
      }
      await tester.pumpAndSettle();

      expect(storage.developerMode, isTrue);
      expect(find.text('测试所有内容'), findsOneWidget);
      expect(find.text('关闭开发者模式'), findsOneWidget);

      await tester.ensureVisible(find.text('关闭开发者模式'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('关闭开发者模式'));
      await tester.pumpAndSettle();

      expect(storage.developerMode, isFalse);
      expect(find.text('测试所有内容'), findsNothing);
      expect(find.text('关闭开发者模式'), findsNothing);
    },
  );
}
