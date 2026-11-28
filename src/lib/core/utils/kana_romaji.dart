/// Best-effort hiragana/katakana to Hepburn-style romaji conversion.
///
/// This is for display only. Long vowel marks are repeated as vowels, small
/// tsu doubles the next consonant, and unsupported characters make the whole
/// conversion return `null`.
abstract final class KanaRomaji {
  static String? convert(String kana) {
    final normalized = _toHiragana(kana.trim());
    if (normalized.isEmpty) {
      return null;
    }

    final buffer = StringBuffer();
    var index = 0;
    while (index < normalized.length) {
      final char = normalized[index];
      if (char == 'っ') {
        final next = _matchAt(normalized, index + 1);
        if (next == null) {
          return null;
        }
        final doubled = _doubleConsonant(next.romaji);
        if (doubled == null) {
          return null;
        }
        buffer.write(doubled);
        index = next.nextIndex;
        continue;
      }

      if (char == 'ー') {
        final vowel = _lastVowel(buffer.toString());
        if (vowel == null) {
          return null;
        }
        buffer.write(vowel);
        index++;
        continue;
      }

      final match = _matchAt(normalized, index);
      if (match == null) {
        return null;
      }

      if (char == 'ん') {
        final next = _matchAt(normalized, index + 1);
        final nextRomaji = next?.romaji ?? '';
        final needsApostrophe =
            nextRomaji.isNotEmpty && 'aiueoy'.contains(nextRomaji[0]);
        buffer.write(needsApostrophe ? "n'" : 'n');
      } else {
        buffer.write(match.romaji);
      }
      index = match.nextIndex;
    }

    return buffer.toString();
  }

  static String _toHiragana(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      if (rune >= 0x30A1 && rune <= 0x30F6) {
        buffer.writeCharCode(rune - 0x60);
      } else {
        buffer.writeCharCode(rune);
      }
    }
    return buffer.toString();
  }

  static _RomajiMatch? _matchAt(String input, int index) {
    if (index >= input.length) {
      return null;
    }
    if (index + 1 < input.length) {
      final digraph = input.substring(index, index + 2);
      final romaji = _digraphs[digraph];
      if (romaji != null) {
        return _RomajiMatch(romaji, index + 2);
      }
    }
    final romaji = _monographs[input[index]];
    if (romaji == null) {
      return null;
    }
    return _RomajiMatch(romaji, index + 1);
  }

  static String? _doubleConsonant(String romaji) {
    if (romaji.isEmpty) {
      return null;
    }
    if (romaji.startsWith('ch')) {
      return 't$romaji';
    }
    final first = romaji[0];
    if ('aiueo'.contains(first)) {
      return romaji;
    }
    return '$first$romaji';
  }

  static String? _lastVowel(String value) {
    for (var index = value.length - 1; index >= 0; index--) {
      final char = value[index];
      if ('aiueo'.contains(char)) {
        return char;
      }
    }
    return null;
  }

  static const Map<String, String> _digraphs = <String, String>{
    'きゃ': 'kya',
    'きゅ': 'kyu',
    'きょ': 'kyo',
    'ぎゃ': 'gya',
    'ぎゅ': 'gyu',
    'ぎょ': 'gyo',
    'しゃ': 'sha',
    'しゅ': 'shu',
    'しょ': 'sho',
    'じゃ': 'ja',
    'じゅ': 'ju',
    'じょ': 'jo',
    'ちゃ': 'cha',
    'ちゅ': 'chu',
    'ちょ': 'cho',
    'ぢゃ': 'ja',
    'ぢゅ': 'ju',
    'ぢょ': 'jo',
    'にゃ': 'nya',
    'にゅ': 'nyu',
    'にょ': 'nyo',
    'ひゃ': 'hya',
    'ひゅ': 'hyu',
    'ひょ': 'hyo',
    'びゃ': 'bya',
    'びゅ': 'byu',
    'びょ': 'byo',
    'ぴゃ': 'pya',
    'ぴゅ': 'pyu',
    'ぴょ': 'pyo',
    'みゃ': 'mya',
    'みゅ': 'myu',
    'みょ': 'myo',
    'りゃ': 'rya',
    'りゅ': 'ryu',
    'りょ': 'ryo',
    'ふぁ': 'fa',
    'ふぃ': 'fi',
    'ふぇ': 'fe',
    'ふぉ': 'fo',
    'うぃ': 'wi',
    'うぇ': 'we',
    'うぉ': 'wo',
    'ゔぁ': 'va',
    'ゔぃ': 'vi',
    'ゔぇ': 've',
    'ゔぉ': 'vo',
    'しぇ': 'she',
    'じぇ': 'je',
    'ちぇ': 'che',
    'てぃ': 'ti',
    'でぃ': 'di',
    'とぅ': 'tu',
    'どぅ': 'du',
  };

  static const Map<String, String> _monographs = <String, String>{
    'あ': 'a',
    'い': 'i',
    'う': 'u',
    'え': 'e',
    'お': 'o',
    'ぁ': 'a',
    'ぃ': 'i',
    'ぅ': 'u',
    'ぇ': 'e',
    'ぉ': 'o',
    'か': 'ka',
    'き': 'ki',
    'く': 'ku',
    'け': 'ke',
    'こ': 'ko',
    'が': 'ga',
    'ぎ': 'gi',
    'ぐ': 'gu',
    'げ': 'ge',
    'ご': 'go',
    'さ': 'sa',
    'し': 'shi',
    'す': 'su',
    'せ': 'se',
    'そ': 'so',
    'ざ': 'za',
    'じ': 'ji',
    'ず': 'zu',
    'ぜ': 'ze',
    'ぞ': 'zo',
    'た': 'ta',
    'ち': 'chi',
    'つ': 'tsu',
    'て': 'te',
    'と': 'to',
    'だ': 'da',
    'ぢ': 'ji',
    'づ': 'zu',
    'で': 'de',
    'ど': 'do',
    'な': 'na',
    'に': 'ni',
    'ぬ': 'nu',
    'ね': 'ne',
    'の': 'no',
    'は': 'ha',
    'ひ': 'hi',
    'ふ': 'fu',
    'へ': 'he',
    'ほ': 'ho',
    'ば': 'ba',
    'び': 'bi',
    'ぶ': 'bu',
    'べ': 'be',
    'ぼ': 'bo',
    'ぱ': 'pa',
    'ぴ': 'pi',
    'ぷ': 'pu',
    'ぺ': 'pe',
    'ぽ': 'po',
    'ま': 'ma',
    'み': 'mi',
    'む': 'mu',
    'め': 'me',
    'も': 'mo',
    'や': 'ya',
    'ゆ': 'yu',
    'よ': 'yo',
    'ゃ': 'ya',
    'ゅ': 'yu',
    'ょ': 'yo',
    'ら': 'ra',
    'り': 'ri',
    'る': 'ru',
    'れ': 're',
    'ろ': 'ro',
    'わ': 'wa',
    'ゎ': 'wa',
    'ゐ': 'wi',
    'ゑ': 'we',
    'を': 'o',
    'ん': 'n',
    'ゔ': 'vu',
    'ゕ': 'ka',
    'ゖ': 'ke',
  };
}

class _RomajiMatch {
  const _RomajiMatch(this.romaji, this.nextIndex);

  final String romaji;
  final int nextIndex;
}
