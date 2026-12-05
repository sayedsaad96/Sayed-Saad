import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/design/typography.dart';
import 'package:sayed_saad_portfolio/core/l10n/app_localizations.dart';

/// First focusable element on the page that reveals itself on keyboard focus
/// and jumps focus directly to the main content landmark.
class SkipLink extends StatefulWidget {
  const SkipLink({super.key, required this.onActivate});

  final VoidCallback onActivate;

  @override
  State<SkipLink> createState() => _SkipLinkState();
}

class _SkipLinkState extends State<SkipLink> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final reduced = motionReduced(context);

    return Semantics(
      link: true,
      label: l10n.skipToContent,
      excludeSemantics: true,
      child: FocusableActionDetector(
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onActivate();
              return null;
            },
          ),
        },
        child: GestureDetector(
          onTap: widget.onActivate,
          child: AnimatedContainer(
            duration: reduced ? Duration.zero : MotionTokens.quick,
            curve: MotionTokens.easeOut,
            width: double.infinity,
            height: _focused ? 52 : 1,
            color: _focused ? colors.nightDeep : Colors.transparent,
            alignment: AlignmentDirectional.centerStart,
            padding: _focused
                ? const EdgeInsets.symmetric(
                    horizontal: Spacing.lg,
                    vertical: Spacing.xs,
                  )
                : EdgeInsets.zero,
            child: _focused
                ? DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.night,
                      borderRadius: Radii.control,
                      border: Border.all(color: colors.nileLight, width: 2),
                      boxShadow: PortfolioShadows.floating(colors),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Spacing.md,
                        vertical: Spacing.xs,
                      ),
                      child: Text(
                        l10n.skipToContent,
                        style: type.label14.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}
