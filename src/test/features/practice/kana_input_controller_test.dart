import 'package:flutter_test/flutter_test.dart';
import 'package:nihongohub_app/features/practice/presentation/controllers/kana_input_controller.dart';

void main() {
  test('types romaji into hiragana by default', () {
    final controller = KanaInputController();
    for (final char in 'nihon'.split('')) {
      controller.typeKey(char);
    }
    expect(controller.pendingRomaji, 'n');
    controller.typeKey('n');
    expect(controller.text, 'にほん');
    expect(controller.canSubmit, isTrue);
  });

  test('katakana mode converts the committed kana on read', () {
    final controller = KanaInputController();
    controller
      ..typeKey('k')
      ..typeKey('a');
    expect(controller.text, 'か');

    controller.toggleKatakanaMode();
    expect(controller.katakanaMode, isTrue);
    expect(controller.text, 'カ');
    expect(controller.displayText, 'カ');

    controller
      ..typeKey('k')
      ..typeKey('i');
    expect(controller.text, 'カキ');

    controller.toggleKatakanaMode();
    expect(controller.text, 'かき');
  });

  test('appendKana respects katakana mode', () {
    final controller = KanaInputController();
    controller.toggleKatakanaMode();
    controller.appendKana('に');
    expect(controller.text, 'ニ');
  });

  test('backspace removes the last kana when the buffer is empty', () {
    final controller = KanaInputController();
    controller.appendKana('にほん');
    controller.backspace();
    expect(controller.text, 'にほ');
  });

  test('backspace first removes the pending romaji', () {
    final controller = KanaInputController();
    controller.typeKey('k');
    expect(controller.pendingRomaji, 'k');
    controller.backspace();
    expect(controller.pendingRomaji, isEmpty);
    expect(controller.text, isEmpty);
  });

  test('clear empties both the buffer and the committed kana', () {
    final controller = KanaInputController();
    controller
      ..appendKana('にほん')
      ..typeKey('k');
    controller.clear();
    expect(controller.isEmpty, isTrue);
    expect(controller.text, isEmpty);
  });
}
