import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/app/theme/app_theme.dart';
import 'package:nihongohub_app/features/settings/presentation/pages/legal_document_page.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('loads the localized agreement asset', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('zh'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: const LegalDocumentPage(kind: LegalDocumentKind.userAgreement),
      ),
    );
    await tester.pumpAndSettle();

    final document = tester.widget<SelectableText>(find.byType(SelectableText));
    expect(document.data, contains('NihongoHub 用户协议'));
    expect(document.data, contains('最后更新'));
  });
}
