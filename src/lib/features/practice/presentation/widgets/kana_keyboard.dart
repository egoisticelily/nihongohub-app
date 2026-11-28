import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../controllers/kana_input_controller.dart';

const List<String> _row1 = <String>[
  'q',
  'w',
  'e',
  'r',
  't',
  'y',
  'u',
  'i',
  'o',
  'p',
];
const List<String> _row2 = <String>[
  'a',
  's',
  'd',
  'f',
  'g',
  'h',
  'j',
  'k',
  'l',
  '-',
];
const List<String> _row3 = <String>['z', 'x', 'c', 'v', 'b', 'n', 'm'];

/// On-screen QWERTY romaji keyboard used for kana answers.
///
/// The layout follows a standard Japanese IME: three rows of equal key width,
/// the long-vowel mark at the end of the second row, and the hiragana/katakana
/// switch at the start of the third row. It never predicts or converts kanji.
class KanaKeyboard extends StatelessWidget {
  const KanaKeyboard({super.key, required this.controller});

  final KanaInputController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ColoredBox(
      color: AppColors.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 10, 6, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildLetterRow(_row1, l10n),
              const SizedBox(height: 8),
              _buildLetterRow(_row2, l10n),
              const SizedBox(height: 8),
              _buildLastRow(l10n),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLetterRow(List<String> letters, AppLocalizations l10n) {
    return Row(
      children: [
        for (final letter in letters)
          Expanded(
            child: _RomajiKey(
              letter: letter,
              label: letter == '-' ? l10n.practiceLongVowelKey : null,
              controller: controller,
            ),
          ),
      ],
    );
  }

  Widget _buildLastRow(AppLocalizations l10n) {
    return Row(
      children: [
        Expanded(
          child: _ToggleKey(
            label: controller.katakanaMode
                ? l10n.practiceKanaModeKatakana
                : l10n.practiceKanaModeHiragana,
            tooltip: l10n.practiceSwitchKanaScriptTooltip,
            onTap: controller.toggleKatakanaMode,
          ),
        ),
        for (final letter in _row3)
          Expanded(
            child: _RomajiKey(letter: letter, controller: controller),
          ),
        Expanded(
          flex: 2,
          child: _ControlKey(
            icon: Icons.backspace_outlined,
            onTap: controller.backspace,
          ),
        ),
      ],
    );
  }
}

class _RomajiKey extends StatelessWidget {
  const _RomajiKey({
    required this.letter,
    required this.controller,
    this.label,
  });

  final String letter;
  final String? label;
  final KanaInputController controller;

  @override
  Widget build(BuildContext context) {
    return _KeyShell(
      backgroundColor: AppColors.fieldFill,
      onTap: () => controller.typeKey(letter),
      child: Text(
        label ?? letter,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

/// Switches the kana answer between hiragana and katakana.
class _ToggleKey extends StatelessWidget {
  const _ToggleKey({
    required this.label,
    required this.tooltip,
    required this.onTap,
  });

  final String label;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: _KeyShell(
        backgroundColor: AppColors.primary.withValues(alpha: 0.08),
        onTap: onTap,
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}

class _ControlKey extends StatelessWidget {
  const _ControlKey({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _KeyShell(
      backgroundColor: AppColors.primary.withValues(alpha: 0.12),
      onTap: onTap,
      child: Icon(icon, size: 20, color: AppColors.primary),
    );
  }
}

class _KeyShell extends StatelessWidget {
  const _KeyShell({
    required this.backgroundColor,
    required this.onTap,
    required this.child,
  });

  final Color backgroundColor;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2.5),
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          onTap: onTap,
          child: SizedBox(height: 58, child: Center(child: child)),
        ),
      ),
    );
  }
}
