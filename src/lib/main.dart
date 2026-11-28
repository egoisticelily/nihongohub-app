import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'core/localization/app_language.dart';
import 'core/localization/app_language_controller.dart';
import 'core/logging/error_reporter.dart';
import 'core/storage/local_config_storage.dart';
import 'core/storage/secure_credential_storage.dart';
import 'core/storage/secure_storage_install_cleaner.dart';
import 'core/storage/secure_token_storage.dart';
import 'services/diagnostics/error_report_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final errorReportService = ErrorReportService();
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    unawaited(
      errorReportService.recordAppError(
        operation: 'app.framework_error',
        error: details.exception,
        severity: ErrorSeverity.error,
        detail: details.exceptionAsString(),
      ),
    );
  };
  ui.PlatformDispatcher.instance.onError = (error, stackTrace) {
    unawaited(
      errorReportService.recordAppError(
        operation: 'app.uncaught_error',
        error: error,
        severity: ErrorSeverity.critical,
      ),
    );
    return false;
  };

  final storage = LocalConfigStorage();
  await SecureStorageInstallCleaner(
    configStorage: storage,
    tokenStorage: SecureTokenStorage(),
    credentialStorage: SecureCredentialStorage(),
  ).ensureClean();

  var initialLanguage = AppLanguage.defaultLanguage;
  try {
    initialLanguage = await storage.readAppLanguage() ?? initialLanguage;
  } catch (_) {
    // Fall back to the default language when the preference cannot be read.
  }

  runApp(
    ProviderScope(
      overrides: [
        errorReportServiceProvider.overrideWithValue(errorReportService),
        localConfigStorageProvider.overrideWithValue(storage),
        appLanguageProvider.overrideWith(
          () => AppLanguageController(initialLanguage, storage),
        ),
      ],
      child: const NihongoHubApp(),
    ),
  );
}
