import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/design/typography.dart';
import 'package:sayed_saad_portfolio/core/localization/localized_text.dart';

/// Enables mouse and trackpad drag-scrolling on horizontal screenshot shelves.
class PortfolioScrollBehavior extends MaterialScrollBehavior {
  const PortfolioScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => <PointerDeviceKind>{
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };
}

/// Publishing state as a quiet pill: a lit dot and a label.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, this.isSand = true});

  final String label;

  /// Sand marks work that is live; the Nile dot marks everything in progress
  /// or archived.
  final bool isSand;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final accent = isSand ? colors.sand : colors.nileLight;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: Radii.subtle,
        border: Border.all(
          color: accent.withValues(alpha: 0.38),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.sm,
          vertical: 5,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: accent,
                shape: BoxShape.circle,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: accent.withValues(alpha: 0.65),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: type.label12.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A package or platform name as a crisp hover-reactive architectural chip.
class StackTag extends StatefulWidget {
  const StackTag({super.key, required this.label});

  final String label;

  @override
  State<StackTag> createState() => _StackTagState();
}

class _StackTagState extends State<StackTag> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final reduced = motionReduced(context);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: reduced ? Duration.zero : MotionTokens.instant,
        curve: MotionTokens.easeOut,
        decoration: BoxDecoration(
          color: _hovered
              ? colors.surface.withValues(alpha: 0.85)
              : colors.nightDeep.withValues(alpha: 0.65),
          borderRadius: Radii.subtle,
          border: Border.all(
            color: _hovered
                ? colors.nileLight.withValues(alpha: 0.45)
                : colors.line,
          ),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.sm,
          vertical: 5,
        ),
        child: Text(
          bidiIsolate(widget.label),
          style: type.label12.copyWith(
            color: _hovered ? colors.textPrimary : colors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
