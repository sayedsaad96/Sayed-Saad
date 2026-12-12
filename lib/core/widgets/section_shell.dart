import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/design/typography.dart';

/// Section grounds of the dark canvas.
enum SectionSurface {
  /// Deepest ground with a drifting aurora and film grain: the pages that
  /// open and close the story (hero, contact, case studies, dead ends).
  stage,

  /// The default page ground.
  night,

  /// A raised band that separates neighbouring sections.
  nightRaised,
}

/// Full-width band that centres its content in the content column and paints
/// the ground for one section.
///
/// [bleed] adds a full-width strip (a ticker, a closing rule) under the
/// centred content without side gutters, still on the section's own ground.
class SectionShell extends StatelessWidget {
  const SectionShell({
    super.key,
    required this.child,
    this.surface = SectionSurface.night,
    this.topBorder = false,
    this.verticalPadding,
    this.topPadding,
    this.bottomPadding,
    this.sectionKey,
    this.bleed,
  });

  final Widget child;
  final SectionSurface surface;
  final bool topBorder;

  /// Overrides the tier's vertical padding on both edges.
  final double? verticalPadding;

  /// Override one edge only; wins over [verticalPadding] on that edge.
  final double? topPadding;
  final double? bottomPadding;

  /// Key of the outermost band, used to measure the section while scrolling.
  final Key? sectionKey;

  /// Full-width content placed under the centred column.
  final Widget? bleed;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final ground = switch (surface) {
      SectionSurface.stage => colors.nightDeep,
      SectionSurface.night => colors.night,
      SectionSurface.nightRaised => colors.nightRaised,
    };

    final body = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final tier = LayoutTier.fromWidth(constraints.maxWidth);
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: LayoutTokens.maxContentWidth,
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    tier.gutter,
                    topPadding ?? verticalPadding ?? tier.bandVerticalPadding,
                    tier.gutter,
                    bottomPadding ??
                        verticalPadding ??
                        tier.bandVerticalPadding,
                  ),
                  child: child,
                ),
              ),
            );
          },
        ),
        ?bleed,
      ],
    );

    final Widget band;
    if (surface != SectionSurface.stage) {
      band = AmbientBandGlow(
        ground: ground,
        isRaised: surface == SectionSurface.nightRaised,
        child: body,
      );
    } else {
      band = Stack(
        children: [
          AuroraBackdrop(child: body),
          const Positioned.fill(child: GrainOverlay()),
        ],
      );
    }

    return Container(
      key: sectionKey,
      width: double.infinity,
      decoration: BoxDecoration(
        border: topBorder ? Border(top: BorderSide(color: colors.line)) : null,
      ),
      child: band,
    );
  }
}

/// Section opener: a hairline rule, a small overline label, a display title
/// and, on wide layouts, the lead set in the opposite column.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.indexLabel,
    this.lead,
    this.trailing,
    this.useDisplayXl = false,
    this.headingLevel = 2,
  });

  final String eyebrow;
  final String title;
  final String? indexLabel;
  final String? lead;
  final Widget? trailing;

  /// Steps the title up from the section scale to the page scale, for the
  /// few sections that open a stage.
  final bool useDisplayXl;
  final int headingLevel;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final tier = LayoutTier.fromWidth(constraints.maxWidth);

        final heading = Semantics(
          header: true,
          headingLevel: headingLevel,
          child: Text(
            title,
            style:
                (useDisplayXl
                        ? type.responsiveDisplayXl(tier)
                        : type.responsiveDisplayLg(tier))
                    .copyWith(color: colors.textPrimary),
          ),
        );
        final leadText = (lead == null || lead!.isEmpty)
            ? null
            : Text(
                lead!,
                style: type.body18.copyWith(color: colors.textSecondary),
              );
        final action = trailing;

        final Widget body;
        if (leadText == null) {
          body = heading;
        } else if (tier == LayoutTier.compact) {
          body = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              heading,
              const SizedBox(height: Spacing.md),
              ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: LayoutTokens.maxProseWidth,
                ),
                child: leadText,
              ),
            ],
          );
        } else {
          body = Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(flex: 7, child: heading),
              const SizedBox(width: Spacing.xxl),
              Expanded(
                flex: 5,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [leadText],
                ),
              ),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DrawnLine(
              gradient: LinearGradient(
                begin: AlignmentDirectional.centerStart,
                end: AlignmentDirectional.centerEnd,
                colors: <Color>[
                  colors.nileLight.withValues(alpha: 0.55),
                  colors.lineStrong,
                  colors.line.withValues(alpha: 0.25),
                ],
                stops: const <double>[0.0, 0.35, 1.0],
              ),
            ),
            const SizedBox(height: Spacing.lg),
            Row(
              children: [
                if (indexLabel case final index?) ...[
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.nightDeep.withValues(alpha: 0.8),
                      borderRadius: Radii.subtle,
                      border: Border.all(
                        color: colors.sand.withValues(alpha: 0.42),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      child: Text(
                        index,
                        style: type.telemetry(color: colors.sand),
                      ),
                    ),
                  ),
                  const SizedBox(width: Spacing.sm),
                  Container(width: 18, height: 1, color: colors.lineStrong),
                  const SizedBox(width: Spacing.sm),
                ] else ...[
                  Container(
                    width: 20,
                    height: 1.5,
                    color: colors.nileLight.withValues(alpha: 0.8),
                  ),
                  const SizedBox(width: Spacing.sm),
                ],
                Expanded(
                  child: Text(
                    eyebrow,
                    style: type.overline().copyWith(color: colors.nileLight),
                  ),
                ),
                if (action != null) ...[
                  const SizedBox(width: Spacing.lg),
                  action,
                ],
              ],
            ),
            const SizedBox(height: Spacing.md),
            body,
          ],
        );
      },
    );
  }
}
