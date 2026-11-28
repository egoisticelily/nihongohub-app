import 'package:flutter_test/flutter_test.dart';
import 'package:nihongohub_app/core/utils/romaji_kana.dart';

void main() {
  group('RomajiKanaConverter', () {
    test('converts basic gojuon', () {
      expect(RomajiKanaConverter.convert('kakikukeko').committed, 'かきくけこ');
      expect(RomajiKanaConverter.convert('sashisuseso').committed, 'さしすせそ');
      expect(RomajiKanaConverter.convert('tachitsuteto').committed, 'たちつてと');
      expect(RomajiKanaConverter.convert('naninuneno').committed, 'なにぬねの');
    });

    test('converts voiced and semi-voiced consonants', () {
      expect(RomajiKanaConverter.convert('gagigugego').committed, 'がぎぐげご');
      expect(RomajiKanaConverter.convert('zazizuzezo').committed, 'ざじずぜぞ');
      expect(RomajiKanaConverter.convert('babibubebo').committed, 'ばびぶべぼ');
      expect(RomajiKanaConverter.convert('papipupepo').committed, 'ぱぴぷぺぽ');
    });

    test('converts y-row and w-row', () {
      expect(RomajiKanaConverter.convert('yayuyo').committed, 'やゆよ');
      expect(RomajiKanaConverter.convert('rarirurero').committed, 'らりるれろ');
      expect(RomajiKanaConverter.convert('wawo').committed, 'わを');
    });

    test('converts digraphs formed as first consonant + ya/yu/yo', () {
      expect(RomajiKanaConverter.convert('kya').committed, 'きゃ');
      expect(RomajiKanaConverter.convert('kyu').committed, 'きゅ');
      expect(RomajiKanaConverter.convert('kyo').committed, 'きょ');
      expect(RomajiKanaConverter.convert('hya').committed, 'ひゃ');
      expect(RomajiKanaConverter.convert('hyu').committed, 'ひゅ');
      expect(RomajiKanaConverter.convert('ryo').committed, 'りょ');
      expect(RomajiKanaConverter.convert('nya').committed, 'にゃ');
    });

    test('converts irregular digraphs', () {
      expect(RomajiKanaConverter.convert('sha').committed, 'しゃ');
      expect(RomajiKanaConverter.convert('cho').committed, 'ちょ');
      expect(RomajiKanaConverter.convert('ja').committed, 'じゃ');
      expect(RomajiKanaConverter.convert('ju').committed, 'じゅ');
    });

    test('converts small kana with the x prefix', () {
      expect(RomajiKanaConverter.convert('xa').committed, 'ぁ');
      expect(RomajiKanaConverter.convert('xi').committed, 'ぃ');
      expect(RomajiKanaConverter.convert('xu').committed, 'ぅ');
      expect(RomajiKanaConverter.convert('xe').committed, 'ぇ');
      expect(RomajiKanaConverter.convert('xo').committed, 'ぉ');
    });

    test('converts small y-kana with the x prefix on the y-row', () {
      expect(RomajiKanaConverter.convert('xya').committed, 'ゃ');
      expect(RomajiKanaConverter.convert('xyu').committed, 'ゅ');
      expect(RomajiKanaConverter.convert('xyo').committed, 'ょ');
    });

    test('converts small tsu', () {
      expect(RomajiKanaConverter.convert('xtu').committed, 'っ');
      expect(RomajiKanaConverter.convert('ltu').committed, 'っ');
    });

    test('converts sokuon from doubled consonants', () {
      expect(RomajiKanaConverter.convert('kka').committed, 'っか');
      expect(RomajiKanaConverter.convert('gakkou').committed, 'がっこう');
      expect(RomajiKanaConverter.convert('zasshi').committed, 'ざっし');
    });

    test('types ん as nn', () {
      expect(RomajiKanaConverter.convert('nn').committed, 'ん');
      expect(RomajiKanaConverter.convert('sann').committed, 'さん');
      expect(RomajiKanaConverter.convert('sannka').committed, 'さんか');
      expect(RomajiKanaConverter.convert('nihonngo').committed, 'にほんご');
      // `nn` is consumed as a whole, so a following n still starts な.
      expect(RomajiKanaConverter.convert('nnna').committed, 'んな');
      expect(RomajiKanaConverter.convert('nnnya').committed, 'んにゃ');
    });

    test('keeps a single n pending because it is ambiguous', () {
      expect(RomajiKanaConverter.convert('n').pending, 'n');
      expect(RomajiKanaConverter.convert('nihon').pending, 'n');
      // `n` followed by a consonant is NOT ん; it is a typo that stays pending.
      final result = RomajiKanaConverter.convert('sanka');
      expect(result.committed, 'さ');
      expect(result.pending, 'nka');
      expect(result.canSubmit, isFalse);
    });

    test('uses n as the start of the な row and にゃ', () {
      expect(RomajiKanaConverter.convert('na').committed, 'な');
      expect(RomajiKanaConverter.convert('nanya').committed, 'なにゃ');
      expect(RomajiKanaConverter.convert('nann').committed, 'なん');
    });

    test('does not let a long key steal a syllable boundary', () {
      // し + せ must not be read as しゅ.
      expect(RomajiKanaConverter.convert('shise').committed, 'しせ');
      // ち followed by a separate small ゅ (typed with x) is ちゅ, same as `chu`.
      expect(RomajiKanaConverter.convert('chixyu').committed, 'ちゅ');
    });

    test('converts the long vowel mark', () {
      expect(RomajiKanaConverter.convert('-').committed, 'ー');
      expect(RomajiKanaConverter.convert('ko-').committed, 'こー');
      expect(RomajiKanaConverter.convert('konnbi').committed, 'こんび');
    });

    test('lowercases input', () {
      expect(RomajiKanaConverter.convert('KYA').committed, 'きゃ');
    });

    test('reports an incomplete syllable as pending', () {
      final result = RomajiKanaConverter.convert('kaky');
      expect(result.committed, 'か');
      expect(result.pending, 'ky');
      expect(result.canSubmit, isFalse);
    });

    test('has no pending romaji after a complete syllable', () {
      final result = RomajiKanaConverter.convert('kaki');
      expect(result.committed, 'かき');
      expect(result.pending, isEmpty);
      expect(result.canSubmit, isTrue);
    });

    test('real words convert correctly', () {
      expect(RomajiKanaConverter.convert('nihonn').committed, 'にほん');
      expect(RomajiKanaConverter.convert('katakana').committed, 'かたかな');
      expect(RomajiKanaConverter.convert('ookii').committed, 'おおきい');
      expect(RomajiKanaConverter.convert('gakkou').committed, 'がっこう');
      expect(RomajiKanaConverter.convert('konnpeki').committed, 'こんぺき');
    });

    test('converts hiragana to katakana', () {
      expect(RomajiKanaConverter.hiraganaToKatakana('にほん'), 'ニホン');
      expect(RomajiKanaConverter.hiraganaToKatakana('がっこう'), 'ガッコウ');
      expect(RomajiKanaConverter.hiraganaToKatakana('きゃ'), 'キャ');
      expect(RomajiKanaConverter.hiraganaToKatakana('ぁぃぅぇぉ'), 'ァィゥェォ');
      // Non-hiragana characters pass through untouched.
      expect(RomajiKanaConverter.hiraganaToKatakana('コーヒー'), 'コーヒー');
      expect(RomajiKanaConverter.hiraganaToKatakana('abc'), 'abc');
      expect(RomajiKanaConverter.hiraganaToKatakana(''), '');
    });
  });
}
