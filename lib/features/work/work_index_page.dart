import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/app/router/app_base_path.dart';
import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/design/typography.dart';
import 'package:sayed_saad_portfolio/core/l10n/app_localizations.dart';
import 'package:sayed_saad_portfolio/core/widgets/app_shell.dart';
import 'package:sayed_saad_portfolio/core/widgets/section_shell.dart';
import 'package:sayed_saad_portfolio/features/work/data/projects.dart';
import 'package:sayed_saad_portfolio/features/work/domain/project.dart';
import 'package:sayed_saad_portfolio/features/work/widgets/project_plate.dart';

/// Every project on one page: the title at page scale, then the published
/// work and the work in progress, each led by its most complete card.
class WorkIndexPage extends StatelessWidget {
  const WorkIndexPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final published = portfolioProjects
        .where((project) => project.status == ProjectStatus.published)
        .toList();
    final inDevelopment = portfolioProjects
        .where((project) => project.status == ProjectStatus.inDevelopment)
        .toList();

    void open(String slug) => context.pushApp('/work/$slug');

    return AppShell(
      child: SectionShell(
        surface: SectionSurface.night,
        topPadding: Spacing.xxxl,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final tier = LayoutTier.fromWidth(constraints.maxWidth);
            final featured = published.firstWhere(
              (project) => project.slug == 'talia-quran',
              orElse: () => published.first,
            );
            final rest = published
                .where((project) => project.slug != featured.slug)
                .toList();

            final Widget grid;
            if (tier == LayoutTier.compact) {
              grid = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < rest.length; i++) ...[
                    if (i > 0) const SizedBox(height: Spacing.lg),
                    _restTile(rest[i], i, split: false, open: open),
                  ],
                ],
              );
            } else {
              final rows = <Widget>[];
              for (var i = 0; i < rest.length; i += 2) {
                final cells = <Widget>[];
                for (var j = i; j < i + 2 && j < rest.length; j++) {
                  if (cells.isNotEmpty) {
                    cells.add(const SizedBox(width: Spacing.lg));
                  }
                  cells.add(
                    Expanded(
                      child: _restTile(
                        rest[j],
                        j,
                        split: tier == LayoutTier.expanded,
                        open: open,
                      ),
                    ),
                  );
                }
                rows.add(
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: cells,
                    ),
                  ),
                );
              }
              grid = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < rows.length; i++) ...[
                    if (i > 0) const SizedBox(height: Spacing.lg),
                    rows[i],
                  ],
                ],
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HeroReveal(
                  offsetY: 32,
                  child: SectionHeader(
                    eyebrow: l10n.sectionWorkEyebrow,
                    title: l10n.workIndexTitle,
                    lead: l10n.workIndexLead,
                    useDisplayXl: true,
                    headingLevel: 1,
                  ),
                ),
                const SizedBox(height: Spacing.xxxl),
                _GroupHeading(label: l10n.workGroupPublished),
                const SizedBox(height: Spacing.xl),
                ScrollReveal(
                  child: FeaturedTaliaPlate(
                    project: featured,
                    heroTag: projectHeroTag(featured.slug),
                    onOpenCaseStudy: () => open(featured.slug),
                  ),
                ),
                if (rest.isNotEmpty) ...[
                  const SizedBox(height: Spacing.lg),
                  grid,
                ],
                if (inDevelopment.isNotEmpty) ...[
                  const SizedBox(height: Spacing.xxxl),
                  _GroupHeading(label: l10n.workGroupInDevelopment),
                  const SizedBox(height: Spacing.xl),
                  for (var i = 0; i < inDevelopment.length; i++)
                    ScrollReveal(
                      index: i,
                      child: ProjectTile(
                        project: inDevelopment[i],
                        split: tier == LayoutTier.expanded,
                        heroTag: projectHeroTag(inDevelopment[i].slug),
                        onOpenCaseStudy: () => open(inDevelopment[i].slug),
                      ),
                    ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _restTile(
    Project project,
    int index, {
    required bool split,
    required void Function(String slug) open,
  }) {
    return ScrollReveal(
      index: index,
      child: ProjectTile(
        project: project,
        split: split,
        heroTag: projectHeroTag(project.slug),
        onOpenCaseStudy: () => open(project.slug),
      ),
    );
  }
}

/// Ruled overline that opens a group of projects.
class _GroupHeading extends StatelessWidget {
  const _GroupHeading({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(height: 1, color: colors.line),
        const SizedBox(height: Spacing.md),
        Text(label, style: type.overline().copyWith(color: colors.nileLight)),
      ],
    );
  }
}
