import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';

/// A floating card that hosts the handwriting panel above the question.
///
/// It deliberately does not participate in the page's layout, so opening
/// handwriting no longer stretches or scrolls the whole question. The opacity
/// slider lets the user see the prompt through the canvas.
class FloatingHandwritingPanel extends StatefulWidget {
  const FloatingHandwritingPanel({
    super.key,
    required this.child,
    required this.onClose,
  });

  final Widget child;
  final VoidCallback onClose;

  @override
  State<FloatingHandwritingPanel> createState() =>
      _FloatingHandwritingPanelState();
}

class _FloatingHandwritingPanelState extends State<FloatingHandwritingPanel> {
  double _opacity = 0.94;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Opacity(
      opacity: _opacity,
      child: Material(
        elevation: 12,
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.xs,
                AppSpacing.xs,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.draw_outlined,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    l10n.practiceHandwritingOverlayTitle,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.opacity_rounded,
                    color: AppColors.textTertiary,
                    size: 18,
                  ),
                  SizedBox(
                    width: 96,
                    child: Slider(
                      value: _opacity,
                      min: 0.55,
                      max: 1,
                      onChanged: (value) => setState(() => _opacity = value),
                    ),
                  ),
                  IconButton(
                    onPressed: widget.onClose,
                    tooltip: l10n.practiceHandwritingUseKeyboard,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: widget.child,
            ),
          ],
        ),
      ),
    );
  }
}
