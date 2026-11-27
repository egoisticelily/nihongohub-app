import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/providers.dart';
import '../../../../app/router/route_paths.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/app_info/app_info.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_logo.dart';
import '../widgets/settings_action_row.dart';

class AboutPage extends ConsumerStatefulWidget {
  const AboutPage({super.key});

  @override
  ConsumerState<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends ConsumerState<AboutPage> {
  static const int _developerTapTarget = 7;

  bool _developerMode = false;
  bool _developerModeLoaded = false;
  int _versionTapCount = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_loadDeveloperMode());
  }

  Future<void> _loadDeveloperMode() async {
    var enabled = false;
    try {
      enabled = await ref.read(localConfigStorageProvider).readDeveloperMode();
    } catch (_) {
      enabled = false;
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _developerMode = enabled;
      _developerModeLoaded = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final appInfo = ref.watch(appInfoProvider).value ?? AppInfo.fallback;

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            l10n.aboutTitle,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppCard(
                      child: Column(
                        children: [
                          const AppLogo(),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            l10n.appName,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            l10n.aboutAppDescription,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          GestureDetector(
                            key: const ValueKey('about-version'),
                            behavior: HitTestBehavior.opaque,
                            onTap: _handleVersionTap,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppSpacing.xs,
                              ),
                              child: Text(
                                l10n.aboutVersionLabel(appInfo.displayVersion),
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          if (!_developerMode) ...[
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              _versionTapCount > 0
                                  ? l10n.aboutVersionTapProgress(
                                      _developerTapTarget - _versionTapCount,
                                    )
                                  : l10n.aboutVersionTapHint,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.textTertiary,
                                fontSize: 10,
                                height: 1.4,
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.md),
                          const Divider(height: 1, color: AppColors.border),
                          const SizedBox(height: AppSpacing.sm),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              l10n.aboutCopyrightLabel,
                              style: const TextStyle(
                                color: AppColors.textTertiary,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Row(
                            children: [
                              const Icon(
                                Icons.copyright_rounded,
                                color: AppColors.textTertiary,
                                size: 16,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: Text(
                                  l10n.copyrightNotice,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Padding(
                      padding: const EdgeInsets.only(left: AppSpacing.xs),
                      child: Text(
                        l10n.aboutLegalSectionTitle,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _LegalCard(
                      onOpenLicenses: _showLicenses,
                      onOpenAgreement: () =>
                          _openLegal(LegalDocumentRouteTarget.userAgreement),
                      onOpenPrivacy: () =>
                          _openLegal(LegalDocumentRouteTarget.privacyPolicy),
                    ),
                    if (_developerModeLoaded && _developerMode) ...[
                      const SizedBox(height: AppSpacing.md),
                      _DeveloperCard(
                        onSelfTest: () => context.push<void>(
                          RoutePaths.settingsAboutSelfTest,
                        ),
                        onDisable: _disableDeveloperMode,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleVersionTap() async {
    if (!_developerModeLoaded || _developerMode) {
      return;
    }

    final nextCount = _versionTapCount + 1;
    if (nextCount < _developerTapTarget) {
      setState(() {
        _versionTapCount = nextCount;
      });
      return;
    }

    setState(() {
      _versionTapCount = 0;
      _developerMode = true;
    });
    await _persistDeveloperMode(true);
    if (!mounted) {
      return;
    }
    _showMessage(AppLocalizations.of(context).aboutDeveloperModeEnabled);
  }

  Future<void> _disableDeveloperMode() async {
    setState(() {
      _developerMode = false;
      _versionTapCount = 0;
    });
    await _persistDeveloperMode(false);
    if (!mounted) {
      return;
    }
    _showMessage(AppLocalizations.of(context).aboutDeveloperModeDisabled);
  }

  Future<void> _persistDeveloperMode(bool enabled) async {
    try {
      await ref.read(localConfigStorageProvider).writeDeveloperMode(enabled);
    } catch (_) {
      // Keep the in-memory state for this session even if persistence fails.
    }
  }

  void _showLicenses() {
    final l10n = AppLocalizations.of(context);
    final appInfo = ref.read(appInfoProvider).value ?? AppInfo.fallback;
    showLicensePage(
      context: context,
      applicationName: l10n.appName,
      applicationVersion: appInfo.displayVersion,
      applicationLegalese: l10n.copyrightNotice,
    );
  }

  void _openLegal(LegalDocumentRouteTarget target) {
    final path = switch (target) {
      LegalDocumentRouteTarget.userAgreement => RoutePaths.settingsAboutTerms,
      LegalDocumentRouteTarget.privacyPolicy => RoutePaths.settingsAboutPrivacy,
    };
    context.push<void>(path);
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

enum LegalDocumentRouteTarget { userAgreement, privacyPolicy }

class _LegalCard extends StatelessWidget {
  const _LegalCard({
    required this.onOpenLicenses,
    required this.onOpenAgreement,
    required this.onOpenPrivacy,
  });

  final VoidCallback onOpenLicenses;
  final VoidCallback onOpenAgreement;
  final VoidCallback onOpenPrivacy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            children: [
              SettingsActionRow(
                icon: Icons.code_rounded,
                title: l10n.aboutOpenSourceLicenses,
                subtitle: l10n.aboutOpenSourceLicensesHint,
                onTap: onOpenLicenses,
              ),
              const Divider(height: 1, color: AppColors.border),
              SettingsActionRow(
                icon: Icons.description_outlined,
                title: l10n.aboutUserAgreement,
                onTap: onOpenAgreement,
              ),
              const Divider(height: 1, color: AppColors.border),
              SettingsActionRow(
                icon: Icons.privacy_tip_outlined,
                title: l10n.aboutPrivacyPolicy,
                onTap: onOpenPrivacy,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeveloperCard extends StatelessWidget {
  const _DeveloperCard({required this.onSelfTest, required this.onDisable});

  final VoidCallback onSelfTest;
  final VoidCallback onDisable;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.xs,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.developer_mode_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        l10n.aboutDeveloperMode,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      l10n.aboutDeveloperModeHint,
                      style: const TextStyle(
                        color: AppColors.textTertiary,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              SettingsActionRow(
                icon: Icons.science_outlined,
                title: l10n.aboutSelfTestAction,
                subtitle: l10n.aboutSelfTestHint,
                onTap: onSelfTest,
              ),
              const Divider(height: 1, color: AppColors.border),
              SettingsActionRow(
                icon: Icons.power_settings_new_rounded,
                title: l10n.aboutDisableDeveloperMode,
                onTap: onDisable,
                isDestructive: true,
                showChevron: false,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
