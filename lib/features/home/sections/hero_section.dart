import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/config/site_config.dart';
import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/design/typography.dart';
import 'package:sayed_saad_portfolio/core/l10n/app_localizations.dart';
import 'package:sayed_saad_portfolio/core/localization/locale_controller.dart';
import 'package:sayed_saad_portfolio/core/localization/localized_text.dart';
import 'package:sayed_saad_portfolio/core/widgets/device_fan.dart';
import 'package:sayed_saad_portfolio/core/widgets/glyphs.dart';
import 'package:sayed_saad_portfolio/core/widgets/portfolio_link.dart';
import 'package:sayed_saad_portfolio/core/widgets/section_shell.dart';
import 'package:sayed_saad_portfolio/features/work/data/projects.dart';

/// Opening stage under drifting aurora light: the headline rises out of its
/// own line, its echo in the other language follows, then the lead, the focal
/// call to action and the proof line, one beat each. A fan of real Talia
/// screens floats beside the copy and drifts with the page.
class HeroSection extends ConsumerWidget {
  const HeroSection({
    super.key,
    required this.onStartProject,
    required this.onSeeWork,
    required this.onOpenAllProjects,
  });

  final VoidCallback onStartProject;
  final VoidCallback onSeeWork;
  final VoidCallback onOpenAllProjects;

  /// Time between one hero element entering and the next.
  static const Duration _beat = Duration(milliseconds: 80);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = PortfolioColors.of(context);
    final locale = Localizations.localeOf(context);
    final isArabic = locale.languageCode == 'ar';
    final textScale = MediaQuery.textScalerOf(context).scale(100) / 100;
    final type = PortfolioTypography.forLocale(locale, textScale: textScale);
    final oppositeType = PortfolioTypography.forLocale(
      isArabic ? enLocale : arLocale,
      textScale: textScale,
    );
    final config = ref.watch(siteConfigProvider);

    // The headline said again in the other language: the studio's signature.
    const secondaryHeadlineAr = 'فكرتك. في أيدي عملائك. تُستخدم كلَّ يوم.';
    const secondaryHeadlineEn =
        "Your idea. In your customers' hands. Used every day.";

    final talia = findProjectBySlug('talia-quran')!;
    // The wings carry store screenshots of the same app, so every screen on
    // the stage is verified media.
    final startShot = talia.screenshots[1];
    final endShot = talia.screenshots[3];

    Widget screen(String asset, Size size) => Image.asset(
      asset,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.medium,
      cacheWidth: (size.width * 2).round(),
    );

