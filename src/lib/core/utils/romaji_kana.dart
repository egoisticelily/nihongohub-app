/// Result of converting a romaji buffer into kana.
class RomajiKanaResult {
  const RomajiKanaResult({required this.committed, required this.pending});

  /// Complete kana produced so far.
  final String committed;

  /// Trailing romaji that is not yet a complete syllable.
  final String pending;

  bool get canSubmit => pending.isEmpty;
}

/// Converts a romaji buffer into hiragana, one syllable at a time.
///
/// Supported input:
/// - kana romaji: `ka`, `shi` (or `si`), `chi` (or `ti`), `tsu` (or `tu`)
/// - yōon: `kya`, `shu`, `cho`, and also the `x`-prefixed small forms
/// - small kana with `x`/`l`: `xa` → ぁ, `xya` → ゃ, `xtu` → っ
/// - sokuon from a doubled consonant: `kka` → っか
/// - ん is always `nn`; a single `n` only begins the な row / にゃ (`na`, `nya`)
/// - `-` → ー
///
/// The conversion is deterministic: the same romaji always yields the same
/// kana. An incomplete trailing syllable is reported in [RomajiKanaResult.pending].
abstract final class RomajiKanaConverter {
  static RomajiKanaResult convert(String raw) {
    final input = raw.toLowerCase();
    final kana = StringBuffer();
    var index = 0;

    while (index < input.length) {
      final consumed = _consumeSyllable(input, index, kana);
      if (consumed == 0) {
        // Not a syllable yet (or ever): keep the rest as pending.
        return RomajiKanaResult(
          committed: kana.toString(),
          pending: input.substring(index),
        );
      }
      index += consumed;
    }
    return RomajiKanaResult(committed: kana.toString(), pending: '');
  }

  /// Consumes exactly one syllable starting at [index]. Returns the number of
  /// romaji characters consumed, or 0 when nothing can be committed yet.
  static int _consumeSyllable(String input, int index, StringBuffer kana) {
    final remaining = input.length - index;

    // Try the longest table key first. A fragment that is still a strict
    // prefix of a longer key is not given up on prematurely: `sh` waits for
    // `shi`/`shu`, `k` waits for `ka`/`kya`, and so on.
    for (final length in const [3, 2, 1]) {
      if (remaining < length) {
        continue;
      }
      final key = input.substring(index, index + length);
      final mapped = _table[key];
      if (mapped != null) {
        kana.write(mapped);
        return length;
      }
    }

    final current = input[index];

    // ん is always typed `nn`. A single `n` is only ever the start of the な
    // row / にゃ, or an unfinished syllable; it never becomes ん on its own.
    if (current == 'n' && index + 1 < input.length && input[index + 1] == 'n') {
      kana.write('ん');
      return 2;
    }

    // A doubled consonant (other than `n`) is っ.
    if (index + 1 < input.length && current == input[index + 1]) {
      if (_isConsonant(current)) {
        kana.write('っ');
        return 1;
      }
    }

    return 0;
  }

  static bool _isConsonant(String c) =>
      !_vowels.contains(c) && c != 'n' && c != "'";

