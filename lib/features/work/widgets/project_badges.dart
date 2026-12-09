import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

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

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.nightDeep.withValues(alpha: 0.72),
        borderRadius: Radii.subtle,
        border: Border.all(
          color: isSand
              ? colors.sand.withValues(alpha: 0.35)
              : colors.nileLight.withValues(alpha: 0.35),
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
                color: isSand ? colors.sand : colors.nileLight,
                shape: BoxShape.circle,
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

/// A package or platform name as a crisp architectural chip.
class StackTag extends StatelessWidget {
  const StackTag({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.nightDeep.withValues(alpha: 0.55),
        borderRadius: Radii.subtle,
        border: Border.all(color: colors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.sm,
          vertical: 5,
        ),
        child: Text(
          bidiIsolate(label),
          style: type.label12.copyWith(
            color: colors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
