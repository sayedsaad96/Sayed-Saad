import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/link.dart';

import 'package:sayed_saad_portfolio/core/analytics/analytics.dart';
import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/design/typography.dart';
import 'package:sayed_saad_portfolio/core/widgets/glyphs.dart';

enum PortfolioButtonVariant {
  /// Sand fill with night text: the single primary action of a view.
  primary,
  secondary,
}

enum PortfolioButtonSize { regular, large }

/// Pill call to action. Focus is a foreground ring, so nothing shifts when it
/// appears, and hover only animates colour, shadow and the arrow's offset.
class PortfolioButton extends StatefulWidget {
  const PortfolioButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = PortfolioButtonVariant.primary,
    this.size = PortfolioButtonSize.regular,
    this.leading,
    this.trailingArrow = false,
    this.magnetic = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final PortfolioButtonVariant variant;
  final PortfolioButtonSize size;

  /// Small glyph drawn before the label.
  final Widget? leading;
  final bool trailingArrow;

  /// Pull toward the cursor on hover; reserve for focal actions.
  final bool magnetic;

  @override
  State<PortfolioButton> createState() => _PortfolioButtonState();
}

class _PortfolioButtonState extends State<PortfolioButton> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final reduced = motionReduced(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final duration = reduced ? Duration.zero : MotionTokens.quick;
    final enabled = widget.onPressed != null;
    final filled = widget.variant == PortfolioButtonVariant.primary;
    final large = widget.size == PortfolioButtonSize.large;

    final foreground = !enabled
        ? colors.textMuted
        : (filled ? colors.night : colors.textPrimary);
    final border = !enabled
        ? colors.line
        : (filled ? colors.sand : colors.lineStrong);
    final hoverBorder = filled
        ? Palette.sandBright
        : colors.nileLight.withValues(alpha: 0.85);
    final arrowShift = (!reduced && _hovered && enabled) ? 4.0 : 0.0;
    final lift = (!reduced && _hovered && enabled) ? (filled ? -2.0 : -1.5) : 0.0;

    final Widget content = AnimatedContainer(
      duration: duration,
      curve: MotionTokens.easeOut,
      transform: Matrix4.translationValues(0, lift, 0),
      padding: EdgeInsets.symmetric(
        horizontal: large ? Spacing.xl : Spacing.lg,
        vertical: large ? 15 : 12,
      ),
      decoration: BoxDecoration(
        color: !enabled
            ? colors.line
            : (filled
                  ? null
                  : (_hovered
                        ? colors.surface.withValues(alpha: 0.88)
                        : colors.nightRaised.withValues(alpha: 0.72))),
        gradient: (enabled && filled)
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: _hovered
                    ? <Color>[Palette.sandBright, colors.sand]
                    : <Color>[
                        Color.lerp(colors.sand, Palette.sandBright, 0.35)!,
                        colors.sand,
                      ],
              )
            : null,
        borderRadius: Radii.control,
        border: Border.all(color: (_hovered && enabled) ? hoverBorder : border),
        boxShadow: (!reduced && enabled)
            ? (filled
                  ? <BoxShadow>[
                      BoxShadow(
                        color: colors.sand.withValues(
                          alpha: _hovered ? 0.32 : 0.12,
                        ),
                        blurRadius: _hovered ? 26 : 16,
                        offset: Offset(0, _hovered ? 10 : 6),
                        spreadRadius: -6,
                      ),
                    ]
                  : (_hovered
                        ? <BoxShadow>[
                            BoxShadow(
                              color: colors.nileLight.withValues(alpha: 0.16),
                              blurRadius: 20,
                              spreadRadius: -6,
                            ),
                          ]
                        : const <BoxShadow>[]))
            : const <BoxShadow>[],
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: Radii.control,
        border: Border.all(
          color: _focused ? colors.nileLight : Colors.transparent,
          width: 2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.leading case final leading?) ...[
            leading,
            const SizedBox(width: Spacing.sm),
          ],
          Flexible(
            child: Text(
              widget.label,
              style: (large ? type.lead20 : type.body16).copyWith(
                color: foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (widget.trailingArrow) ...[
            const SizedBox(width: Spacing.sm),
            AnimatedContainer(
              duration: duration,
              curve: MotionTokens.easeOut,
              transform: Matrix4.translationValues(
                (rtl ? -1 : 1) * arrowShift,
                0,
                0,
              ),
              child: GlyphIcon(
                Glyph.arrowForward,
                size: large ? 20 : 18,
                color: foreground,
              ),
            ),
          ],
        ],
      ),
    );

    final Widget button = Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      excludeSemantics: true,
      child: PressScale(
        child: FocusableActionDetector(
          enabled: enabled,
          mouseCursor: enabled
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          onShowHoverHighlight: (value) => setState(() => _hovered = value),
          onShowFocusHighlight: (value) => setState(() => _focused = value),
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                widget.onPressed?.call();
                return null;
              },
            ),
          },
          child: GestureDetector(
            onTap: widget.onPressed,
            behavior: HitTestBehavior.opaque,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: content,
            ),
          ),
        ),
      ),
    );

    if (!widget.magnetic) return button;
    return Magnetic(child: button);
  }
}

