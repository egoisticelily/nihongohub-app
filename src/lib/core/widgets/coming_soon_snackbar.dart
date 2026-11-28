import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../logging/app_logger.dart';
import '../logging/log_messages.dart';

/// Placeholder feedback for actions whose business logic is not implemented yet.
void showComingSoonSnackBar(BuildContext context) {
  AppLogger.debug(AppLogMessages.placeholderActionTriggered);
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(l10n.featureComingSoon)));
}
