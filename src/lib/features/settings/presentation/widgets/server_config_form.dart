import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/logging/log_messages.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../data/models/server/server_config.dart';
import '../../../../services/server_config/server_config_service.dart';

/// Server URL form. It returns a [ServerConfig] when the user saves.
class ServerConfigForm extends StatefulWidget {
  const ServerConfigForm({
    super.key,
    this.initialConfig,
    required this.configService,
  });

  final ServerConfig? initialConfig;
  final ServerConfigService configService;

  @override
  State<ServerConfigForm> createState() => _ServerConfigFormState();
}

class _ServerConfigFormState extends State<ServerConfigForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _hostController;
  late final TextEditingController _portController;
  late bool _useHttps;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final config = widget.initialConfig;
    _hostController = TextEditingController(text: config?.host ?? '');
    _portController = TextEditingController(
      text: config?.port?.toString() ?? '',
    );
    _useHttps = config?.useHttps ?? true;
  }

  @override
  void dispose() {
    _hostController.dispose();
    _portController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final host = _hostController.text.trim();
    final port = _portController.text.trim();
    final parsedPort = port.isEmpty ? null : int.tryParse(port);
    final previewConfig = ServerConfig(
      host: host,
      port: parsedPort,
      useHttps: _useHttps,
    );
    final preview = host.isEmpty
        ? l10n.finalAddressEmpty
        : previewConfig.apiBaseUrl;

    return Form(
      key: _formKey,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              label: l10n.serverHostLabel,
              hint: l10n.serverHostHint,
              prefixIcon: Icons.dns_outlined,
              controller: _hostController,
              enabled: !_isSaving,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.next,
              validator: (value) => AppValidators.serverHost(value, l10n),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: l10n.serverPortLabel,
              hint: l10n.serverPortHint,
              prefixIcon: Icons.numbers,
              controller: _portController,
              enabled: !_isSaving,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              validator: (value) => AppValidators.serverPort(value, l10n),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: 12,
              ),
              decoration: BoxDecoration(
                color: AppColors.fieldFill,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: (_useHttps ? AppColors.primary : AppColors.warning)
                          .withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    ),
                    child: Icon(
                      _useHttps
                          ? Icons.lock_outline_rounded
                          : Icons.lock_open_rounded,
                      color: _useHttps ? AppColors.primary : AppColors.warning,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm + 2),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.enableHttps,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _useHttps
                              ? l10n.httpsEnabledHint
                              : l10n.httpEnabledHint,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _useHttps,
                    onChanged: _isSaving
                        ? null
                        : (value) {
                            setState(() {
                              _useHttps = value;
                            });
                          },
                  ),
                ],
              ),
            ),
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 200),
              crossFadeState: _useHttps
                  ? CrossFadeState.showFirst
                  : CrossFadeState.showSecond,
              firstChild: const SizedBox.shrink(),
              secondChild: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: AppSpacing.md),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.warningSurface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  border: Border.all(color: AppColors.warningBorder),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.warning,
                      size: 18,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        l10n.httpWarning,
                        style: const TextStyle(
                          color: AppColors.warning,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.fieldFill,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.finalAddressLabel,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    preview,
                    style: TextStyle(
                      color: host.isEmpty
                          ? AppColors.textTertiary
                          : AppColors.textPrimary,
                      fontSize: 13,
                      fontFamily: 'monospace',
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: l10n.saveButton,
              isLoading: _isSaving,
              onPressed: _isSaving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) {
      AppLogger.debug(AppLogMessages.serverValidationFailed);
      return;
    }

    final host = _hostController.text.trim();
    final port = _portController.text.trim();
    final config = ServerConfig(
      host: host,
      port: port.isEmpty ? null : int.parse(port),
      useHttps: _useHttps,
    );

    setState(() {
      _isSaving = true;
    });

    try {
      await widget.configService.save(config);
    } catch (error, stackTrace) {
      AppLogger.error(
        AppLogMessages.serverSettingsSaveFailed,
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _isSaving = false;
      });
      final messenger = ScaffoldMessenger.of(context);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.serverSettingsSaveFailed)));
      return;
    }

    if (!mounted) {
      return;
    }
    Navigator.of(context).pop(config);
  }
}
