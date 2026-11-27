import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/app/theme/app_theme.dart';
import 'package:nihongohub_app/data/models/word/word.dart';
import 'package:nihongohub_app/features/practice/presentation/pages/practice_session_page.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';
import 'package:nihongohub_app/services/practice/models/practice_question.dart';
import 'package:nihongohub_app/services/practice/models/practice_session.dart';

void main() {
  testWidgets('a choice is confirmed before feedback and the next button', (
    tester,
  ) async {
    const word = Word(id: 1, kana: 'にほん', meaning: '日本', akusennto: 2);
    final session = PracticeSession(
      questions: const [
        PracticeQuestion(
          word: word,
          type: PracticeQuestionType.kanaToMeaning,
          choices: [
            PracticeChoice(id: 0, label: '日本', isCorrect: true),
            PracticeChoice(id: 1, label: '中国', isCorrect: false),
          ],
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('zh'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: PracticeSessionPage(session: session),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('确定'), findsOneWidget);
    expect(find.text('回答正确'), findsNothing);
    expect(find.text('回答错误'), findsNothing);

    await tester.tap(find.text('日本'));
    await tester.pumpAndSettle();

    // Selecting alone must not reveal the answer.
    expect(find.text('回答正确'), findsNothing);
    expect(find.text('确定'), findsOneWidget);

    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();

    expect(find.text('回答正确'), findsOneWidget);
    expect(find.text('下一题'), findsOneWidget);
    expect(find.text('确定'), findsNothing);
  });
}
