import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/app/router/app_base_path.dart';
import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/design/typography.dart';
import 'package:sayed_saad_portfolio/core/l10n/app_localizations.dart';
import 'package:sayed_saad_portfolio/core/widgets/line_art.dart';
import 'package:sayed_saad_portfolio/core/widgets/portfolio_link.dart';
import 'package:sayed_saad_portfolio/core/widgets/section_shell.dart';
import 'package:sayed_saad_portfolio/features/content/data/site_content.dart';
import 'package:sayed_saad_portfolio/features/content/domain/content_models.dart';
import 'package:sayed_saad_portfolio/features/work/widgets/project_badges.dart';

/// Expertise as a true bento: six tiles of unequal width, each with a line
/// drawing, a claim, the packages behind it and the project that proves it.
class ExpertiseSection extends StatelessWidget {
  const ExpertiseSection({super.key, this.sectionKey});

  final Key? sectionKey;

  static const List<LineGlyph> _glyphs = <LineGlyph>[
    LineGlyph.interfaces,
    LineGlyph.layers,
    LineGlyph.storage,
    LineGlyph.cloud,
    LineGlyph.documents,
    LineGlyph.checks,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SectionShell(
      sectionKey: sectionKey,
      surface: SectionSurface.nightRaised,
      topBorder: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Column spans per row on a six-column grid.
          final rows = switch (LayoutTier.fromWidth(constraints.maxWidth)) {
            LayoutTier.compact => const <List<int>>[
              [6],
              [6],
              [6],
              [6],
              [6],
              [6],
            ],
            LayoutTier.medium => const <List<int>>[
              [3, 3],
              [3, 3],
              [3, 3],
            ],
            LayoutTier.expanded => const <List<int>>[
              [4, 2],
              [2, 4],
              [3, 3],
            ],
          };

          // Tiles are numbered down the grid regardless of how many columns
          // a row has, so each group always gets its own drawing.
          final grid = <Widget>[];
          var groupIndex = 0;
          for (final spans in rows) {
            final cells = <Widget>[];
            for (final span in spans) {
              if (cells.isNotEmpty) {
                cells.add(const SizedBox(width: Spacing.lg));
              }
              cells.add(
                Expanded(
                  flex: span,
                  child: ScrollReveal(
                    index: groupIndex,
                    child: _ExpertiseTile(
                      group: portfolioExpertise[groupIndex],
                      glyph: _glyphs[groupIndex],
                      wide: span >= 4,
                    ),
                  ),
                ),
              );
              groupIndex++;
            }
            grid.add(
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: cells,
                ),
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ScrollReveal(
                child: SectionHeader(
                  eyebrow: l10n.sectionExpertiseEyebrow,
                  title: l10n.sectionExpertiseTitle,
                  lead: l10n.sectionExpertiseLead,
                ),
              ),
              const SizedBox(height: Spacing.xl),
              for (var row = 0; row < grid.length; row++) ...[
                if (row > 0) const SizedBox(height: Spacing.lg),
                grid[row],
              ],
            ],
          );
        },
      ),
    );
  }
}

class _ExpertiseTile extends StatelessWidget {
  const _ExpertiseTile({
    required this.group,
    required this.glyph,
    required this.wide,
  });

  final ExpertiseGroup group;
  final LineGlyph glyph;

  /// Wide tiles set the drawing beside the text; square tiles stack it above.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);

    final claim = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          group.title.of(context),
          style: type.heading24.copyWith(color: colors.textPrimary),
        ),
        const SizedBox(height: Spacing.sm),
        Text(
          group.summary.of(context),
          style: type.body16.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: Spacing.md),
        Wrap(
          spacing: Spacing.xs,
          runSpacing: Spacing.xs,
          children: [
            for (final item in group.capabilities) StackTag(label: item),
          ],
        ),
      ],
    );

    return InteractiveCardSurface(
      borderRadius: Radii.card,
      padding: const EdgeInsets.all(Spacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: claim),
                const SizedBox(width: Spacing.xl),
                LineGlyphIcon(glyph),
              ],
            )
          else ...[
            LineGlyphIcon(glyph),
            const SizedBox(height: Spacing.lg),
            claim,
          ],
          Padding(
            padding: const EdgeInsets.only(top: Spacing.lg),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: PortfolioTextLink(
                label:
                    '${l10n.expertiseDemonstratedIn}: ${group.projectTitle.of(context)}',
                onTap: () => context.pushApp('/work/${group.projectSlug}'),
                showArrow: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
