import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../app/providers.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/app_info/app_info.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../services/developer/self_test_models.dart';

class SelfTestPage extends ConsumerStatefulWidget {
  const SelfTestPage({super.key});

  @override
  ConsumerState<SelfTestPage> createState() => _SelfTestPageState();
}

class _SelfTestPageState extends ConsumerState<SelfTestPage> {
  bool? _developerMode;
  bool _running = false;
  bool _exporting = false;
  bool _reportDeleted = false;
  String? _startError;
  SelfTestRunResult? _result;
  List<SelfTestCheck> _checks = <SelfTestCheck>[];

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
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            l10n.selfTestTitle,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
        ),
        body: SafeArea(
          child: _developerMode == null
              ? const Center(child: CircularProgressIndicator())
              : _developerMode == false
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: AppCard(
                      child: Text(
                        l10n.aboutDeveloperModeRequired,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ),
                )
              : _buildContent(l10n),
        ),
      ),
    );
  }

  Widget _buildContent(AppLocalizations l10n) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.warning,
                      size: 22,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.selfTestDescription,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            l10n.selfTestWarning,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (_running) ...[
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2.2),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              l10n.selfTestRunning,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            l10n.selfTestProgress(_checks.length),
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      if (_checks.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.md),
                        ..._checks.map((check) => _CheckTile(check: check)),
                      ],
                    ],
                  ),
                ),
              ] else if (_result == null) ...[
                AppButton(label: l10n.selfTestStartAction, onPressed: _start),
                if (_startError != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    _startError!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.error,
                      fontSize: 12,
                    ),
                  ),
                ],
              ] else
                _ResultSection(
                  result: _result!,
                  checks: _checks,
                  reportDeleted: _reportDeleted,
                  exporting: _exporting,
                  onExport: _export,
                  onRunAgain: _start,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _start() async {
    if (_running || _developerMode != true) {
      return;
    }

    AppInfo appInfo;
    try {
      appInfo = await ref.read(appInfoProvider.future);
    } catch (_) {
      appInfo = AppInfo.fallback;
    }
    if (!mounted) {
      return;
    }

    setState(() {
      _running = true;
      _exporting = false;
      _reportDeleted = false;
      _startError = null;
      _result = null;
      _checks = <SelfTestCheck>[];
    });

    try {
      final result = await ref
          .read(selfTestServiceProvider)
          .run(
            appInfo: appInfo,
            requestCredentials: _requestCredentials,
            onCheck: (check) {
              if (!mounted) {
                return;
              }
              setState(() {
                _checks = <SelfTestCheck>[..._checks, check];
              });
            },
          );
      if (!mounted) {
        return;
      }
      setState(() {
        _running = false;
        _result = result;
        _checks = result.checks;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _running = false;
        _startError = AppLocalizations.of(context).selfTestStartFailed;
      });
    }
  }

  Future<SelfTestCredentials?> _requestCredentials(
    String? suggestedUsername,
  ) async {
    if (!mounted) {
      return null;
    }
    final l10n = AppLocalizations.of(context);
    final usernameController = TextEditingController(
      text: suggestedUsername ?? '',
    );
    final passwordController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    try {
      return await showDialog<SelfTestCredentials>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: Text(l10n.selfTestCredentialsTitle),
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.selfTestCredentialsMessage,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: usernameController,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: l10n.selfTestUsernameLabel,
                      hintText: l10n.selfTestUsernameHint,
                    ),
                    validator: (value) {
                      if ((value ?? '').trim().isEmpty) {
                        return l10n.validationUsernameRequired;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextFormField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: l10n.selfTestPasswordLabel,
                      hintText: l10n.selfTestPasswordHint,
                    ),
                    validator: (value) {
                      if ((value ?? '').isEmpty) {
                        return l10n.validationPasswordRequired;
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(l10n.selfTestCancelAction),
              ),
              FilledButton(
                onPressed: () {
                  if (formKey.currentState?.validate() ?? false) {
                    Navigator.of(dialogContext).pop(
                      SelfTestCredentials(
                        username: usernameController.text.trim(),
                        password: passwordController.text,
                      ),
                    );
                  }
                },
                child: Text(l10n.selfTestContinueAction),
              ),
            ],
          );
        },
      );
    } finally {
      usernameController.dispose();
      passwordController.dispose();
    }
  }

  Future<void> _export(SelfTestRunResult result) async {
    final file = result.reportFile;
    if (file == null || _exporting || _reportDeleted) {
      return;
    }

    setState(() {
      _exporting = true;
    });

    try {
      final shareResult = await SharePlus.instance.share(
        ShareParams(
          files: <XFile>[XFile(file.path, mimeType: 'text/plain')],
          subject: 'NihongoHub Self-Test Report',
          title: 'NihongoHub Self-Test Report',
        ),
      );
      if (!mounted) {
        return;
      }

      final exported = shareResult.status != ShareResultStatus.dismissed;
      if (exported) {
        if (await file.exists()) {
          await file.delete();
        }
        if (!mounted) {
          return;
        }
        setState(() {
          _reportDeleted = true;
        });
        _showMessage(AppLocalizations.of(context).selfTestExported);
      } else {
        _showMessage(AppLocalizations.of(context).selfTestExportDismissed);
      }
    } catch (_) {
      if (mounted) {
        _showMessage(AppLocalizations.of(context).selfTestExportFailed);
      }
    } finally {
      if (mounted) {
        setState(() {
          _exporting = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _ResultSection extends StatelessWidget {
  const _ResultSection({
    required this.result,
    required this.checks,
    required this.reportDeleted,
    required this.exporting,
    required this.onExport,
    required this.onRunAgain,
  });

  final SelfTestRunResult result;
  final List<SelfTestCheck> checks;
  final bool reportDeleted;
  final bool exporting;
  final ValueChanged<SelfTestRunResult> onExport;
  final VoidCallback onRunAgain;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reportFile = result.reportFile;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.selfTestResultTitle,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                result.hasFailures
                    ? l10n.selfTestHasFailures
                    : l10n.selfTestAllPassed,
                style: TextStyle(
                  color: result.hasFailures
                      ? AppColors.error
                      : AppColors.success,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.selfTestSummary(
                  result.passed,
                  result.failed,
                  result.skipped,
                ),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              if (result.authMethod == null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.selfTestAuthFailed,
                  style: const TextStyle(
                    color: AppColors.warning,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ],
              if (reportFile != null && !reportDeleted) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  '${l10n.selfTestReportFileLabel}: '
                  '${reportFile.uri.pathSegments.last}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (reportFile != null && !reportDeleted) ...[
          AppButton(
            label: l10n.selfTestExportAction,
            isLoading: exporting,
            onPressed: exporting ? null : () => onExport(result),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.selfTestExportHint,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textTertiary, fontSize: 11),
          ),
        ] else if (reportFile == null)
          Text(
            l10n.selfTestNoReport,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textTertiary, fontSize: 11),
          )
        else
          Text(
            l10n.selfTestExported,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.success, fontSize: 11),
          ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var index = 0; index < checks.length; index++) ...[
                if (index > 0)
                  const Divider(height: 1, color: AppColors.border),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  child: _CheckTile(check: checks[index]),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        OutlinedButton.icon(
          onPressed: onRunAgain,
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: Text(l10n.selfTestRunAgainAction),
        ),
      ],
    );
  }
}

class _CheckTile extends StatelessWidget {
  const _CheckTile({required this.check});

  final SelfTestCheck check;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (label, color, icon) = switch (check.status) {
      SelfTestStatus.passed => (
        l10n.selfTestCheckPassed,
        AppColors.success,
        Icons.check_circle_outline_rounded,
      ),
      SelfTestStatus.failed => (
        l10n.selfTestCheckFailed,
        AppColors.error,
        Icons.error_outline_rounded,
      ),
      SelfTestStatus.skipped => (
        l10n.selfTestCheckSkipped,
        AppColors.warning,
        Icons.remove_circle_outline_rounded,
      ),
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      check.id,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              if (check.detail.isNotEmpty && check.detail != 'OK')
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    check.detail,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                      height: 1.35,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
