import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/app/router/app_base_path.dart';
import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/design/typography.dart';
import 'package:sayed_saad_portfolio/core/l10n/app_localizations.dart';
import 'package:sayed_saad_portfolio/core/localization/localized_text.dart';
import 'package:sayed_saad_portfolio/core/widgets/app_shell.dart';
import 'package:sayed_saad_portfolio/core/widgets/section_shell.dart';
import 'package:sayed_saad_portfolio/features/work/data/projects.dart';
import 'package:sayed_saad_portfolio/features/work/domain/project.dart';
import 'package:sayed_saad_portfolio/features/work/widgets/project_plate.dart';

enum _WorkFilter { all, published, inDevelopment }

/// Every project on one page with interactive status filtering and bespoke
/// architectural plates matching the editorial voice of the home showcase.
class WorkIndexPage extends StatefulWidget {
  const WorkIndexPage({super.key});

  @override
  State<WorkIndexPage> createState() => _WorkIndexPageState();
}

class _WorkIndexPageState extends State<WorkIndexPage> {
  _WorkFilter _filter = _WorkFilter.all;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = PortfolioColors.of(context);
    final reduced = motionReduced(context);

    final published = portfolioProjects
        .where((project) => project.status == ProjectStatus.published)
        .toList();
    final inDevelopment = portfolioProjects
        .where((project) => project.status == ProjectStatus.inDevelopment)
        .toList();

    final showPublished =
        _filter == _WorkFilter.all || _filter == _WorkFilter.published;
    final showInDevelopment =
        _filter == _WorkFilter.all || _filter == _WorkFilter.inDevelopment;

    void open(String slug) => context.pushApp('/work/$slug');

