import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/app/router/app_base_path.dart';
import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/l10n/app_localizations.dart';
import 'package:sayed_saad_portfolio/core/widgets/portfolio_link.dart';
import 'package:sayed_saad_portfolio/core/widgets/section_shell.dart';
import 'package:sayed_saad_portfolio/features/work/data/projects.dart';
import 'package:sayed_saad_portfolio/features/work/widgets/project_plate.dart';

/// Selected work as an architectural editorial showcase: each project receives
/// a bespoke composition rather than repeating an identical card template.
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

          final taskloomPlate = ScrollReveal(
            index: 0,
            child: SpreadProjectPlate(
              project: taskloom,
              maxScreenshots: 2,
              stageTint: Palette.stageSage,
              indexLabel: '03',
              heroTag: projectHeroTag(taskloom.slug),
              onOpenCaseStudy: () => open(taskloom.slug),
            ),
          );

          final talentedinPlate = ScrollReveal(
            index: 1,
            child: ProjectTile(
              project: talentedin,
              split: !compact && (constraints.maxWidth - Spacing.lg) / 2 >= 560,
              stageTint: Palette.stageIndigo,
              indexLabel: '04',
              heroTag: projectHeroTag(talentedin.slug),
              onOpenCaseStudy: () => open(talentedin.slug),
            ),
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ScrollReveal(
                child: SectionHeader(
                  indexLabel: '01',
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
              // 01: Talia Quran — flagship split stage + cinema shelf.
              ScrollReveal(
                child: FeaturedTaliaPlate(
                  project: talia,
                  indexLabel: '01',
                  heroTag: projectHeroTag(talia.slug),
                  onOpenCaseStudy: () => open(talia.slug),
                ),
              ),
              const SizedBox(height: Spacing.xl),
              // 02: Annex Group — reversed architectural stage + problem ledger.
              ScrollReveal(
                child: AnnexEditorialPlate(
                  project: annex,
                  indexLabel: '02',
                  heroTag: projectHeroTag(annex.slug),
                  onOpenCaseStudy: () => open(annex.slug),
                ),
              ),
              const SizedBox(height: Spacing.xl),
              // 03 & 04: TaskLoom & TalentedIn — distinct dual-screen & split
              // gallery pair.
              if (compact) ...[
                taskloomPlate,
                const SizedBox(height: Spacing.lg),
                talentedinPlate,
              ] else
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(flex: 6, child: taskloomPlate),
                      const SizedBox(width: Spacing.lg),
                      Expanded(flex: 6, child: talentedinPlate),
                    ],
                  ),
                ),
              const SizedBox(height: Spacing.xl),
              // 05: Mini Business OS — technical blueprint plate.
              ScrollReveal(
                child: MiniOsBlueprintPlate(
                  project: miniOs,
                  indexLabel: '05',
                  onOpenCaseStudy: () => open(miniOs.slug),
                ),
              ),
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
