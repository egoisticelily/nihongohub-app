import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';

/// Login form card. Submission is delegated to [onLogin].
class LoginForm extends StatefulWidget {
  const LoginForm({
    super.key,
    required this.serverConfigured,
    required this.isLoading,
    required this.autoSavePassword,
    this.initialUsername,
    this.initialPassword,
    this.errorMessage,
    this.onLogin,
    this.onAutoSaveChanged,
    this.onInputChanged,
  });

  final bool serverConfigured;
  final bool isLoading;
  final bool autoSavePassword;
  final String? initialUsername;
  final String? initialPassword;
  final String? errorMessage;
  final Future<void> Function(
    String username,
    String password,
    bool savePassword,
  )?
  onLogin;
  final ValueChanged<bool>? onAutoSaveChanged;
  final VoidCallback? onInputChanged;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _usernameController.text = widget.initialUsername ?? '';
    _passwordController.text = widget.initialPassword ?? '';
  }

  @override
  void didUpdateWidget(covariant LoginForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialUsername != widget.initialUsername &&
        _usernameController.text.isEmpty) {
      _usernameController.text = widget.initialUsername ?? '';
    }
    if (oldWidget.initialPassword != widget.initialPassword &&
        _passwordController.text.isEmpty) {
      _passwordController.text = widget.initialPassword ?? '';
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canSubmit =
        widget.serverConfigured && !widget.isLoading && widget.onLogin != null;

    return Form(
      key: _formKey,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.loginTitle,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.loginDescription,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: l10n.usernameLabel,
              hint: l10n.usernameHint,
              prefixIcon: Icons.person_outline_rounded,
              controller: _usernameController,
              enabled: !widget.isLoading,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.next,
              validator: (value) {
                if ((value?.trim().isEmpty ?? true)) {
                  return l10n.validationUsernameRequired;
                }
                return null;
              },
              onChanged: (_) => widget.onInputChanged?.call(),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: l10n.passwordLabel,
              hint: l10n.passwordHint,
              prefixIcon: Icons.lock_outline_rounded,
              controller: _passwordController,
              enabled: !widget.isLoading,
              obscureText: _obscurePassword,
              keyboardType: TextInputType.visiblePassword,
              textInputAction: TextInputAction.done,
              validator: (value) {
                if ((value?.trim().isEmpty ?? true)) {
                  return l10n.validationPasswordRequired;
                }
                return null;
              },
              onChanged: (_) => widget.onInputChanged?.call(),
              onFieldSubmitted: canSubmit ? (_) => unawaited(_submit()) : null,
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
                tooltip: _obscurePassword
                    ? l10n.showPasswordTooltip
                    : l10n.hidePasswordTooltip,
                color: AppColors.textSecondary,
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(
                  Icons.bookmark_add_outlined,
                  color: AppColors.textTertiary,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.autoSavePasswordLabel,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.autoSavePasswordHint,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: widget.autoSavePassword,
                  onChanged:
                      widget.isLoading || widget.onAutoSaveChanged == null
                      ? null
                      : widget.onAutoSaveChanged,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: l10n.loginButton,
              isLoading: widget.isLoading,
              onPressed: canSubmit ? () => unawaited(_submit()) : null,
            ),
            const SizedBox(height: AppSpacing.sm + 4),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: _buildFooter(l10n),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter(AppLocalizations l10n) {
    if (!widget.serverConfigured) {
      return Text(
        l10n.loginBlockedByServer,
        key: const ValueKey('login-server-required'),
        textAlign: TextAlign.center,
        style: const TextStyle(color: AppColors.textTertiary, fontSize: 12),
      );
    }

    final message = widget.errorMessage;
    if (message == null) {
      return const SizedBox.shrink(key: ValueKey('login-error-empty'));
    }

    return Container(
      key: ValueKey(message),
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

  Future<void> _submit() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }
    final onLogin = widget.onLogin;
    if (onLogin == null) {
      return;
    }
    await onLogin(
      _usernameController.text.trim(),
      _passwordController.text,
      widget.autoSavePassword,
    );
  }
}
