import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/design/typography.dart';
import 'package:sayed_saad_portfolio/core/l10n/app_localizations.dart';
import 'package:sayed_saad_portfolio/core/localization/locale_controller.dart';
import 'package:sayed_saad_portfolio/core/widgets/cairo_clock.dart';
import 'package:sayed_saad_portfolio/core/widgets/definition_list.dart';
import 'package:sayed_saad_portfolio/core/widgets/section_shell.dart';
import 'package:sayed_saad_portfolio/features/content/data/site_content.dart';

/// Who is behind the work: the portrait identity plate beside the story, and
/// the facts as a ruled list.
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
              eyebrow: l10n.sectionAboutEyebrow,
              title: l10n.sectionAboutTitle,
            ),
          );
          final identity = ScrollReveal(
            index: 1,
            child: _IdentityTile(tier: tier),
          );
          final story = ScrollReveal(
            index: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Selection is scoped to the prose only, so links and
                // controls around it keep their own pointer behaviour.
                Container(
                  padding: const EdgeInsetsDirectional.only(start: Spacing.md),
                  decoration: BoxDecoration(
                    border: BorderDirectional(
                      start: BorderSide(
                        color: colors.nileLight.withValues(alpha: 0.7),
                        width: 2,
                      ),
                    ),
                  ),
                  child: Text(
                    l10n.heroBrandStatement,
                    style: type.heading24.copyWith(color: colors.textPrimary),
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

/// Framed studio portrait above the name set in both scripts, the role, and
/// the live Cairo time.
class _IdentityTile extends StatelessWidget {
  const _IdentityTile({required this.tier});

  final LayoutTier tier;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final locale = Localizations.localeOf(context);
    final isArabic = locale.languageCode == 'ar';
    // The name in each language's own script and typeface.
    final latinName = lookupAppLocalizations(enLocale).siteBrandName;
    final arabicName = lookupAppLocalizations(arLocale).siteBrandName;
    final horizontalPad = tier == LayoutTier.expanded ? Spacing.xl : Spacing.lg;

    return GlassPanel(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Spacing.sm,
              Spacing.sm,
              Spacing.sm,
              0,
            ),
            child: _PortraitFrame(semanticLabel: l10n.aboutPortraitSemantic),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              horizontalPad,
              Spacing.lg,
              horizontalPad,
              horizontalPad,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isArabic) ...[
                  _NameLine(
                    text: arabicName,
                    style: type.heading24.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  _NameLine(
                    text: latinName,
                    textDirection: TextDirection.ltr,
                    style: type.heading24.copyWith(color: colors.nileLight),
                  ),
                ] else ...[
                  _NameLine(
                    text: latinName,
                    style: type.heading24.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  _NameLine(
                    text: arabicName,
                    textDirection: TextDirection.rtl,
                    style: type.heading24.copyWith(color: colors.nileLight),
                  ),
                ],
                const SizedBox(height: Spacing.sm),
                Text(
                  l10n.siteBrandRole,
                  style: type.body16.copyWith(color: colors.textSecondary),
                ),
                const SizedBox(height: Spacing.lg),
                Container(height: 1, color: colors.line),
                const SizedBox(height: Spacing.md),
                const CairoClock(),
                const SizedBox(height: Spacing.xs),
                Text(
                  l10n.siteLocationCairo,
                  style: type.label14.copyWith(color: colors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Concentric dark-framed portrait (`28px` panel radius minus `12px` inset).
class _PortraitFrame extends StatelessWidget {
  const _PortraitFrame({required this.semanticLabel});

  final String semanticLabel;

  static const BorderRadius _frameRadius = BorderRadius.all(
    Radius.circular(16),
  );

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final dpr = MediaQuery.devicePixelRatioOf(context);

    return Semantics(
      image: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: Container(
        decoration: BoxDecoration(
          color: colors.nightDeep,
          borderRadius: _frameRadius,
          boxShadow: PortfolioShadows.card(colors),
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: _frameRadius,
          border: Border.all(color: colors.lineStrong),
        ),
        child: ClipRRect(
          borderRadius: _frameRadius,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final logicalWidth = constraints.maxWidth.isFinite
                  ? constraints.maxWidth
                  : 360.0;
              final cacheWidth = (logicalWidth * dpr).round().clamp(240, 703);

              return AspectRatio(
                aspectRatio: 1.05,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      profilePortraitAsset,
                      fit: BoxFit.cover,
                      alignment: const Alignment(0, -0.22),
                      filterQuality: FilterQuality.medium,
                      cacheWidth: cacheWidth,
                      gaplessPlayback: true,
                    ),
                    // Soft bottom scrim grounds the suit edge into the card
                    // without tinting the face or shirt.
                    IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: const <double>[0.64, 1.0],
                            colors: <Color>[
                              Colors.transparent,
                              colors.nightDeep.withValues(alpha: 0.56),
                            ],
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
    );
  }
}

class _NameLine extends StatelessWidget {
  const _NameLine({
    required this.text,
    required this.style,
    this.textDirection,
  });

  final String text;
  final TextStyle style;
  final TextDirection? textDirection;

  @override
  Widget build(BuildContext context) {
    return Text(text, textDirection: textDirection, style: style);
  }
}