    return AppShell(
      child: SectionShell(
        surface: SectionSurface.night,
        topPadding: Spacing.xxxl,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final tier = LayoutTier.fromWidth(constraints.maxWidth);
            final compact = tier == LayoutTier.compact;

            final featured = published.firstWhere(
              (project) => project.slug == 'talia-quran',
              orElse: () => published.first,
            );
            final annex = findProjectBySlug('annex-group');
            final rest = published
                .where(
                  (project) =>
                      project.slug != featured.slug &&
                      project.slug != 'annex-group',
                )
                .toList();

            final Widget restGrid;
            if (rest.isEmpty) {
              restGrid = const SizedBox.shrink();
            } else if (compact) {
              restGrid = Column(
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
                        split: (constraints.maxWidth - Spacing.lg) / 2 >= 560,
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
              restGrid = Column(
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
                const SizedBox(height: Spacing.xl),
                Wrap(
                  spacing: Spacing.xs,
                  runSpacing: Spacing.xs,
                  children: [
                    _FilterTab(
                      label: l10n.navAllProjects,
                      count: portfolioProjects.length,
                      selected: _filter == _WorkFilter.all,
                      onTap: () => setState(() => _filter = _WorkFilter.all),
                    ),
                    _FilterTab(
                      label: l10n.workPublishedLabel,
                      count: published.length,
                      selected: _filter == _WorkFilter.published,
                      onTap: () =>
                          setState(() => _filter = _WorkFilter.published),
                    ),
                    _FilterTab(
                      label: l10n.workInDevelopmentLabel,
                      count: inDevelopment.length,
                      selected: _filter == _WorkFilter.inDevelopment,
                      onTap: () =>
                          setState(() => _filter = _WorkFilter.inDevelopment),
                    ),
                  ],
                ),
                const SizedBox(height: Spacing.xl),
                AnimatedSwitcher(
                  duration: reduced ? Duration.zero : MotionTokens.base,
                  switchInCurve: MotionTokens.decelerate,
                  child: Column(
                    key: ValueKey<_WorkFilter>(_filter),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (showPublished) ...[
                        _GroupHeading(
                          label: l10n.workGroupPublished,
                          count: published.length,
                        ),
                        const SizedBox(height: Spacing.xl),
                        FeaturedTaliaPlate(
                          project: featured,
                          indexLabel: '01',
                          heroTag: projectHeroTag(featured.slug),
                          onOpenCaseStudy: () => open(featured.slug),
                        ),
                        if (annex != null) ...[
                          const SizedBox(height: Spacing.xl),
                          AnnexEditorialPlate(
                            project: annex,
                            indexLabel: '02',
                            heroTag: projectHeroTag(annex.slug),
                            onOpenCaseStudy: () => open(annex.slug),
                          ),
                        ],
                        if (rest.isNotEmpty) ...[
                          const SizedBox(height: Spacing.xl),
                          restGrid,
                        ],
                      ],
                      if (showPublished &&
                          showInDevelopment &&
                          inDevelopment.isNotEmpty)
                        const SizedBox(height: Spacing.xxxl),
                      if (showInDevelopment && inDevelopment.isNotEmpty) ...[
                        _GroupHeading(
                          label: l10n.workGroupInDevelopment,
                          count: inDevelopment.length,
                        ),
                        const SizedBox(height: Spacing.xl),
                        for (var i = 0; i < inDevelopment.length; i++)
                          Padding(
                            padding: EdgeInsets.only(
                              top: i > 0 ? Spacing.lg : 0,
                            ),
                            child: MiniOsBlueprintPlate(
                              project: inDevelopment[i],
                              indexLabel: '0${published.length + i + 1}',
                              onOpenCaseStudy: () =>
                                  open(inDevelopment[i].slug),
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: Spacing.lg),
                Container(height: 1, color: colors.line),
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
    final stageTint = project.slug == 'taskloom'
        ? Palette.stageSage
        : Palette.stageIndigo;
    final idx = '0${index + 3}';
    if (project.slug == 'taskloom') {
      return SpreadProjectPlate(
        project: project,
        maxScreenshots: 2,
        stageTint: stageTint,
        indexLabel: idx,
        heroTag: projectHeroTag(project.slug),
        onOpenCaseStudy: () => open(project.slug),
      );
    }
    return ProjectTile(
      project: project,
      split: split,
      stageTint: stageTint,
      indexLabel: idx,
      heroTag: projectHeroTag(project.slug),
      onOpenCaseStudy: () => open(project.slug),
    );
  }
}

class _FilterTab extends StatefulWidget {
  const _FilterTab({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_FilterTab> createState() => _FilterTabState();
}

class _FilterTabState extends State<_FilterTab> {
  bool _focused = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final reduced = motionReduced(context);

    return Semantics(
      button: true,
      selected: widget.selected,
      label: '${widget.label} (${widget.count})',
      excludeSemantics: true,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        onShowHoverHighlight: (v) => setState(() => _hovered = v),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          onTap: widget.onTap,
          behavior: HitTestBehavior.opaque,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: AnimatedContainer(
              duration: reduced ? Duration.zero : MotionTokens.quick,
              curve: MotionTokens.easeOut,
              padding: const EdgeInsets.symmetric(
                horizontal: Spacing.md,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: widget.selected
                    ? null
                    : (_hovered
                          ? colors.surface
                          : colors.nightDeep.withValues(alpha: 0.72)),
                gradient: widget.selected
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: <Color>[Palette.sandBright, colors.sand],
                      )
                    : null,
                borderRadius: Radii.control,
                border: Border.all(
                  color: widget.selected
                      ? Palette.sandBright
                      : (_hovered ? colors.lineStrong : colors.line),
                ),
                boxShadow: (!reduced && widget.selected)
                    ? <BoxShadow>[
                        BoxShadow(
                          color: colors.sand.withValues(alpha: 0.24),
                          blurRadius: 16,
                          spreadRadius: -4,
                        ),
                      ]
                    : const <BoxShadow>[],
              ),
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
                  Flexible(
                    child: Text(
                      widget.label,
                      style: type.label14.copyWith(
                        color: widget.selected
                            ? colors.night
                            : colors.textPrimary,
                        fontWeight: widget.selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: Spacing.xs),
                  Text(
                    bidiIsolate('0${widget.count}'),
                    style: type.telemetry(
                      color: widget.selected
                          ? colors.night.withValues(alpha: 0.72)
                          : colors.nileLight,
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

class _GroupHeading extends StatelessWidget {
  const _GroupHeading({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DrawnLine(
          gradient: LinearGradient(
            begin: AlignmentDirectional.centerStart,
            end: AlignmentDirectional.centerEnd,
            colors: <Color>[
              colors.nileLight.withValues(alpha: 0.45),
              colors.line,
            ],
          ),
        ),
        const SizedBox(height: Spacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                label,
                style: type.overline().copyWith(color: colors.nileLight),
              ),
            ),
            const SizedBox(width: Spacing.md),
            Text(
              bidiIsolate('0$count'),
              style: type.telemetry(color: colors.textMuted),
            ),
          ],
        ),
      ],
    );
  }
}
