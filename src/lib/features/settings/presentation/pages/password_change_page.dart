import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/errors/api_error_code.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../data/models/auth/saved_credentials.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/utils/auth_failure_handler.dart';

/// P11 password change page.
///
/// On success the saved password for the current server is updated, the local
/// token is cleared and the app returns to the login page for a fresh sign-in.
class PasswordChangePage extends ConsumerStatefulWidget {
  const PasswordChangePage({super.key});

  @override
  ConsumerState<PasswordChangePage> createState() => _PasswordChangePageState();
}

class _PasswordChangePageState extends ConsumerState<PasswordChangePage> {
  final _formKey = GlobalKey<FormState>();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  late final Future<SavedCredentials?> _savedCredentialsFuture;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isSubmitting = false;
  String? _localError;
  AppException? _error;

  @override
  void initState() {
    super.initState();
    _savedCredentialsFuture = ref
        .read(authControllerProvider.notifier)
        .loadSavedCredentialsForSession();
  }

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            l10n.passwordChangePageTitle,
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
                constraints: const BoxConstraints(maxWidth: 520),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _InfoBanner(message: l10n.passwordChangeInfo),
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppTextField(
                              label: l10n.newPasswordLabel,
                              hint: l10n.newPasswordHint,
                              prefixIcon: Icons.lock_outline_rounded,
                              controller: _newPasswordController,
                              enabled: !_isSubmitting,
                              obscureText: _obscureNew,
                              textInputAction: TextInputAction.next,
                              validator: _validateNewPassword,
                              suffixIcon: IconButton(
                                onPressed: _isSubmitting
                                    ? null
                                    : () {
                                        setState(() {
                                          _obscureNew = !_obscureNew;
                                        });
                                      },
                                tooltip: _obscureNew
                                    ? l10n.showPasswordTooltip
                                    : l10n.hidePasswordTooltip,
                                icon: Icon(
                                  _obscureNew
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 20,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(
                              label: l10n.confirmNewPasswordLabel,
                              hint: l10n.confirmNewPasswordHint,
                              prefixIcon: Icons.lock_reset_rounded,
                              controller: _confirmPasswordController,
                              enabled: !_isSubmitting,
                              obscureText: _obscureConfirm,
                              textInputAction: TextInputAction.done,
                              validator: _validateConfirmPassword,
                              onFieldSubmitted: (_) => _submit(),
                              suffixIcon: IconButton(
                                onPressed: _isSubmitting
                                    ? null
                                    : () {
                                        setState(() {
                                          _obscureConfirm = !_obscureConfirm;
                                        });
                                      },
                                tooltip: _obscureConfirm
                                    ? l10n.showPasswordTooltip
                                    : l10n.hidePasswordTooltip,
                                icon: Icon(
                                  _obscureConfirm
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 20,
                                ),
                              ),
                            ),
                            if (_localError != null) ...[
                              const SizedBox(height: AppSpacing.md),
                              _ErrorBanner(message: _localError!),
                            ],
                            if (_error != null) ...[
                              const SizedBox(height: AppSpacing.md),
                              _ErrorBanner(
                                message: ErrorMapper.userMessage(_error!, l10n),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.lg),
                            AppButton(
                              label: l10n.changePasswordAction,
                              isLoading: _isSubmitting,
                              onPressed: _isSubmitting ? null : _submit,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _validateNewPassword(String? value) {
    final l10n = AppLocalizations.of(context);
    final password = value ?? '';
    if (password.trim().isEmpty) {
      return l10n.validationNewPasswordRequired;
    }
    if (password.length < 8) {
      return l10n.validationPasswordMinLength;
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    final l10n = AppLocalizations.of(context);
    if (value != _newPasswordController.text) {
      return l10n.validationPasswordMismatch;
    }
    return null;
  }

  Future<void> _submit() async {
    if (_isSubmitting) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    setState(() {
      _localError = null;
      _error = null;
    });
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final newPassword = _newPasswordController.text;
    setState(() {
      _isSubmitting = true;
    });
    final saved = await _savedCredentialsFuture;
    if (!mounted) {
      return;
    }
    if (saved != null && saved.password == newPassword) {
      setState(() {
        _isSubmitting = false;
        _localError = l10n.validationPasswordSameAsOld;
      });
      return;
    }

    try {
      await ref
          .read(authControllerProvider.notifier)
          .changePassword(newPassword: newPassword);
      if (!mounted) {
        return;
      }
      final messenger = ScaffoldMessenger.of(context);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.passwordChangedPleaseLogin)),
        );
      Navigator.of(context).popUntil((route) => route.isFirst);
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      if (error.isAuthenticationFailure) {
        await handleAuthFailure(context, ref);
        return;
      }
      setState(() {
        _isSubmitting = false;
        if (error.apiCode == ApiErrorCode.invalidParameter) {
          _localError = l10n.passwordChangeRejected;
        } else {
          _error = error;
        }
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSubmitting = false;
        _error = AppException(AppErrorType.unknown, cause: error);
      });
    }
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.12)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.primary,
            size: 18,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.errorSurface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: AppColors.errorBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.error,
            size: 18,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: AppColors.error,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
