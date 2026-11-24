import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../core/localization/app_language.dart';
import '../features/bootstrap/presentation/pages/bootstrap_gate.dart';
import 'theme/app_theme.dart';

/// Root widget for the NihongoHub application.
class NihongoHubApp extends StatelessWidget {
  const NihongoHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: AppLanguage.current.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      // material_ui has its own MaterialLocalizations type. Do not use
      // AppLocalizations.localizationsDelegates here: its Material delegate
      // comes from the deprecated flutter/material.dart library, which makes
      // TextField and BackButton fail at runtime.
      localizationsDelegates: <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: const BootstrapGate(),
    );
  }
}
