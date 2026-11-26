import 'package:flutter/foundation.dart';

import '../../../../core/utils/romaji_kana.dart';

/// Editing state for a kana answer typed with the romaji keyboard.
///
/// Only the raw romaji buffer is stored. Kana is derived from it after every
/// key, so backspace and retyping always yield the same kana for the same
/// romaji.
class KanaInputController extends ChangeNotifier {
  KanaInputController();

  static const int maxLength = 80;

  String _buffer = '';
  String _committedKana = '';
  bool _katakanaMode = false;

  /// Whether the answer is displayed and submitted as katakana.
  bool get katakanaMode => _katakanaMode;

  /// The stored kana is always hiragana; conversion happens on read.
  String get _kana => _committedKana + _result.committed;

  String _finalize(String kana) =>
      _katakanaMode ? RomajiKanaConverter.hiraganaToKatakana(kana) : kana;

  /// Confirmed kana, including kana appended from handwriting.
  String get text => _finalize(_kana);

  /// Trailing romaji that is not yet a complete syllable.
  String get pendingRomaji => _result.pending;

  /// Kana plus the pending romaji, for display only.
  String get displayText => '${_finalize(_kana)}$pendingRomaji';

  bool get isEmpty => _buffer.isEmpty && _committedKana.isEmpty;

  bool get canSubmit => text.isNotEmpty && pendingRomaji.isEmpty;

  RomajiKanaResult get _result => RomajiKanaConverter.convert(_buffer);

  void toggleKatakanaMode() {
    _katakanaMode = !_katakanaMode;
    notifyListeners();
  }

  void typeKey(String key) {
    if (displayText.length >= maxLength || key.length != 1) {
      return;
    }
    _buffer = '$_buffer$key';
    notifyListeners();
  }

  /// Deletes one romaji letter while a syllable is pending, otherwise one kana.
  void backspace() {
    if (_buffer.isNotEmpty) {
      _buffer = _buffer.substring(0, _buffer.length - 1);
      notifyListeners();
      return;
    }
    if (_committedKana.isEmpty) {
      return;
    }
    _committedKana = _committedKana.substring(
      0,
      _committedKana.length - _lastKanaLength(_committedKana),
    );
    notifyListeners();
  }

  void clear() {
    if (isEmpty) {
      return;
    }
    _buffer = '';
    _committedKana = '';
    notifyListeners();
  }

  /// Appends kana produced by handwriting or the small-kana keys.
  void appendKana(String kana) {
    if (kana.isEmpty || displayText.length + kana.length > maxLength) {
      return;
    }
    // A pending syllable is committed as typed before appending, so `k` + ん
    // keeps the k rather than dropping it.
    _committedKana = '$_committedKana${_result.committed}$kana';
    _buffer = pendingRomaji;
    notifyListeners();
  }

  /// Replaces everything with handwritten kana.
  void replaceKana(String kana) {
    _committedKana = kana;
    _buffer = '';
    notifyListeners();
  }

  int _lastKanaLength(String value) {
    final runes = value.runes.toList();
    return runes.last > 0xFFFF ? 2 : 1;
  }
}
