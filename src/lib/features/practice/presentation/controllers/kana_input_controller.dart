import 'package:flutter/foundation.dart';

import '../../../../core/utils/romaji_kana.dart';

/// Editing state for a kana answer typed with the romaji keyboard.
///
/// Only the pending romaji buffer is stored. Completed syllables are converted
/// to kana immediately, using the script mode at that moment, so switching
/// between hiragana and katakana never rewrites text that was already entered.
class KanaInputController extends ChangeNotifier {
  KanaInputController();

  static const int maxLength = 80;

  String _buffer = '';
  String _committedKana = '';
  bool _katakanaMode = false;

  /// Whether the next completed syllable is produced as katakana.
  bool get katakanaMode => _katakanaMode;

  /// Confirmed kana, already in the script it was entered with.
  String get text => _committedKana;

  /// Trailing romaji that is not yet a complete syllable.
  String get pendingRomaji => _buffer;

  /// Kana plus the pending romaji, for display only.
  String get displayText => '$_committedKana$_buffer';

  bool get isEmpty => _buffer.isEmpty && _committedKana.isEmpty;

  bool get canSubmit => _committedKana.isNotEmpty && _buffer.isEmpty;

  void toggleKatakanaMode() {
    _katakanaMode = !_katakanaMode;
    notifyListeners();
  }

  void typeKey(String key) {
    if (displayText.length >= maxLength || key.length != 1) {
      return;
    }
    _buffer = '$_buffer$key';
    final result = RomajiKanaConverter.convert(_buffer);
    if (result.committed.isNotEmpty) {
      // Only the newly completed syllable is converted; earlier characters are
      // left untouched.
      _committedKana = '$_committedKana${_finalize(result.committed)}';
      _buffer = result.pending;
    }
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

  /// Appends kana produced by handwriting or a direct kana key.
  void appendKana(String kana) {
    if (kana.isEmpty || displayText.length + kana.length > maxLength) {
      return;
    }
    // A full kana means any unfinished romaji is abandoned.
    _buffer = '';
    _committedKana = '$_committedKana${_finalize(kana)}';
    notifyListeners();
  }

  /// Replaces everything with handwritten kana.
  void replaceKana(String kana) {
    _buffer = '';
    _committedKana = _finalize(kana);
    notifyListeners();
  }

  String _finalize(String kana) =>
      _katakanaMode ? RomajiKanaConverter.hiraganaToKatakana(kana) : kana;

  int _lastKanaLength(String value) {
    final runes = value.runes.toList();
    return runes.last > 0xFFFF ? 2 : 1;
  }
}
