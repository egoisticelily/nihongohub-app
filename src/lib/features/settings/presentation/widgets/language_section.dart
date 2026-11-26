import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../pages/language_settings_page.dart';
import 'settings_action_row.dart';
import 'settings_section_card.dart';

/// Language settings entry. Only Simplified Chinese is available for now.
class LanguageSection extends StatelessWidget {
  const LanguageSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SettingsSectionCard(
      icon: Icons.translate_rounded,
      title: l10n.languageSectionTitle,
      summary: l10n.languageChinese,
      child: SettingsActionRow(
        icon: Icons.language_rounded,
        title: l10n.changeLanguageAction,
        subtitle: l10n.languageMoreComing,
        onTap: () {
          Navigator.of(context).push<void>(
            MaterialPageRoute(builder: (_) => const LanguageSettingsPage()),
          );
        },
      ),
    );
  }
}
