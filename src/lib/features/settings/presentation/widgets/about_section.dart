import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/router/route_paths.dart';
import 'settings_action_row.dart';
import 'settings_section_card.dart';

/// Entry to the About page, available before and after login.
class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SettingsSectionCard(
      icon: Icons.info_outline_rounded,
      title: l10n.aboutSectionTitle,
      summary: l10n.aboutSectionSummary,
      child: SettingsActionRow(
        icon: Icons.article_outlined,
        title: l10n.aboutTitle,
        subtitle: l10n.aboutSectionSummary,
        onTap: () {
          context.push<void>(RoutePaths.settingsAbout);
        },
      ),
    );
  }
}
