import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/app/router/app_base_path.dart';
import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/design/typography.dart';
import 'package:sayed_saad_portfolio/core/l10n/app_localizations.dart';
import 'package:sayed_saad_portfolio/core/localization/localized_text.dart';
import 'package:sayed_saad_portfolio/core/widgets/app_shell.dart';
import 'package:sayed_saad_portfolio/core/widgets/portfolio_link.dart';
import 'package:sayed_saad_portfolio/core/widgets/section_shell.dart';

/// Architectural dead end: giant outlined `404` over a precision coordinate
/// blueprint plate, concise bilingual diagnosis, and direct routes home.
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = colors.nileLight.withValues(alpha: 0.85);

    final content = SectionShell(
      surface: SectionSurface.stage,
      topPadding: Spacing.xxxl,
      bottomPadding: Spacing.xxxl,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final codeSize = (constraints.maxWidth * 0.45).clamp(140.0, 260.0);

          return ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: LayoutTokens.maxProseWidth,
            ),
            child: AtelierPlate(
              borderRadius: Radii.panel,
              backgroundColor: colors.nightDeep.withValues(alpha: 0.84),
              borderColor: colors.lineStrong,
              accentColor: colors.nileLight,
              spotlight: true,
              padding: EdgeInsets.all(
                LayoutTier.fromWidth(constraints.maxWidth) == LayoutTier.compact
                    ? Spacing.lg
                    : Spacing.xxl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: Spacing.md,
                      runSpacing: Spacing.xs,
                      children: [
                        Text(
                          bidiIsolate('ERR / 404'),
                          style: type.telemetry(color: colors.sand),
                        ),
                        Text(
                          bidiIsolate('30.04° N · 31.24° E'),
                          style: type.telemetry(color: colors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Spacing.lg),
                  HeroReveal(
                    offsetY: 36,
                    blur: true,
                    child: ExcludeSemantics(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: const Alignment(-0.4, 0.0),
                            radius: 0.9,
                            colors: <Color>[
                              colors.nileLight.withValues(alpha: 0.14),
                              Colors.transparent,
                            ],
                          ),
                        ),
                        child: MediaQuery.withNoTextScaling(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              l10n.notFoundCode,
                              style: type.displayXl.copyWith(
                                fontSize: codeSize,
                                height: 0.9,
                                letterSpacing: -0.04 * codeSize,
                                foreground: outline,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: Spacing.lg),
                  HeroReveal(
                    delay: const Duration(milliseconds: 110),
                    offsetY: 20,
                    child: Semantics(
                      header: true,
                      headingLevel: 1,
                      child: Text(
                        l10n.notFoundTitle,
                        style: type
                            .responsiveDisplayLg(
                              LayoutTier.fromWidth(constraints.maxWidth),
                            )
                            .copyWith(color: colors.textPrimary),
                      ),
                    ),
                  ),
                  const SizedBox(height: Spacing.md),
                  HeroReveal(
                    delay: const Duration(milliseconds: 180),
                    offsetY: 16,
                    child: Text(
                      l10n.notFoundBody,
                      style: type.body18.copyWith(color: colors.textSecondary),
                    ),
                  ),
                  const SizedBox(height: Spacing.xl),
                  HeroReveal(
                    delay: const Duration(milliseconds: 240),
                    offsetY: 16,
                    child: Wrap(
                      spacing: Spacing.md,
                      runSpacing: Spacing.sm,
                      children: [
                        PortfolioButton(
                          label: l10n.notFoundGoHome,
                          onPressed: () => context.goApp('/'),
                          trailingArrow: true,
                          magnetic: true,
                        ),
                        PortfolioButton(
                          label: l10n.notFoundViewWork,
                          variant: PortfolioButtonVariant.secondary,
                          onPressed: () => context.goApp('/work'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    return AppShell(child: content);
  }
}
