import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/config/site_config.dart';
import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/design/typography.dart';
import 'package:sayed_saad_portfolio/core/l10n/app_localizations.dart';
import 'package:sayed_saad_portfolio/core/localization/locale_controller.dart';
import 'package:sayed_saad_portfolio/core/localization/localized_text.dart';
import 'package:sayed_saad_portfolio/core/widgets/brand_mark.dart';
import 'package:sayed_saad_portfolio/core/widgets/glyphs.dart';
import 'package:sayed_saad_portfolio/core/widgets/portfolio_link.dart';

/// Closing band on every page: the wordmark at display size, two link groups
/// (navigate, profiles), and the copyright row with a way back to the top.
class SiteFooter extends ConsumerWidget {
  const SiteFooter({
    super.key,
    required this.onNavigateHome,
    required this.onNavigateWork,
    required this.onNavigateFragment,
    required this.onNavigateTop,
  });

  final VoidCallback onNavigateHome;
  final VoidCallback onNavigateWork;
  final ValueChanged<String> onNavigateFragment;
  final VoidCallback onNavigateTop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final config = ref.watch(siteConfigProvider);
    final currentYear = DateTime.now().year;

    final navigate = <Widget>[
      PortfolioTextLink(label: l10n.navHome, onTap: onNavigateHome),
      PortfolioTextLink(label: l10n.navAllProjects, onTap: onNavigateWork),
      PortfolioTextLink(
        label: l10n.navServices,
        onTap: () => onNavigateFragment('services'),
      ),
      PortfolioTextLink(
        label: l10n.navAbout,
        onTap: () => onNavigateFragment('about'),
      ),
      PortfolioTextLink(
        label: l10n.navContact,
        onTap: () => onNavigateFragment('contact'),
      ),
    ];