    return SectionShell(
      surface: SectionSurface.stage,
      topPadding: Spacing.xxxl,
      bottomPadding: 0,
      bleed: _StackTicker(items: talia.stack),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tier = LayoutTier.fromWidth(constraints.maxWidth);
          final expanded = tier == LayoutTier.expanded;

          final eyebrow = HeroReveal(
            offsetY: 12,
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 1,
                  color: colors.nileLight.withValues(alpha: 0.7),
                ),
                const SizedBox(width: Spacing.sm),
                Flexible(
                  child: Text(
                    l10n.heroEyebrow,
                    style: type.overline().copyWith(color: colors.nileLight),
                  ),
                ),
              ],
            ),
          );

          final headline = HeroReveal(
            delay: _beat,
            offsetY: 48,
            masked: true,
            child: Semantics(
              header: true,
              headingLevel: 1,
              child: Text(
                l10n.heroHeadline,
                style: type
                    .responsiveHero(tier)
                    .copyWith(color: colors.textPrimary),
              ),
            ),
          );

          final echo = HeroReveal(
            delay: _beat * 2,
            offsetY: 18,
            child: ExcludeSemantics(
              child: Text(
                isArabic ? secondaryHeadlineEn : secondaryHeadlineAr,
                textDirection: isArabic ? TextDirection.ltr : TextDirection.rtl,
                textAlign: isArabic ? TextAlign.right : TextAlign.left,
                style: oppositeType.lead20.copyWith(
                  color: colors.nileLight,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          );

          final brandStatement = HeroReveal(
            delay: _beat * 3,
            offsetY: 16,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 18,
                  height: 1,
                  color: colors.sand.withValues(alpha: 0.85),
                ),
                const SizedBox(width: Spacing.sm),
                Flexible(
                  child: Text(
                    l10n.heroBrandStatement,
                    style: type.label14.copyWith(
                      color: colors.sand,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ],
            ),
          );

          final lead = HeroReveal(
            delay: _beat * 4,
            offsetY: 24,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Text(
                l10n.heroSubheadline,
                style: type.lead20.copyWith(color: colors.textSecondary),
              ),
            ),
          );

          final actions = HeroReveal(
            delay: _beat * 5,
            offsetY: 20,
            child: Wrap(
              spacing: Spacing.md,
              runSpacing: Spacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                PortfolioButton(
                  label: l10n.heroCtaStartProject,
                  size: PortfolioButtonSize.large,
                  trailingArrow: true,
                  magnetic: true,
                  onPressed: onStartProject,
                ),
                PortfolioButton(
                  label: l10n.heroCtaSeeWork,
                  size: PortfolioButtonSize.large,
                  variant: PortfolioButtonVariant.secondary,
                  onPressed: onSeeWork,
                ),
              ],
            ),
          );

          final proof = HeroReveal(
            delay: _beat * 6,
            offsetY: 16,
            child: Wrap(
              spacing: Spacing.lg,
              runSpacing: Spacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GlyphIcon(Glyph.check, size: 16, color: colors.sand),
                    const SizedBox(width: Spacing.xs),
                    Flexible(
                      child: Text(
                        l10n.heroProofLine,
                        style: type.body16.copyWith(
                          color: colors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                if (config.googlePlayUrl != null)
                  PortfolioTextLink(
                    label: l10n.heroProofLink,
                    externalUri: config.googlePlayUrl,
                    showArrow: true,
                  ),
                PortfolioTextLink(
                  label: l10n.workAllProjectsLink,
                  onTap: onOpenAllProjects,
                  showArrow: true,
                ),
              ],
            ),
          );

          final copy = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              eyebrow,
              const SizedBox(height: Spacing.lg),
              headline,
              const SizedBox(height: Spacing.md),
              echo,
              const SizedBox(height: Spacing.lg),
              brandStatement,
              const SizedBox(height: Spacing.md),
              lead,
              const SizedBox(height: Spacing.xl),
              actions,
              const SizedBox(height: Spacing.xl),
              proof,
            ],
          );

          final fan = Align(
            alignment: Alignment.center,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: expanded ? 460 : 380),
              child: Parallax(
                child: InteractiveDeviceFrame(
                  child: DeviceFan(
                    centerLabel: l10n.heroPhoneCaption,
                    startLabel: startShot.caption.of(context),
                    endLabel: endShot.caption.of(context),
                    center: (context, size) =>
                        screen(heroTaliaScreenshotAsset, size),
                    start: (context, size) => screen(startShot.assetPath, size),
                    end: (context, size) => screen(endShot.assetPath, size),
                    // The centre phone lands first; the wings follow it out.
                    wrap: (phone, index) => HeroReveal(
                      delay: Duration(milliseconds: index == 1 ? 160 : 300),
                      offsetY: 36,
                      fromScale: 0.9,
                      child: phone,
                    ),
                  ),
                ),
              ),
            ),
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (expanded)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: 7, child: copy),
                    const SizedBox(width: Spacing.xxl),
                    Expanded(flex: 5, child: fan),
                  ],
                )
              else ...[
                copy,
                const SizedBox(height: Spacing.xxl),
                fan,
              ],
              const SizedBox(height: Spacing.xxxl + 8),
            ],
          );
        },
      ),
    );
  }
}

/// Full-width ticker of the technologies behind the featured app. It is
/// decoration, so it is hidden from assistive technology and stops entirely
/// under reduced motion.
class _StackTicker extends StatelessWidget {
  const _StackTicker({required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);

    return ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: Spacing.sm + 2),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: colors.line),
            bottom: BorderSide(color: colors.line),
          ),
        ),
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (bounds) => const LinearGradient(
            colors: <Color>[
              Color(0x00FFFFFF),
              Color(0xFFFFFFFF),
              Color(0xFFFFFFFF),
              Color(0x00FFFFFF),
            ],
            stops: <double>[0, 0.08, 0.92, 1],
          ).createShader(bounds),
          child: Marquee(
            children: <Widget>[
              for (final item in items) ...[
                _TickerItem(label: item),
                const SizedBox(width: Spacing.xxxl),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TickerItem extends StatelessWidget {
  const _TickerItem({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 5,
          height: 5,
          transform: Matrix4.rotationZ(0.7854),
          color: colors.nileLight.withValues(alpha: 0.8),
        ),
        const SizedBox(width: Spacing.sm),
        Text(
          bidiIsolate(label),
          style: type.label14.copyWith(color: colors.textSecondary),
        ),
      ],
    );
  }
}
