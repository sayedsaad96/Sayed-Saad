import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/app/router/app_base_path.dart';
import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/design/typography.dart';
import 'package:sayed_saad_portfolio/core/l10n/app_localizations.dart';
import 'package:sayed_saad_portfolio/core/widgets/app_shell.dart';
import 'package:sayed_saad_portfolio/core/widgets/portfolio_link.dart';
import 'package:sayed_saad_portfolio/core/widgets/section_shell.dart';

/// Dead end, set as one large outlined code above the explanation and the two
/// ways back. It brings its own page frame, so it works as a route of its
/// own and as the fallback inside another page's route.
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
          final codeSize = (constraints.maxWidth * 0.5).clamp(150.0, 300.0);

          return ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: LayoutTokens.maxProseWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HeroReveal(
                  offsetY: 40,
                  blur: true,
                  child: ExcludeSemantics(
                    child: MediaQuery.withNoTextScaling(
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
                const SizedBox(height: Spacing.lg),
                HeroReveal(
                  delay: const Duration(milliseconds: 120),
                  offsetY: 24,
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
                  delay: const Duration(milliseconds: 200),
                  offsetY: 20,
                  child: Text(
                    l10n.notFoundBody,
                    style: type.body18.copyWith(color: colors.textSecondary),
                  ),
                ),
                const SizedBox(height: Spacing.xl),
                HeroReveal(
                  delay: const Duration(milliseconds: 280),
                  offsetY: 20,
                  child: Wrap(
                    spacing: Spacing.md,
                    runSpacing: Spacing.sm,
                    children: [
                      PortfolioButton(
                        label: l10n.notFoundGoHome,
                        onPressed: () => context.goApp('/'),
                        trailingArrow: true,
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
          );
        },
      ),
    );

    return AppShell(child: content);
  }
}
