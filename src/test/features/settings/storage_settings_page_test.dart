import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/app/providers.dart';
import 'package:nihongohub_app/app/theme/app_theme.dart';
import 'package:nihongohub_app/features/settings/presentation/pages/storage_settings_page.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';
import 'package:nihongohub_app/services/diagnostics/error_report_service.dart';

class _FakeErrorReportService extends ErrorReportService {
  _FakeErrorReportService(this.files);

  final List<AppLogFileInfo> files;

  @override
  Future<List<AppLogFileInfo>> scanLogFiles() async => files;
}

Widget _buildPage(ErrorReportService service) {
  return ProviderScope(
    overrides: [errorReportServiceProvider.overrideWithValue(service)],
    child: MaterialApp(
      theme: AppTheme.light,
      locale: const Locale('zh'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: const StorageSettingsPage(),
    ),
  );
}

void main() {
  late Directory tempDirectory;
  late File logFile;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'nihongohub_storage_test_',
    );
    logFile = File('${tempDirectory.path}/session_test.log');
    await logFile.writeAsString('test log');
  });

  tearDown(() async {
    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  testWidgets('shows export actions for each log and for all logs', (
    tester,
  ) async {
    final info = AppLogFileInfo(
      file: logFile,
      name: 'session_test.log',
      sizeBytes: 8,
      modifiedAt: DateTime.utc(2026, 11, 28),
    );

    await tester.pumpWidget(_buildPage(_FakeErrorReportService([info])));
    await tester.pump();
    await tester.pump();

    expect(find.text('session_test.log'), findsOneWidget);
    expect(find.byTooltip('导出全部'), findsOneWidget);
    expect(find.byTooltip('导出日志'), findsOneWidget);
    expect(find.byIcon(Icons.share_rounded), findsNWidgets(2));
  });

  testWidgets('disables export all when there are no logs', (tester) async {
    await tester.pumpWidget(_buildPage(_FakeErrorReportService([])));
    await tester.pump();
    await tester.pump();

    expect(find.text('暂无日志文件'), findsOneWidget);
    final exportButton = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.share_rounded).first,
    );
    expect(exportButton.onPressed, isNull);
  });
}