  /// Converts hiragana to katakana; every other character passes through.
  static String hiraganaToKatakana(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      if (rune >= 0x3041 && rune <= 0x3096) {
        buffer.writeCharCode(rune + 0x60);
      } else {
        buffer.writeCharCode(rune);
      }
    }
    return buffer.toString();
  }

  static const Set<String> _vowels = <String>{'a', 'i', 'u', 'e', 'o'};

  static const Map<String, String> _table = <String, String>{
    // Small kana and sokuon with the x/l prefix
    'xa': 'ぁ', 'la': 'ぁ',
    'xi': 'ぃ', 'li': 'ぃ',
    'xu': 'ぅ', 'lu': 'ぅ',
    'xe': 'ぇ', 'le': 'ぇ',
    'xo': 'ぉ', 'lo': 'ぉ',
    'xya': 'ゃ', 'lya': 'ゃ',
    'xyu': 'ゅ', 'lyu': 'ゅ',
    'xyo': 'ょ', 'lyo': 'ょ',
    'xwa': 'ゎ', 'lwa': 'ゎ',
    'xtu': 'っ', 'ltu': 'っ', 'xtsu': 'っ', 'ltsu': 'っ',

    // Yōon and irregular digraphs
    'kya': 'きゃ', 'kyu': 'きゅ', 'kyo': 'きょ',
    'gya': 'ぎゃ', 'gyu': 'ぎゅ', 'gyo': 'ぎょ',
    'sha': 'しゃ', 'shu': 'しゅ', 'sho': 'しょ',
    'sya': 'しゃ', 'syu': 'しゅ', 'syo': 'しょ',
    'ja': 'じゃ', 'ju': 'じゅ', 'jo': 'じょ',
    'zya': 'じゃ', 'zyu': 'じゅ', 'zyo': 'じょ',
    'cha': 'ちゃ', 'chu': 'ちゅ', 'cho': 'ちょ',
    'cya': 'ちゃ', 'cyu': 'ちゅ', 'cyo': 'ちょ',
    'tya': 'ちゃ', 'tyu': 'ちゅ', 'tyo': 'ちょ',
    'dya': 'ぢゃ', 'dyu': 'ぢゅ', 'dyo': 'ぢょ',
    'nya': 'にゃ', 'nyu': 'にゅ', 'nyo': 'にょ',
    'hya': 'ひゃ', 'hyu': 'ひゅ', 'hyo': 'ひょ',
    'bya': 'びゃ', 'byu': 'びゅ', 'byo': 'びょ',
    'pya': 'ぴゃ', 'pyu': 'ぴゅ', 'pyo': 'ぴょ',
    'mya': 'みゃ', 'myu': 'みゅ', 'myo': 'みょ',
    'rya': 'りゃ', 'ryu': 'りゅ', 'ryo': 'りょ',
    'fa': 'ふぁ', 'fi': 'ふぃ', 'fe': 'ふぇ', 'fo': 'ふぉ',
    'wi': 'うぃ', 'we': 'うぇ', 'wo': 'を',
    'va': 'ゔぁ', 'vi': 'ゔぃ', 'vu': 'ゔ', 've': 'ゔぇ', 'vo': 'ゔぉ',
    'she': 'しぇ', 'je': 'じぇ', 'che': 'ちぇ',
    'ti': 'ち', 'di': 'ぢ', 'tu': 'つ', 'du': 'づ',

    // Gojuon
    'a': 'あ', 'i': 'い', 'u': 'う', 'e': 'え', 'o': 'お',
    'ka': 'か', 'ki': 'き', 'ku': 'く', 'ke': 'け', 'ko': 'こ',
    'ga': 'が', 'gi': 'ぎ', 'gu': 'ぐ', 'ge': 'げ', 'go': 'ご',
    'sa': 'さ', 'shi': 'し', 'si': 'し', 'su': 'す', 'se': 'せ', 'so': 'そ',
    'za': 'ざ', 'ji': 'じ', 'zi': 'じ', 'zu': 'ず', 'ze': 'ぜ', 'zo': 'ぞ',
    'ta': 'た', 'chi': 'ち', 'tsu': 'つ', 'te': 'て', 'to': 'と',
    'da': 'だ', 'de': 'で', 'do': 'ど',
    'na': 'な', 'ni': 'に', 'nu': 'ぬ', 'ne': 'ね', 'no': 'の',
    'ha': 'は', 'hi': 'ひ', 'fu': 'ふ', 'hu': 'ふ', 'he': 'へ', 'ho': 'ほ',
    'ba': 'ば', 'bi': 'び', 'bu': 'ぶ', 'be': 'べ', 'bo': 'ぼ',
    'pa': 'ぱ', 'pi': 'ぴ', 'pu': 'ぷ', 'pe': 'ぺ', 'po': 'ぽ',
    'ma': 'ま', 'mi': 'み', 'mu': 'む', 'me': 'め', 'mo': 'も',
    'ya': 'や', 'yu': 'ゆ', 'yo': 'よ',
    'ra': 'ら', 'ri': 'り', 'ru': 'る', 're': 'れ', 'ro': 'ろ',
    'wa': 'わ',
    '-': 'ー', 'ー': 'ー',
  };
}
