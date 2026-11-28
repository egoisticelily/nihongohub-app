import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

/// Reusable form validators.
abstract final class AppValidators {
  /// Validates a server host (domain name or IP address).
  static String? serverHost(String? value, AppLocalizations l10n) {
    final host = value?.trim() ?? '';
    if (host.isEmpty) {
      return l10n.validationHostRequired;
    }
    if (host.contains(RegExp(r'\s')) ||
        host.contains('://') ||
        host.contains('/') ||
        host.contains('?') ||
        host.contains('#') ||
        host.contains('@')) {
      return l10n.validationHostInvalid;
    }
    return null;
  }

  /// Validates an optional server port.
  static String? serverPort(String? value, AppLocalizations l10n) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return null;
    }
    final port = int.tryParse(text);
    if (port == null || port < 1 || port > 65535) {
      return l10n.validationPortInvalid;
    }
    return null;
  }
}
