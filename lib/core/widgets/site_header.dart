import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/design/typography.dart';
import 'package:sayed_saad_portfolio/core/l10n/app_localizations.dart';
import 'package:sayed_saad_portfolio/core/localization/locale_controller.dart';
import 'package:sayed_saad_portfolio/core/widgets/brand_mark.dart';
import 'package:sayed_saad_portfolio/core/widgets/cairo_clock.dart';
import 'package:sayed_saad_portfolio/core/widgets/portfolio_link.dart';

class NavDestination {
  const NavDestination({
    required this.label,
    required this.onTap,
    this.isActive = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool isActive;
}

/// Floating navigation bar. It is transparent over the top of a page and
/// condenses into a frosted capsule once the page scrolls, with a reading
/// progress hairline along the very top edge.
class SiteHeader extends StatelessWidget {
  const SiteHeader({
    super.key,
    required this.isScrolled,
    this.scrollProgress = 0,
    required this.destinations,
    required this.onLogoTap,
    required this.currentLocale,
    required this.onSelectLocale,
    required this.onStartProject,
    required this.onOpenMenu,
    required this.isMenuOpen,
    required this.menuButtonFocusNode,
    this.clockOverride,
  });

  final bool isScrolled;
  final double scrollProgress;
  final List<NavDestination> destinations;
  final VoidCallback onLogoTap;
  final Locale currentLocale;
  final ValueChanged<Locale> onSelectLocale;
  final VoidCallback onStartProject;
  final VoidCallback onOpenMenu;
  final bool isMenuOpen;
  final FocusNode menuButtonFocusNode;
  final DateTime? clockOverride;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = PortfolioColors.of(context);
    final reduced = motionReduced(context);
    final duration = reduced ? Duration.zero : MotionTokens.base;
    final textScale = (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(
      1.0,
      2.5,
    );

    return _ChromeSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 2.5,
            width: double.infinity,
            child: Transform.scale(
              scaleX: scrollProgress.clamp(0.0, 1.0),
              alignment: AlignmentDirectional.centerStart,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [colors.nileLight, colors.sand],
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: colors.nileLight.withValues(alpha: 0.45),
                      blurRadius: 10,
                    ),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final tier = LayoutTier.fromWidth(constraints.maxWidth);
                return Padding(
                  padding: EdgeInsets.fromLTRB(
                    tier.gutter,
                    Spacing.sm + 4,
                    tier.gutter,
                    Spacing.sm,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: LayoutTokens.maxContentWidth,
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final width = constraints.maxWidth;
                          final showInlineNav =
                              tier == LayoutTier.expanded &&
                              width >= 1000 * textScale;
                          final showClock = width >= 900 * textScale;
                          final showCallToAction = width >= 1180 * textScale;
                          // On phone widths the wordmark needs the room the
                          // language switch would take; the compact menu
                          // already offers the same switch just below.
                          final showLocaleSwitch =
                              width >= 480 * textScale.clamp(1.0, 1.3);

                          return Stack(
                            children: [
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: AnimatedOpacity(
                                    opacity: isScrolled ? 1 : 0,
                                    duration: duration,
                                    curve: MotionTokens.easeOut,
                                    child: ClipRRect(
                                      borderRadius: Radii.card,
                                      child: BackdropFilter(
                                        filter: ui.ImageFilter.blur(
                                          sigmaX: 18,
                                          sigmaY: 18,
                                        ),
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: <Color>[
                                                colors.nightRaised.withValues(
                                                  alpha: 0.94,
                                                ),
                                                colors.nightDeep.withValues(
                                                  alpha: 0.92,
                                                ),
                                              ],
                                            ),
                                            borderRadius: Radii.card,
                                            border: Border.all(
                                              color: colors.lineStrong,
                                            ),
                                            boxShadow:
                                                PortfolioShadows.floating(
                                                  colors,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 0,
                                child: IgnorePointer(
                                  child: AnimatedOpacity(
                                    opacity: isScrolled ? 0 : 1,
                                    duration: duration,
                                    child: Container(
                                      height: 1,
                                      color: colors.line,
                                    ),
                                  ),
                                ),
                              ),
                              AnimatedPadding(
                                duration: duration,
                                curve: MotionTokens.easeOut,
                                padding: EdgeInsets.symmetric(
                                  horizontal: isScrolled ? Spacing.md : 0,
                                  vertical: Spacing.sm,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Align(
                                        alignment:
                                            AlignmentDirectional.centerStart,
                                        child: _BrandWordmark(
                                          name: l10n.siteBrandName,
                                          onTap: onLogoTap,
                                        ),
                                      ),
                                    ),
                                    if (showClock) ...[
                                      const SizedBox(width: Spacing.md),
                                      CairoClock(nowOverride: clockOverride),
                                    ],
                                    if (showInlineNav) ...[
                                      const SizedBox(width: Spacing.lg),
                                      for (final item in destinations) ...[
                                        PortfolioTextLink(
                                          label: item.label,
                                          onTap: item.onTap,
                                          isActive: item.isActive,
                                          pill: true,
                                        ),
                                        const SizedBox(width: Spacing.xxs),
                                      ],
                                    ],
                                    const SizedBox(width: Spacing.sm),
                                    if (showLocaleSwitch)
                                      _LocaleSwitch(
                                        locale: currentLocale,
                                        onSelect: onSelectLocale,
                                      ),
                                    if (showCallToAction) ...[
                                      const SizedBox(width: Spacing.md),
                                      PortfolioButton(
                                        label: l10n.headerCtaStartProject,
                                        trailingArrow: true,
                                        onPressed: onStartProject,
                                      ),
                                    ],
                                    if (!showInlineNav) ...[
                                      const SizedBox(width: Spacing.sm),
                                      // Holds its slot while the menu is up, so the
                                      // bar does not shift beneath the frosted
                                      // layer; the overlay then owns the only
                                      // close control, in this same spot.
                                      Visibility(
                                        visible: !isMenuOpen,
                                        maintainSize: true,
                                        maintainAnimation: true,
                                        maintainState: true,
                                        child: _ChromeIconButton(
                                          focusNode: menuButtonFocusNode,
                                          icon: Icons.menu,
                                          label: l10n.menuOpenLabel,
                                          onPressed: onOpenMenu,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Gives the floating chrome a text style of its own. It sits outside every
/// page's `Material`, so without this its text would inherit the app-wide
/// fallback style, which flags such text with a yellow double underline.
class _ChromeSurface extends StatelessWidget {
  const _ChromeSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(type: MaterialType.transparency, child: child);
  }
}

class _BrandWordmark extends StatefulWidget {
  const _BrandWordmark({required this.name, required this.onTap});

  final String name;
  final VoidCallback onTap;

  @override
  State<_BrandWordmark> createState() => _BrandWordmarkState();
}

class _BrandWordmarkState extends State<_BrandWordmark> {
  bool _focused = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);

    return Semantics(
      link: true,
      label: widget.name,
      excludeSemantics: true,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        onShowHoverHighlight: (value) => setState(() => _hovered = value),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          onTap: widget.onTap,
          behavior: HitTestBehavior.opaque,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(
              horizontal: Spacing.sm,
              vertical: Spacing.xs,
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
                const BrandMark(),
                const SizedBox(width: Spacing.sm),
                Flexible(
                  child: Text(
                    widget.name,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: type.heading24.copyWith(
                      color: _hovered ? colors.nileLight : colors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Two-option language switch with a thumb that slides to the selection.
class _LocaleSwitch extends StatelessWidget {
  const _LocaleSwitch({required this.locale, required this.onSelect});

  final Locale locale;
  final ValueChanged<Locale> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = PortfolioColors.of(context);
    final reduced = motionReduced(context);
    final duration = reduced ? Duration.zero : MotionTokens.base;
    final isArabic = locale.languageCode == 'ar';

    // Under large text the control grows a little so its labels are never
    // clipped, while the labels themselves stop at 135%.
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final growth = textScale.clamp(1.0, 1.35);

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.35,
      child: Container(
        width: 140 * growth,
        height: 40 + (growth - 1) * 20,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: colors.nightDeep.withValues(alpha: 0.78),
          borderRadius: Radii.control,
          border: Border.all(color: colors.lineStrong),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedAlign(
                  duration: duration,
                  curve: MotionTokens.decelerate,
                  alignment: isArabic
                      ? AlignmentDirectional.centerEnd
                      : AlignmentDirectional.centerStart,
                  child: FractionallySizedBox(
                    widthFactor: 0.5,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: <Color>[
                            colors.nileLight.withValues(alpha: 0.22),
                            colors.nileLight.withValues(alpha: 0.10),
                          ],
                        ),
                        borderRadius: Radii.subtle,
                        border: Border.all(
                          color: colors.nileLight.withValues(alpha: 0.55),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: _LocaleSegment(
                    // Language autonyms stay in their own script.
                    label: l10n.languageAutonymEnglish,
                    semantic: l10n.languageSwitchToEnglish,
                    selected: !isArabic,
                    onSelect: () => onSelect(enLocale),
                  ),
                ),
                Expanded(
                  child: _LocaleSegment(
                    label: l10n.languageAutonymArabic,
                    semantic: l10n.languageSwitchToArabic,
                    selected: isArabic,
                    onSelect: () => onSelect(arLocale),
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

class _LocaleSegment extends StatefulWidget {
  const _LocaleSegment({
    required this.label,
    required this.semantic,
    required this.selected,
    required this.onSelect,
  });

  final String label;
  final String semantic;
  final bool selected;
  final VoidCallback onSelect;

  @override
  State<_LocaleSegment> createState() => _LocaleSegmentState();
}

class _LocaleSegmentState extends State<_LocaleSegment> {
  bool _focused = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);

    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.semantic,
      excludeSemantics: true,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        onShowHoverHighlight: (value) => setState(() => _hovered = value),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onSelect();
              return null;
            },
          ),
        },
        child: GestureDetector(
          onTap: widget.onSelect,
          behavior: HitTestBehavior.opaque,
          child: Container(
            alignment: Alignment.center,
            foregroundDecoration: BoxDecoration(
              borderRadius: Radii.pill,
              border: Border.all(
                color: _focused ? colors.nileLight : Colors.transparent,
                width: 2,
              ),
            ),
            child: Text(
              widget.label,
              maxLines: 1,
              style: type.label14.copyWith(
                color: widget.selected
                    ? colors.textPrimary
                    : (_hovered ? colors.textSecondary : colors.textMuted),
                fontWeight: widget.selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Circular 44px control shared by the header's menu toggle and the overlay's
/// close button, so the two trade places under the finger without moving.
class _ChromeIconButton extends StatefulWidget {
  const _ChromeIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.focusNode,
    this.autofocus = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<_ChromeIconButton> createState() => _ChromeIconButtonState();
}

class _ChromeIconButtonState extends State<_ChromeIconButton> {
  bool _focused = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    return Semantics(
      button: true,
      label: widget.label,
      excludeSemantics: true,
      child: FocusableActionDetector(
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        onShowHoverHighlight: (value) => setState(() => _hovered = value),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onPressed();
              return null;
            },
          ),
        },
        child: GestureDetector(
          onTap: widget.onPressed,
          behavior: HitTestBehavior.opaque,
          child: Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _hovered
                  ? const Color(0x1AF4F3EC)
                  : const Color(0x0CF4F3EC),
              borderRadius: Radii.control,
              border: Border.all(
                color: _hovered ? colors.lineStrong : colors.line,
              ),
            ),
            foregroundDecoration: BoxDecoration(
              borderRadius: Radii.control,
              border: Border.all(
                color: _focused ? colors.nileLight : Colors.transparent,
                width: 2,
              ),
            ),
            child: Icon(widget.icon, color: colors.textPrimary, size: 22),
          ),
        ),
      ),
    );
  }
}

/// Full-screen navigation for compact widths: frosted stage, large links that
/// stagger in, a real focus trap, and Escape to dismiss. It stays mounted
/// until its exit animation finishes, then reports back through [onClosed].
class CompactNavOverlay extends StatefulWidget {
  const CompactNavOverlay({
    super.key,
    required this.open,
    required this.destinations,
    required this.currentLocale,
    required this.onSelectLocale,
    required this.onStartProject,
    required this.onLogoTap,
    required this.onClose,
    required this.onClosed,
    this.clockOverride,
  });

  final bool open;
  final List<NavDestination> destinations;
  final Locale currentLocale;
  final ValueChanged<Locale> onSelectLocale;
  final VoidCallback onStartProject;
  final VoidCallback onLogoTap;
  final VoidCallback onClose;
  final VoidCallback onClosed;
  final DateTime? clockOverride;

  @override
  State<CompactNavOverlay> createState() => _CompactNavOverlayState();
}

class _CompactNavOverlayState extends State<CompactNavOverlay>
    with SingleTickerProviderStateMixin {
  final FocusScopeNode _scopeNode = FocusScopeNode(
    debugLabel: 'compactNavScope',
  );
  final FocusNode _closeButtonFocusNode = FocusNode(
    debugLabel: 'compactNavClose',
  );
  late final AnimationController _controller;
  late final CurvedAnimation _reveal;
  late final List<CurvedAnimation> _itemReveals;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _reveal = CurvedAnimation(
      parent: _controller,
      curve: MotionTokens.decelerate,
      reverseCurve: MotionTokens.accelerate,
    );
    _itemReveals = <CurvedAnimation>[
      for (var i = 0; i < widget.destinations.length; i++)
        CurvedAnimation(
          parent: _controller,
          curve: Interval(
            (i * 0.05).clamp(0.0, 0.6),
            (i * 0.05 + 0.4).clamp(0.0, 1.0),
            curve: MotionTokens.decelerate,
          ),
          reverseCurve: MotionTokens.accelerate,
        ),
    ];
    _controller.addStatusListener(_handleStatus);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _closeButtonFocusNode.canRequestFocus) {
        _closeButtonFocusNode.requestFocus();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _controller.duration = motionReduced(context)
        ? Duration.zero
        : const Duration(milliseconds: 380);
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant CompactNavOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.open != widget.open) {
      if (widget.open) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  void _handleStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed) widget.onClosed();
  }

  void _select(NavDestination destination) {
    widget.onClose();
    destination.onTap();
  }

  @override
  void dispose() {
    for (final animation in _itemReveals) {
      animation.dispose();
    }
    _reveal.dispose();
    _controller.dispose();
    _closeButtonFocusNode.dispose();
    _scopeNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final tier = LayoutTier.fromWidth(MediaQuery.sizeOf(context).width);
    final topInset = MediaQuery.paddingOf(context).top;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    // The top row lands exactly where the floating bar's own wordmark and
    // menu toggle sit, so the two appear to trade places rather than jump.
    final insets = EdgeInsets.fromLTRB(
      tier.gutter,
      topInset + 2 + Spacing.sm + 4 + Spacing.sm,
      tier.gutter,
      bottomInset + Spacing.xl,
    );

    return Positioned.fill(
      child: _ChromeSurface(
        child: FadeTransition(
          opacity: _reveal,
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Container(
              color: colors.nightDeep.withValues(alpha: 0.90),
              child: GestureDetector(
                onTap: widget.onClose,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: insets,
                  child: FocusScope(
                    node: _scopeNode,
                    onKeyEvent: (_, event) {
                      if (event is KeyDownEvent &&
                          event.logicalKey == LogicalKeyboardKey.escape) {
                        widget.onClose();
                        return KeyEventResult.handled;
                      }
                      return KeyEventResult.ignored;
                    },
                    child: FocusTraversalGroup(
                      policy: OrderedTraversalPolicy(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: _BrandWordmark(
                                    name: l10n.siteBrandName,
                                    onTap: () {
                                      widget.onClose();
                                      widget.onLogoTap();
                                    },
                                  ),
                                ),
                              ),
                              _ChromeIconButton(
                                focusNode: _closeButtonFocusNode,
                                autofocus: true,
                                icon: Icons.close,
                                label: l10n.menuCloseLabel,
                                onPressed: widget.onClose,
                              ),
                            ],
                          ),
                          const SizedBox(height: Spacing.lg),
                          Container(height: 1, color: colors.line),
                          const SizedBox(height: Spacing.md),
                          // The links take whatever the fixed rows leave them
                          // and only scroll once large text outgrows that.
                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (
                                    var i = 0;
                                    i < widget.destinations.length;
                                    i++
                                  )
                                    _OverlayLink(
                                      animation: _itemReveals[i],
                                      child: MouseRegion(
                                        cursor: SystemMouseCursors.click,
                                        child: GestureDetector(
                                          behavior: HitTestBehavior.opaque,
                                          onTap: () =>
                                              _select(widget.destinations[i]),
                                          child: Container(
                                            decoration: BoxDecoration(
                                              border: Border(
                                                bottom: BorderSide(
                                                  color: colors.line,
                                                ),
                                              ),
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              vertical: Spacing.xs,
                                            ),
                                            child: Row(
                                              children: [
                                                Text(
                                                  '0${i + 1}',
                                                  style: type.telemetry(
                                                    color:
                                                        widget
                                                            .destinations[i]
                                                            .isActive
                                                        ? colors.nileLight
                                                        : colors.textMuted,
                                                  ),
                                                ),
                                                const SizedBox(
                                                  width: Spacing.md,
                                                ),
                                                Expanded(
                                                  child: PortfolioTextLink(
                                                    label: widget
                                                        .destinations[i]
                                                        .label,
                                                    textStyle: type
                                                        .responsiveDisplayMd(
                                                          tier,
                                                        ),
                                                    isActive: widget
                                                        .destinations[i]
                                                        .isActive,
                                                    dense: true,
                                                    showArrow: true,
                                                    onTap: () => _select(
                                                      widget.destinations[i],
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: Spacing.xxl),
                          Wrap(
                            alignment: WrapAlignment.start,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: Spacing.md,
                            runSpacing: Spacing.md,
                            children: [
                              _LocaleSwitch(
                                locale: widget.currentLocale,
                                onSelect: widget.onSelectLocale,
                              ),
                              CairoClock(nowOverride: widget.clockOverride),
                            ],
                          ),
                          const SizedBox(height: Spacing.lg),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: PortfolioButton(
                              label: l10n.headerCtaStartProject,
                              size: PortfolioButtonSize.large,
                              trailingArrow: true,
                              onPressed: () {
                                widget.onClose();
                                widget.onStartProject();
                              },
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
        ),
      ),
    );
  }
}

/// Drives one staggered entrance for an overlay link.
class _OverlayLink extends StatelessWidget {
  const _OverlayLink({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final value = animation.value;
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 18),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
