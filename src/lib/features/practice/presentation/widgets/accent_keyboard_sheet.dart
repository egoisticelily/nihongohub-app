import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';

/// Opens the in-app numeric keypad for the accent (音拍) answer.
///
/// Returns the new value, or null when the sheet is dismissed.
Future<String?> showAccentKeyboard({
  required BuildContext context,
  required String initialValue,
}) {
  return showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _AccentKeyboardSheet(initialValue: initialValue),
  );
}

class _AccentKeyboardSheet extends StatefulWidget {
  const _AccentKeyboardSheet({required this.initialValue});

  final String initialValue;

  @override
  State<_AccentKeyboardSheet> createState() => _AccentKeyboardSheetState();
}

class _AccentKeyboardSheetState extends State<_AccentKeyboardSheet> {
  late String _value = widget.initialValue;

  void _append(String digit) {
    if (_value.length >= 3) {
      return;
    }
    setState(() => _value = '$_value$digit');
  }

  void _backspace() {
    if (_value.isEmpty) {
      return;
    }
    setState(() => _value = _value.substring(0, _value.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.practiceAccentKeyboardTitle,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.practiceAccentInputHint,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.fieldFill,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Text(
                _value.isEmpty ? '—' : _value,
                style: TextStyle(
                  color: _value.isEmpty
                      ? AppColors.textTertiary
                      : AppColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            for (final row in const [
              ['1', '2', '3'],
              ['4', '5', '6'],
              ['7', '8', '9'],
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Row(
                  children: [
                    for (final digit in row)
                      Expanded(
                        child: _DigitKey(
                          label: digit,
                          onTap: () => _append(digit),
                        ),
                      ),
                  ],
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: _value.isEmpty
                        ? null
                        : () => setState(() => _value = ''),
                    child: Text(l10n.practiceAccentClearAction),
                  ),
                ),
                Expanded(
                  child: _DigitKey(label: '0', onTap: () => _append('0')),
                ),
                Expanded(
                  child: TextButton.icon(
                    onPressed: _value.isEmpty ? null : _backspace,
                    icon: const Icon(Icons.backspace_outlined, size: 18),
                    label: Text(l10n.deleteAction),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.cancelAction),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(_value),
                    child: Text(l10n.confirmAction),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DigitKey extends StatelessWidget {
  const _DigitKey({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: SizedBox(
        height: 52,
        child: OutlinedButton(
          onPressed: onTap,
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
