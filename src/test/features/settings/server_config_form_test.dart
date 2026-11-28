import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/app/theme/app_theme.dart';
import 'package:nihongohub_app/data/models/server/server_config.dart';
import 'package:nihongohub_app/features/settings/presentation/widgets/server_config_form.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../helpers/test_doubles.dart';

Widget _buildForm() {
  return MaterialApp(
    theme: AppTheme.light,
    locale: const Locale('zh'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    home: Scaffold(
      body: SingleChildScrollView(
        child: ServerConfigForm(
          initialConfig: const ServerConfig(host: 'example.com'),
          configService: FakeServerConfigService(),
        ),
      ),
    ),
  );
}

SegmentedButton<bool> _protocolButton(WidgetTester tester) {
  return tester.widget<SegmentedButton<bool>>(
    find.byType(SegmentedButton<bool>),
  );
}

void main() {
  testWidgets('defaults to HTTPS', (tester) async {
    await tester.pumpWidget(_buildForm());
    await tester.pumpAndSettle();

    expect(_protocolButton(tester).selected, <bool>{true});
  });

  testWidgets('warns before enabling HTTP and keeps HTTPS on cancel', (
    tester,
  ) async {
    await tester.pumpWidget(_buildForm());
    await tester.pumpAndSettle();

    await tester.tap(find.text('HTTP'));
    await tester.pumpAndSettle();

    expect(find.text('使用 HTTP 连接？'), findsOneWidget);
    expect(find.text('仍使用 HTTP'), findsOneWidget);

    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();

    expect(_protocolButton(tester).selected, <bool>{true});
    expect(find.text('使用 HTTP 连接？'), findsNothing);
  });

  testWidgets('switches to HTTP after the risk dialog is confirmed', (
    tester,
  ) async {
    await tester.pumpWidget(_buildForm());
    await tester.pumpAndSettle();

    await tester.tap(find.text('HTTP'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('仍使用 HTTP'));
    await tester.pumpAndSettle();

    expect(_protocolButton(tester).selected, <bool>{false});
    expect(find.text('HTTP 为明文传输，仅建议在本地或测试环境使用。'), findsOneWidget);
  });
}
