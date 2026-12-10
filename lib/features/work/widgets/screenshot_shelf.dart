import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/design/typography.dart';
import 'package:sayed_saad_portfolio/core/l10n/app_localizations.dart';
import 'package:sayed_saad_portfolio/core/widgets/device_fan.dart';
import 'package:sayed_saad_portfolio/core/widgets/glyphs.dart';
import 'package:sayed_saad_portfolio/features/work/domain/project.dart';
import 'package:sayed_saad_portfolio/features/work/widgets/project_badges.dart';

/// Horizontally scrolling row of phone-framed screenshots with explicit
/// aspect ratios, drag support, animated progress dots, and keyboard
/// accessible controls.
class ScreenshotShelf extends StatefulWidget {
  const ScreenshotShelf({
    super.key,
    required this.screenshots,
    this.itemHeight = 360,
    this.heroTag,
  });

  final List<ProjectScreenshot> screenshots;

  /// Height of one screen, not counting its bezel and caption.
  final double itemHeight;

  /// Shared-element tag given to the first screenshot's picture.
  final String? heroTag;

  @override
  State<ScreenshotShelf> createState() => _ScreenshotShelfState();
}

class _ScreenshotShelfState extends State<ScreenshotShelf> {
  final ScrollController _controller = ScrollController();
  int _activeIndex = 0;
  bool _atEnd = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_syncIndex);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncIndex();
    });
  }

  double get _step {
    final shots = widget.screenshots;
    if (shots.isEmpty) return 0;
    return widget.itemHeight * shots.first.aspectRatio +
        PhoneFrame.bezel * 2 +
        Spacing.lg;
  }

  void _syncIndex() {
    if (!_controller.hasClients || widget.screenshots.isEmpty) return;
    final position = _controller.position;
    final atEnd = position.pixels >= position.maxScrollExtent - 1;
    final step = _step;
    final next = step <= 0
        ? _activeIndex
        : (position.pixels / step).round().clamp(
            0,
            widget.screenshots.length - 1,
          );
    if (next != _activeIndex || atEnd != _atEnd) {
      setState(() {
        _activeIndex = next;
        _atEnd = atEnd;
      });
    }
  }

  void _scrollBy(int delta) {
    if (!_controller.hasClients || widget.screenshots.isEmpty) return;
    final target = (_controller.offset + delta * _step).clamp(
      0.0,
      _controller.position.maxScrollExtent,
    );
    if (motionReduced(context)) {
      _controller.jumpTo(target);
    } else {
      _controller.animateTo(
        target,
        duration: MotionTokens.enter,
        curve: MotionTokens.decelerate,
      );
    }
  }

  void _scrollToIndex(int index) {
    if (!_controller.hasClients || widget.screenshots.isEmpty) return;
    final target = (index * _step).clamp(
      0.0,
      _controller.position.maxScrollExtent,
    );
    if (motionReduced(context)) {
      _controller.jumpTo(target);
    } else {
      _controller.animateTo(
        target,
        duration: MotionTokens.enter,
        curve: MotionTokens.decelerate,
      );
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_syncIndex);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final reduced = motionReduced(context);
    final total = widget.screenshots.length;
    final current = math.min(_activeIndex + 1, total);

    // Captions may run to two lines and grow with the user's text size. The
    // budget also covers the list's own vertical padding (2 x sm) and the
    // gap between the phone and its caption.
    final textScale = (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(
      1.0,
      2.5,
    );
    final captionLine = 14 * (type.label14.height ?? 1.4) * textScale;
    final captionHeight = captionLine * 2 + Spacing.lg + Spacing.xl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: widget.itemHeight + PhoneFrame.bezel * 2 + captionHeight,
          // Fade the trailing edge while more screens are off-screen, so a
          // half-visible frame reads as a deliberate shelf rather than a
          // clipped image. At the far end the mask opens up again.
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (bounds) {
              final end = _atEnd ? 1.0 : 0.94;
              return LinearGradient(
                begin: AlignmentDirectional.centerStart,
                end: AlignmentDirectional.centerEnd,
                colors: const <Color>[
                  Colors.white,
                  Colors.white,
                  Color(0x00FFFFFF),
                ],
                stops: <double>[0, end, 1],
              ).createShader(bounds, textDirection: Directionality.of(context));
            },
            child: ScrollConfiguration(
              behavior: const PortfolioScrollBehavior(),
              child: ListView.separated(
                controller: _controller,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
                itemCount: total,
                separatorBuilder: (context, index) =>
                    const SizedBox(width: Spacing.lg),
                itemBuilder: (context, index) {
                  final item = widget.screenshots[index];
                  final itemWidth = widget.itemHeight * item.aspectRatio;
                  final picture = Image.asset(
                    item.assetPath,
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.medium,
                    cacheWidth: (itemWidth * 2).round(),
                  );
                  final leadTag = index == 0 ? widget.heroTag : null;
                  final Widget content = switch (leadTag) {
                    final tag? => Hero(tag: tag, child: picture),
                    null => picture,
                  };
                  return GestureDetector(
                    onTap: () => _scrollToIndex(index),
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: SizedBox(
                        width: itemWidth + PhoneFrame.bezel * 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PhoneFrame(
                              screenWidth: itemWidth,
                              screenHeight: widget.itemHeight,
                              semanticLabel: item.caption.of(context),
                              child: content,
                            ),
                            const SizedBox(height: Spacing.sm),
                            Text(
                              item.caption.of(context),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: type.label14.copyWith(
                                color: index == _activeIndex
                                    ? colors.textSecondary
                                    : colors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: Spacing.xs),
        Wrap(
          spacing: Spacing.xs,
          runSpacing: Spacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _ShelfStepButton(
              glyph: Glyph.arrowBack,
              label: l10n.shelfPrevLabel,
              onPressed: () => _scrollBy(-1),
            ),
            _ShelfStepButton(
              glyph: Glyph.arrowForward,
              label: l10n.shelfNextLabel,
              onPressed: () => _scrollBy(1),
            ),
            const SizedBox(width: Spacing.xs),
            for (var i = 0; i < total; i++)
              AnimatedContainer(
                duration: reduced ? Duration.zero : MotionTokens.base,
                curve: MotionTokens.easeOut,
                width: i == _activeIndex ? 24 : 8,
                height: 4,
                decoration: BoxDecoration(
                  color: i == _activeIndex ? colors.sand : colors.lineStrong,
                  borderRadius: Radii.subtle,
                ),
              ),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: Spacing.xs),
              child: Text(
                l10n.shelfCounter(current, total),
                style: type.telemetry(color: colors.textMuted),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ShelfStepButton extends StatefulWidget {
  const _ShelfStepButton({
    required this.glyph,
    required this.label,
    required this.onPressed,
  });

  final Glyph glyph;
  final String label;
  final VoidCallback onPressed;

  @override
  State<_ShelfStepButton> createState() => _ShelfStepButtonState();
}

class _ShelfStepButtonState extends State<_ShelfStepButton> {
  bool _focused = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final reduced = motionReduced(context);

    return Semantics(
      button: true,
      label: widget.label,
      excludeSemantics: true,
      child: PressScale(
        child: FocusableActionDetector(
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
            child: SizedBox(
              width: LayoutTokens.minTouchTarget,
              height: LayoutTokens.minTouchTarget,
              child: AnimatedContainer(
                duration: reduced ? Duration.zero : MotionTokens.quick,
                curve: MotionTokens.easeOut,
                decoration: BoxDecoration(
                  color: _hovered
                      ? colors.nileLight.withValues(alpha: 0.14)
                      : colors.nightDeep.withValues(alpha: 0.65),
                  borderRadius: Radii.control,
                  border: Border.all(
                    color: _hovered ? colors.nileLight : colors.line,
                  ),
                ),
                foregroundDecoration: BoxDecoration(
                  borderRadius: Radii.control,
                  border: Border.all(
                    color: _focused ? colors.nileLight : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Center(
                  child: GlyphIcon(
                    widget.glyph,
                    size: 18,
                    color: _hovered ? colors.textPrimary : colors.textSecondary,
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
