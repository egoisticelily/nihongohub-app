import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/app/providers.dart';
import 'package:nihongohub_app/app/theme/app_theme.dart';
import 'package:nihongohub_app/data/models/auth/auth_session.dart';
import 'package:nihongohub_app/data/models/notebook/notebook.dart';
import 'package:nihongohub_app/data/models/word/word.dart';
import 'package:nihongohub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:nihongohub_app/features/practice/presentation/pages/practice_scope_page.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../helpers/test_doubles.dart';

class _SessionAuthController extends AuthController {
  _SessionAuthController(this.session);

  final AuthSession session;

  @override
  AuthState build() => AuthState.authenticated(session);
}

void main() {
  final session = AuthSession(
    token: 'token',
    userId: 1,
    userType: 'user',
    expiresAt: DateTime.utc(2099),
    serverIdentity: 'https://example.com:443',
  );

  testWidgets('cancelling a whole notebook clears its words', (tester) async {
    final notebooks = [
      const Notebook(id: 10, name: 'N2'),
      const Notebook(id: 11, name: '全部单词'),
    ];
    final words = [
      const Word(id: 1, kana: 'あ', meaning: 'a'),
      const Word(id: 2, kana: 'い', meaning: 'i'),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(
            () => _SessionAuthController(session),
          ),
          vocabularyNotebookServiceProvider.overrideWithValue(
            FakeVocabularyNotebookService(notebooks: notebooks),
          ),
          wordServiceProvider.overrideWithValue(FakeWordService(words: words)),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('zh'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: const PracticeScopePage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('整本选择'), findsNWidgets(2));
    await tester.tap(find.text('整本选择').first);
    await tester.pumpAndSettle();

    // Selecting the first notebook covers every word, but the second notebook
    // must not be marked as whole-selected as a side effect.
    expect(find.text('取消整本'), findsOneWidget);
    expect(find.text('整本选择'), findsOneWidget);
    expect(find.text('已选 2 个单词'), findsOneWidget);

    await tester.tap(find.text('取消整本'));
    await tester.pumpAndSettle();
    expect(find.text('整本选择'), findsNWidgets(2));
    expect(find.text('已选 0 个单词'), findsOneWidget);
  });
}
