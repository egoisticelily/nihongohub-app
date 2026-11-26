import 'package:flutter_test/flutter_test.dart';
import 'package:nihongohub_app/core/utils/kana_romaji.dart';

void main() {
  test('converts basic hiragana', () {
    expect(KanaRomaji.convert('たべる'), 'taberu');
    expect(KanaRomaji.convert('しんぶん'), 'shinbun');
  });

  test('handles digraphs and small tsu', () {
    expect(KanaRomaji.convert('きゃく'), 'kyaku');
    expect(KanaRomaji.convert('がっこう'), 'gakkou');
    expect(KanaRomaji.convert('まっちゃ'), 'matcha');
    expect(KanaRomaji.convert('べんきょう'), 'benkyou');
  });

  test('converts katakana and long vowel marks', () {
    expect(KanaRomaji.convert('コーヒー'), 'koohii');
  });

  test('returns null for unsupported characters', () {
    expect(KanaRomaji.convert('abc'), isNull);
    expect(KanaRomaji.convert(''), isNull);
  });
}
