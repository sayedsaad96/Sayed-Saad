import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/design/typography.dart';
import 'package:sayed_saad_portfolio/core/l10n/app_localizations.dart';
import 'package:sayed_saad_portfolio/core/localization/locale_controller.dart';
import 'package:sayed_saad_portfolio/core/localization/localized_text.dart';
import 'package:sayed_saad_portfolio/core/widgets/cairo_clock.dart';
import 'package:sayed_saad_portfolio/core/widgets/definition_list.dart';
import 'package:sayed_saad_portfolio/core/widgets/section_shell.dart';
import 'package:sayed_saad_portfolio/features/content/data/site_content.dart';

/// Who is behind the work: an unboxed portrait monograph calibrated with
/// architectural corner marks and warm-obsidian scrim, beside the brand
/// thesis, narrative, and ruled facts.
class AboutSection extends StatelessWidget {
  const AboutSection({super.key, this.sectionKey});

  final Key? sectionKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);

    return SectionShell(
      sectionKey: sectionKey,
      surface: SectionSurface.night,
      topBorder: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tier = LayoutTier.fromWidth(constraints.maxWidth);
          final compact = tier == LayoutTier.compact;

          final header = ScrollReveal(
            child: SectionHeader(
              indexLabel: '03',
              eyebrow: l10n.sectionAboutEyebrow,
              title: l10n.sectionAboutTitle,
            ),
          );
          final identity = ScrollReveal(
            index: 1,
            child: const _IdentityMonograph(),
          );
          final story = ScrollReveal(
            index: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AtelierPlate(
                  borderRadius: Radii.card,
                  backgroundColor: colors.nightRaised.withValues(alpha: 0.85),
                  borderColor: colors.lineStrong,
                  accentColor: colors.sand,
                  spotlight: true,
                  padding: const EdgeInsets.symmetric(
                    horizontal: Spacing.lg,
                    vertical: Spacing.md,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 3,
                        height: 32,
                        decoration: BoxDecoration(
                          borderRadius: Radii.pill,
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: <Color>[colors.sand, colors.nileLight],
                          ),
                        ),
                      ),
                      const SizedBox(width: Spacing.md),
                      Expanded(
                        child: Text(
                          l10n.heroBrandStatement,
                          style: type.heading24.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Spacing.lg),
                SelectionArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (
                        var i = 0;
                        i < portfolioAbout.paragraphs.length;
                        i++
                      ) ...[
                        Text(
                          portfolioAbout.paragraphs[i].of(context),
                          style: PortfolioTypography.of(context).body18
                              .copyWith(
                                color: PortfolioColors.of(context)
                                    .textSecondary,
                              ),
                        ),
                        if (i + 1 < portfolioAbout.paragraphs.length)
                          const SizedBox(height: Spacing.md),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: Spacing.xl),
                DefinitionList(
                  entries: <DefinitionEntry>[
                    for (final fact in portfolioAbout.facts)
                      (
                        label: fact.label.of(context),
                        value: fact.value.of(context),
                      ),
                  ],
                ),
              ],
            ),
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              const SizedBox(height: Spacing.xl),
              if (compact) ...[
                identity,
                const SizedBox(height: Spacing.xl),
                story,
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: identity),
                    const SizedBox(width: Spacing.xxl),
                    Expanded(flex: 7, child: story),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Editorial portrait framed with precision corner marks and an open bilingual
/// plinth underneath (avoiding a boxed card-around-a-card).
class _IdentityMonograph extends StatelessWidget {
  const _IdentityMonograph();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final locale = Localizations.localeOf(context);
    final isArabic = locale.languageCode == 'ar';
    final latinName = lookupAppLocalizations(enLocale).siteBrandName;
    final arabicName = lookupAppLocalizations(arLocale).siteBrandName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Parallax(
          factor: 0.03,
          maxShift: 16,
          child: _PortraitFrame(semanticLabel: l10n.aboutPortraitSemantic),
        ),
        const SizedBox(height: Spacing.lg),
        Container(height: 1, color: colors.lineStrong),
        const SizedBox(height: Spacing.md),
        Wrap(
          spacing: Spacing.sm,
          runSpacing: Spacing.xxs,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              isArabic ? arabicName : latinName,
              style: type.heading24.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              isArabic ? latinName : arabicName,
              textDirection: isArabic ? TextDirection.ltr : TextDirection.rtl,
              style: type.lead20.copyWith(
                color: colors.nileLight,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: Spacing.xs),
        Text(
          l10n.siteBrandRole,
          style: type.body16.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: Spacing.md),
        Container(height: 1, color: colors.line),
        const SizedBox(height: Spacing.sm),
        Wrap(
          spacing: Spacing.md,
          runSpacing: Spacing.xs,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const CairoClock(),
            Text(
              '${l10n.siteLocationCairo} · ${bidiIsolate('30.04° N')}',
              style: type.telemetry(color: colors.textMuted),
            ),
          ],
        ),
      ],
    );
  }
}