    final profiles = <Widget>[
      if (config.githubUrl != null)
        PortfolioTextLink(
          label: l10n.linkGitHub,
          externalUri: config.githubUrl,
          showArrow: true,
        ),
      if (config.linkedinUrl != null)
        PortfolioTextLink(
          label: l10n.linkLinkedIn,
          externalUri: config.linkedinUrl,
          showArrow: true,
        ),
      if (config.googlePlayUrl != null)
        PortfolioTextLink(
          label: l10n.linkGooglePlay,
          externalUri: config.googlePlayUrl,
          showArrow: true,
        ),
      if (config.whatsappUri != null)
        PortfolioTextLink(
          label: l10n.linkWhatsApp,
          externalUri: config.whatsappUri,
          showArrow: true,
        ),
      PortfolioTextLink(
        label: l10n.languageToggleLabel,
        semanticLabel: l10n.languageToggleSemantic,
        onTap: () => ref.read(localeControllerProvider.notifier).toggle(),
      ),
    ];

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colors.nightDeep,
        gradient: RadialGradient(
          center: const Alignment(-0.55, -0.75),
          radius: 1.1,
          colors: <Color>[
            colors.nileLight.withValues(alpha: 0.05),
            colors.nightDeep,
          ],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 1,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: <Color>[
                  colors.line,
                  colors.nileLight.withValues(alpha: 0.55),
                  colors.sand.withValues(alpha: 0.45),
                  colors.line,
                ],
                stops: const <double>[0.0, 0.35, 0.65, 1.0],
              ),
            ),
          ),
          LayoutBuilder(
        builder: (context, constraints) {
          final tier = LayoutTier.fromWidth(constraints.maxWidth);
          final compact = tier == LayoutTier.compact;

          final isArabic = Localizations.localeOf(context).languageCode == 'ar';
          final oppositeName = lookupAppLocalizations(
            isArabic ? enLocale : arLocale,
          ).siteBrandName;

          final identity = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const BrandMark(size: 32),
                  const SizedBox(width: Spacing.md),
                  Text(
                    bidiIsolate('30.04° N · 31.24° E'),
                    style: type.telemetry(color: colors.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: Spacing.lg),
              Wrap(
                spacing: Spacing.md,
                runSpacing: Spacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ShaderMask(
                    blendMode: BlendMode.srcIn,
                    shaderCallback: (bounds) => LinearGradient(
                      begin: AlignmentDirectional.centerStart,
                      end: AlignmentDirectional.centerEnd,
                      colors: <Color>[colors.textPrimary, colors.nileLight],
                      stops: const <double>[0.45, 1.0],
                    ).createShader(
                      bounds,
                      textDirection: Directionality.of(context),
                    ),
                    child: Text(
                      l10n.siteBrandName,
                      style: type
                          .responsiveDisplayLg(tier)
                          .copyWith(color: colors.textPrimary),
                    ),
                  ),
                  ExcludeSemantics(
                    child: Text(
                      oppositeName,
                      textDirection: isArabic
                          ? TextDirection.ltr
                          : TextDirection.rtl,
                      style: type.heading24.copyWith(
                        color: colors.nileLight.withValues(alpha: 0.8),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Spacing.md),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Text(
                  l10n.siteBrandRole,
                  style: type.body18.copyWith(color: colors.textSecondary),
                ),
              ),
              const SizedBox(height: Spacing.xs),
              Text(
                l10n.siteLocationCairo,
                style: type.label14.copyWith(color: colors.textMuted),
              ),
            ],
          );

          Widget group(String heading, List<Widget> links) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  heading,
                  style: type.overline().copyWith(color: colors.textMuted),
                ),
                const SizedBox(height: Spacing.sm),
                ...links,
              ],
            );
          }

          return Padding(
            padding: EdgeInsets.fromLTRB(
              tier.gutter,
              compact ? Spacing.xxl : Spacing.xxxl,
              tier.gutter,
              Spacing.xl,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: LayoutTokens.maxContentWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (compact) ...[
                      identity,
                      const SizedBox(height: Spacing.xxl),
                      group(l10n.footerNavigateHeading, navigate),
                      const SizedBox(height: Spacing.xl),
                      group(l10n.footerProfilesHeading, profiles),
                    ] else
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 6, child: identity),
                          const SizedBox(width: Spacing.xxl),
                          Expanded(
                            flex: 3,
                            child: group(l10n.footerNavigateHeading, navigate),
                          ),
                          const SizedBox(width: Spacing.xl),
                          Expanded(
                            flex: 3,
                            child: group(l10n.footerProfilesHeading, profiles),
                          ),
                        ],
                      ),
                    const SizedBox(height: Spacing.xxl),
                    Container(height: 1, color: colors.line),
                    const SizedBox(height: Spacing.lg),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: Spacing.lg,
                      runSpacing: Spacing.md,
                      children: [
                        Text(
                          l10n.footerCopyright(currentYear),
                          style: type.label14.copyWith(color: colors.textMuted),
                        ),
                        _BackToTopButton(
                          label: l10n.footerBackToTop,
                          onPressed: onNavigateTop,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
          ),
        ],
      ),
    );
  }
}

class _BackToTopButton extends StatefulWidget {
  const _BackToTopButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  State<_BackToTopButton> createState() => _BackToTopButtonState();
}

class _BackToTopButtonState extends State<_BackToTopButton> {
  bool _focused = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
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
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsetsDirectional.only(end: Spacing.xs),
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
                  // Wraps onto a second line under large text scales rather
                  // than pushing the arrow out of its slot.
                  Flexible(
                    child: Text(
                      widget.label,
                      style: type.label14.copyWith(
                        color: _hovered
                            ? colors.textPrimary
                            : colors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: Spacing.sm),
                  AnimatedContainer(
                    duration: reduced ? Duration.zero : MotionTokens.quick,
                    curve: MotionTokens.easeOut,
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _hovered
                          ? colors.nileLight.withValues(alpha: 0.16)
                          : const Color(0x0CF4F3EC),
                      borderRadius: Radii.control,
                      border: Border.all(
                        color: _hovered ? colors.nileLight : colors.line,
                      ),
                      boxShadow: (!reduced && _hovered)
                          ? <BoxShadow>[
                              BoxShadow(
                                color: colors.nileLight.withValues(alpha: 0.20),
                                blurRadius: 16,
                                spreadRadius: -4,
                              ),
                            ]
                          : const <BoxShadow>[],
                    ),
                    child: Center(
                      child: AnimatedContainer(
                        duration: reduced ? Duration.zero : MotionTokens.quick,
                        curve: MotionTokens.easeOut,
                        transform: Matrix4.translationValues(
                          0,
                          _hovered ? -2 : 0,
                          0,
                        ),
                        child: const GlyphIcon(Glyph.arrowUp, size: 18),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
