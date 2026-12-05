import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/app/router/app_base_path.dart';
import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/l10n/app_localizations.dart';
import 'package:sayed_saad_portfolio/core/widgets/portfolio_link.dart';
import 'package:sayed_saad_portfolio/core/widgets/section_shell.dart';
import 'package:sayed_saad_portfolio/features/work/data/projects.dart';
import 'package:sayed_saad_portfolio/features/work/domain/project.dart';
import 'package:sayed_saad_portfolio/features/work/widgets/project_plate.dart';

/// Selected work as an asymmetric bento: the featured app on a wide stage,
/// two mid-size cards beside it, then a pair of tiles.
class WorkSection extends StatelessWidget {
  const WorkSection({super.key, this.sectionKey});

  final Key? sectionKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final talia = findProjectBySlug('talia-quran')!;
    final annex = findProjectBySlug('annex-group')!;
    final taskloom = findProjectBySlug('taskloom')!;
    final talentedin = findProjectBySlug('talentedin')!;
    final miniOs = findProjectBySlug('mini-business-os')!;

    void open(String slug) => context.pushApp('/work/$slug');

    return SectionShell(
      sectionKey: sectionKey,
      surface: SectionSurface.night,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tier = LayoutTier.fromWidth(constraints.maxWidth);
          final compact = tier == LayoutTier.compact;

          Widget spread(Project project, {int maxScreenshots = 2}) {
            return SpreadProjectPlate(
              project: project,
              maxScreenshots: maxScreenshots,
              heroTag: projectHeroTag(project.slug),
              onOpenCaseStudy: () => open(project.slug),
            );
          }

          Widget tile(Project project, int index) {
            return ScrollReveal(
              index: index,
              child: ProjectTile(
                project: project,
                split: tier == LayoutTier.expanded,
                heroTag: projectHeroTag(project.slug),
                onOpenCaseStudy: () => open(project.slug),
              ),
            );
          }

          final Widget bento;
          if (compact) {
            bento = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ScrollReveal(child: spread(annex)),
                const SizedBox(height: Spacing.lg),
                ScrollReveal(index: 1, child: spread(taskloom)),
                const SizedBox(height: Spacing.lg),
                tile(talentedin, 0),
                const SizedBox(height: Spacing.lg),
                tile(miniOs, 1),
              ],
            );
          } else {
            bento = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 7,
                        child: ScrollReveal(child: spread(annex)),
                      ),
                      const SizedBox(width: Spacing.lg),
                      Expanded(
                        flex: 5,
                        child: ScrollReveal(
                          index: 1,
                          child: spread(taskloom, maxScreenshots: 1),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Spacing.lg),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: tile(talentedin, 0)),
                      const SizedBox(width: Spacing.lg),
                      Expanded(child: tile(miniOs, 1)),
                    ],
                  ),
                ),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ScrollReveal(
                child: SectionHeader(
                  eyebrow: l10n.sectionWorkEyebrow,
                  title: l10n.sectionWorkTitle,
                  lead: l10n.sectionWorkLead,
                  trailing: PortfolioTextLink(
                    label: l10n.workAllProjectsLink,
                    onTap: () => context.pushApp('/work'),
                    showArrow: true,
                  ),
                ),
              ),
              const SizedBox(height: Spacing.xl),
              ScrollReveal(
                child: FeaturedTaliaPlate(
                  project: talia,
                  heroTag: projectHeroTag(talia.slug),
                  onOpenCaseStudy: () => open(talia.slug),
                ),
              ),
              const SizedBox(height: Spacing.xl),
              bento,
              const SizedBox(height: Spacing.xl),
              ScrollReveal(
                child: _ClosingLink(
                  label: l10n.workAllProjectsLink,
                  onTap: () => context.pushApp('/work'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Hairline with a link under it: the way out of a section.
class _ClosingLink extends StatelessWidget {
  const _ClosingLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(height: 1, color: colors.line),
        const SizedBox(height: Spacing.xs),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: PortfolioTextLink(label: label, onTap: onTap, showArrow: true),
        ),
      ],
    );
  }
}
