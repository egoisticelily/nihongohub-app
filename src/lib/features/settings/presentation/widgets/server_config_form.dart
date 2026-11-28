import 'dart:async';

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
    this.confirmSave,
    this.showCard = true,
  });

  final ServerConfig? initialConfig;
  final ServerConfigService configService;

  /// Optional confirmation invoked immediately before saving. Returning false
  /// aborts the save without changing the form.
  final Future<bool> Function(ServerConfig config)? confirmSave;

  /// When false, the form is rendered without its own outer card so it can be
  /// embedded in a settings section card.
  final bool showCard;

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

    final form = Form(
      key: _formKey,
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
          Text(
            l10n.serverProtocolLabel,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(
                value: true,
                label: Text(l10n.serverProtocolHttps),
                icon: const Icon(Icons.lock_outline_rounded),
              ),
              ButtonSegment(
                value: false,
                label: Text(l10n.serverProtocolHttp),
                icon: const Icon(Icons.lock_open_rounded),
              ),
            ],
            selected: <bool>{_useHttps},
            onSelectionChanged: _isSaving
                ? null
                : (values) {
                    if (values.isNotEmpty) {
                      unawaited(_selectProtocol(values.first));
                    }
                  },
            showSelectedIcon: false,
          ),
          const SizedBox(height: 6),
          Text(
            _useHttps ? l10n.httpsEnabledHint : l10n.httpEnabledHint,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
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
    );

    return widget.showCard ? AppCard(child: form) : form;
  }

  Future<void> _selectProtocol(bool useHttps) async {
    if (useHttps || !_useHttps) {
      setState(() {
        _useHttps = useHttps;
      });
      return;
    }

    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.httpRiskConfirmTitle),
          content: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: AppColors.warning,
                size: 22,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  l10n.httpRiskConfirmMessage,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancelAction),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.warning,
                foregroundColor: Colors.white,
              ),
              child: Text(l10n.httpRiskContinueAction),
            ),
          ],
        );
      },
    );
    if (!mounted || confirmed != true) {
      return;
    }
    setState(() {
      _useHttps = false;
    });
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

    final confirmSave = widget.confirmSave;
    if (confirmSave != null) {
      final confirmed = await confirmSave(config);
      if (!mounted || !confirmed) {
        return;
      }
    }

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
