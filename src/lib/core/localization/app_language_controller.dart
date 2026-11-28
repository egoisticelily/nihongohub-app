import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/local_config_storage.dart';
import 'app_language.dart';

/// Holds the current interface language and persists explicit changes.
///
/// The initial value is supplied during startup after reading the saved
/// preference, so the app does not briefly render in the wrong language.
class AppLanguageController extends Notifier<AppLanguage> {
  AppLanguageController([this._initialLanguage, this._storage]);

  final AppLanguage? _initialLanguage;
  final LocalConfigStorage? _storage;

  @override
  AppLanguage build() => _initialLanguage ?? AppLanguage.defaultLanguage;

  Future<void> select(AppLanguage language) async {
    if (language == state) {
      return;
    }

    state = language;
    try {
      await (_storage ?? LocalConfigStorage()).writeAppLanguage(language);
    } catch (_) {
      // Keep the selected language for this session even if the preference
      // could not be written.
    }
  }
}