/// Text link supporting in-app actions and real `<a href>` tags. The underline
/// spans the label and grows from the reading-start edge; `pill` turns the
/// link into a navigation chip with a soft highlight instead.
class PortfolioTextLink extends ConsumerStatefulWidget {
  const PortfolioTextLink({
    super.key,
    required this.label,
    this.onTap,
    this.externalUri,
    this.showArrow = false,
    this.isActive = false,
    this.pill = false,
    this.dense = false,
    this.outlined = false,
    this.textStyle,
    this.semanticLabel,
    this.leading,
  }) : assert(onTap != null || externalUri != null);

  final String label;
  final VoidCallback? onTap;
  final Uri? externalUri;

  final bool showArrow;
  final bool isActive;
  final bool pill;

  /// Trims the vertical breathing room while keeping the 44 px hit target,
  /// so long link lists can fit a short viewport without scrolling.
  final bool dense;

  /// Gives a [pill] link a hairline edge, for chips set on open ground
  /// rather than inside the navigation bar.
  final bool outlined;
  final TextStyle? textStyle;
  final String? semanticLabel;

  /// Small glyph drawn before the label.
  final Widget? leading;

  @override
  ConsumerState<PortfolioTextLink> createState() => _PortfolioTextLinkState();
}

class _PortfolioTextLinkState extends ConsumerState<PortfolioTextLink> {
  bool _hovered = false;
  bool _focused = false;

  Widget _buildContent(BuildContext context, VoidCallback? onActivate) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final reduced = motionReduced(context);
    final duration = reduced ? Duration.zero : MotionTokens.quick;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    final highlighted = _hovered || _focused;
    final textColor = (widget.isActive || highlighted)
        ? colors.textPrimary
        : colors.textSecondary;
    final arrowShift = (!reduced && _hovered) ? 4.0 : 0.0;

    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.leading case final leading?) ...[
          leading,
          const SizedBox(width: Spacing.sm),
        ],
        Flexible(
          child: Text(
            widget.label,
            style: (widget.textStyle ?? type.body16).copyWith(
              color: textColor,
              fontWeight: widget.isActive ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
        if (widget.showArrow) ...[
          const SizedBox(width: Spacing.sm),
          AnimatedContainer(
            duration: duration,
            curve: MotionTokens.easeOut,
            transform: Matrix4.translationValues(
              (rtl ? -1 : 1) * arrowShift,
              0,
              0,
            ),
            child: GlyphIcon(
              widget.externalUri != null
                  ? Glyph.arrowUpRight
                  : Glyph.arrowForward,
              size: 18,
              color: textColor,
            ),
          ),
        ],
      ],
    );

    final Widget body = widget.pill
        ? AnimatedContainer(
            duration: duration,
            curve: MotionTokens.easeOut,
            padding: const EdgeInsets.symmetric(
              horizontal: Spacing.md,
              vertical: Spacing.sm,
            ),
            decoration: BoxDecoration(
              color: widget.isActive
                  ? colors.nileLight.withValues(alpha: 0.16)
                  : (_hovered
                        ? colors.surface.withValues(alpha: 0.65)
                        : Colors.transparent),
              borderRadius: Radii.control,
              border: widget.outlined || widget.isActive
                  ? Border.all(
                      color: widget.isActive
                          ? colors.nileLight.withValues(alpha: 0.55)
                          : (_hovered ? colors.lineStrong : colors.line),
                    )
                  : null,
              boxShadow: (!reduced && (widget.isActive || (_hovered && widget.outlined)))
                  ? <BoxShadow>[
                      BoxShadow(
                        color: colors.nileLight.withValues(
                          alpha: widget.isActive ? 0.14 : 0.08,
                        ),
                        blurRadius: 16,
                        spreadRadius: -6,
                      ),
                    ]
                  : const <BoxShadow>[],
            ),
            child: row,
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              row,
              const SizedBox(height: 5),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(
                  begin: 0,
                  end: (highlighted || widget.isActive) ? 1 : 0,
                ),
                duration: duration,
                curve: MotionTokens.easeOut,
                builder: (context, value, child) => Transform.scale(
                  scaleX: value,
                  alignment: AlignmentDirectional.centerStart,
                  child: child,
                ),
                child: Container(
                  height: 1.5,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: <Color>[colors.nileLight, colors.sand],
                    ),
                  ),
                ),
              ),
            ],
          );

    return Semantics(
      link: true,
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel != null,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (value) => setState(() => _hovered = value),
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              onActivate?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          onTap: onActivate,
          behavior: HitTestBehavior.opaque,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 1,
            child: AnimatedContainer(
              duration: duration,
              padding: widget.pill || widget.dense
                  ? EdgeInsets.zero
                  : const EdgeInsets.symmetric(vertical: 10),
              foregroundDecoration: BoxDecoration(
                borderRadius: Radii.control,
                border: Border.all(
                  color: _focused ? colors.nileLight : Colors.transparent,
                  width: 2,
                ),
              ),
              child: IntrinsicWidth(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: body,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.externalUri != null) {
      return Link(
        uri: widget.externalUri,
        target: LinkTarget.blank,
        builder: (context, followLink) => _buildContent(context, () {
          ref
              .read(analyticsProvider)
              .track(
                'external_link_click',
                locale: Localizations.localeOf(context).languageCode,
                properties: <String, Object?>{
                  'url': widget.externalUri.toString(),
                  'label': widget.label,
                },
              );
          final follow = followLink;
          if (follow != null) unawaited(follow());
        }),
      );
    }
    return _buildContent(context, widget.onTap);
  }
}
