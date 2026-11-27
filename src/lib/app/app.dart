import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import 'providers.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

/// Root widget for the NihongoHub application.
class NihongoHubApp extends ConsumerWidget {
  const NihongoHubApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: ref.watch(appLanguageProvider).locale,
      supportedLocales: AppLocalizations.supportedLocales,
      // material_ui has its own MaterialLocalizations type. Do not use
      // AppLocalizations.localizationsDelegates here: its Material delegate
      // comes from the deprecated flutter/material.dart library, which makes
      // TextField and BackButton fail at runtime.
      localizationsDelegates: <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      routerConfig: ref.watch(goRouterProvider),
    );
  }
}
