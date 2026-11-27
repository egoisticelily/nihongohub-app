import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/providers.dart';
import '../../../../app/router/route_paths.dart';
import 'language_label.dart';
import 'settings_action_row.dart';
import 'settings_section_card.dart';

/// Language settings entry showing the current interface language.
class LanguageSection extends ConsumerWidget {
  const LanguageSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final language = ref.watch(appLanguageProvider);

    return SettingsSectionCard(
      icon: Icons.translate_rounded,
      title: l10n.languageSectionTitle,
      summary: languageDisplayName(l10n, language),
      child: SettingsActionRow(
        icon: Icons.language_rounded,
        title: l10n.changeLanguageAction,
        subtitle: l10n.languageSwitchHint,
        onTap: () {
          context.push<void>(RoutePaths.settingsLanguage);
        },
      ),
    );
  }
}