/// Architectural portrait frame with warm emerald-obsidian calibration gradient,
/// subtle hover micro-zoom, corner crosshair ticks, and ambient back-glow.
class _PortraitFrame extends StatefulWidget {
  const _PortraitFrame({required this.semanticLabel});

  final String semanticLabel;

  @override
  State<_PortraitFrame> createState() => _PortraitFrameState();
}

class _PortraitFrameState extends State<_PortraitFrame> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final reduced = motionReduced(context);
    final dpr = MediaQuery.devicePixelRatioOf(context);

    return Semantics(
      image: true,
      label: widget.semanticLabel,
      excludeSemantics: true,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: CustomPaint(
          foregroundPainter: _CornerTicksPainter(
            color: colors.sand.withValues(alpha: _hovered ? 0.95 : 0.78),
          ),
          child: AnimatedContainer(
            duration: reduced ? Duration.zero : MotionTokens.base,
            curve: MotionTokens.easeOut,
            decoration: BoxDecoration(
              color: colors.nightDeep,
              borderRadius: Radii.control,
              border: Border.all(
                color: _hovered
                    ? colors.nileLight.withValues(alpha: 0.45)
                    : colors.lineStrong,
              ),
              boxShadow: PortfolioShadows.card(
                colors,
                hovered: _hovered && !reduced,
              ),
            ),
            child: ClipRRect(
              borderRadius: Radii.control,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final logicalWidth = constraints.maxWidth.isFinite
                      ? constraints.maxWidth
                      : 360.0;
                  final cacheWidth = (logicalWidth * dpr).round().clamp(
                    240,
                    703,
                  );

                  return AspectRatio(
                    aspectRatio: 1.0,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        AnimatedScale(
                          scale: (!reduced && _hovered) ? 1.03 : 1.0,
                          duration: reduced ? Duration.zero : MotionTokens.enter,
                          curve: MotionTokens.decelerate,
                          child: Image.asset(
                            profilePortraitAsset,
                            fit: BoxFit.cover,
                            alignment: const Alignment(0, -0.22),
                            filterQuality: FilterQuality.medium,
                            cacheWidth: cacheWidth,
                            gaplessPlayback: true,
                          ),
                        ),
                        // Subtle edge vignette integrates the studio photo
                        // cleanly into the obsidian-teal ground.
                        IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: RadialGradient(
                                center: const Alignment(0, -0.2),
                                radius: 0.92,
                                colors: <Color>[
                                  Colors.transparent,
                                  colors.nightDeep.withValues(alpha: 0.62),
                                ],
                                stops: const <double>[0.52, 1.0],
                              ),
                            ),
                          ),
                        ),
                        IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                stops: const <double>[0.58, 1.0],
                                colors: <Color>[
                                  Colors.transparent,
                                  colors.nightDeep.withValues(alpha: 0.78),
                                ],
                              ),
                            ),
                          ),
                        ),
                        PositionedDirectional(
                          bottom: Spacing.md,
                          start: Spacing.md,
                          child: ExcludeSemantics(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: colors.nightDeep.withValues(alpha: 0.82),
                                borderRadius: Radii.pill,
                                border: Border.all(color: colors.lineStrong),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: Spacing.sm,
                                  vertical: 5,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    PulsingBeacon(
                                      color: colors.nileLight,
                                      size: 5,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '${l10n.siteLocationCairo} · ${bidiIsolate('30.04° N')}',
                                      style: type.telemetry(
                                        color: colors.textPrimary,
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
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CornerTicksPainter extends CustomPainter {
  const _CornerTicksPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const len = 14.0;
    const inset = 10.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.square;

    // Top-left
    canvas
      ..drawLine(
        const Offset(inset, inset),
        const Offset(inset + len, inset),
        paint,
      )
      ..drawLine(
        const Offset(inset, inset),
        const Offset(inset, inset + len),
        paint,
      );
    // Top-right
    canvas
      ..drawLine(
        Offset(size.width - inset, inset),
        Offset(size.width - inset - len, inset),
        paint,
      )
      ..drawLine(
        Offset(size.width - inset, inset),
        Offset(size.width - inset, inset + len),
        paint,
      );
    // Bottom-left
    canvas
      ..drawLine(
        Offset(inset, size.height - inset),
        Offset(inset + len, size.height - inset),
        paint,
      )
      ..drawLine(
        Offset(inset, size.height - inset),
        Offset(inset, size.height - inset - len),
        paint,
      );
    // Bottom-right
    canvas
      ..drawLine(
        Offset(size.width - inset, size.height - inset),
        Offset(size.width - inset - len, size.height - inset),
        paint,
      )
      ..drawLine(
        Offset(size.width - inset, size.height - inset),
        Offset(size.width - inset, size.height - inset - len),
        paint,
      );
  }

  @override
  bool shouldRepaint(_CornerTicksPainter oldDelegate) =>
      oldDelegate.color != color;
}
