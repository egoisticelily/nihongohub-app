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
  '-',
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
];
const List<String> _row3 = <String>['z', 'x', 'c', 'v', 'b', 'n', 'm'];

/// On-screen QWERTY romaji keyboard used for kana answers.
///
/// It only converts romaji to kana; it never predicts or converts kanji.
/// Small kana are typed with the `x` prefix (`xya` → ゃ) and ん is `nn`, so
/// the keyboard has no dedicated small-kana keys. The `-` key produces ー.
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
          padding: const EdgeInsets.fromLTRB(6, 8, 6, 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildRow(_row1, 10),
              const SizedBox(height: 6),
              _buildRow(_row2, 9),
              const SizedBox(height: 6),
              _buildRow(_row3, 7),
              const SizedBox(height: 6),
              _buildBottomRow(l10n),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(List<String> letters, int slotCount) {
    final sideSlots = (slotCount - letters.length) ~/ 2;
    return Row(
      children: [
        for (var i = 0; i < sideSlots; i++)
          const Expanded(flex: 2, child: SizedBox.shrink()),
        for (final letter in letters)
          Expanded(
            flex: 2,
            child: _RomajiKey(letter: letter, controller: controller),
          ),
        for (var i = 0; i < sideSlots; i++)
          const Expanded(flex: 2, child: SizedBox.shrink()),
      ],
    );
  }

  Widget _buildBottomRow(AppLocalizations l10n) {
    return Row(
      children: [
        const Expanded(flex: 8, child: SizedBox.shrink()),
        Expanded(
          flex: 2,
          child: _ToggleKey(
            label: controller.katakanaMode
                ? l10n.practiceSwitchHiragana
                : l10n.practiceSwitchKatakana,
            onTap: controller.toggleKatakanaMode,
          ),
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
  const _RomajiKey({required this.letter, required this.controller});

  final String letter;
  final KanaInputController controller;

  @override
  Widget build(BuildContext context) {
    return _KeyShell(
      backgroundColor: AppColors.fieldFill,
      onTap: () => controller.typeKey(letter),
      child: Text(
        letter,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

/// Switches the kana answer between hiragana and katakana.
class _ToggleKey extends StatelessWidget {
  const _ToggleKey({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _KeyShell(
      backgroundColor: AppColors.primary.withValues(alpha: 0.08),
      onTap: onTap,
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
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
          child: SizedBox(height: 46, child: Center(child: child)),
        ),
      ),
    );
  }
}
