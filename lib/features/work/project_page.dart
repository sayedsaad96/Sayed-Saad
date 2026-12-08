import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/app/router/app_base_path.dart';
import 'package:sayed_saad_portfolio/core/analytics/analytics.dart';
import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/design/typography.dart';
import 'package:sayed_saad_portfolio/core/l10n/app_localizations.dart';
import 'package:sayed_saad_portfolio/core/localization/localized_text.dart';
import 'package:sayed_saad_portfolio/core/widgets/app_shell.dart';
import 'package:sayed_saad_portfolio/core/widgets/definition_list.dart';
import 'package:sayed_saad_portfolio/core/widgets/device_fan.dart';
import 'package:sayed_saad_portfolio/core/widgets/glyphs.dart';
import 'package:sayed_saad_portfolio/core/widgets/portfolio_link.dart';
import 'package:sayed_saad_portfolio/core/widgets/section_shell.dart';
import 'package:sayed_saad_portfolio/features/not_found/not_found_page.dart';
import 'package:sayed_saad_portfolio/features/work/data/projects.dart';
import 'package:sayed_saad_portfolio/features/work/domain/project.dart';
import 'package:sayed_saad_portfolio/features/work/widgets/project_badges.dart';
import 'package:sayed_saad_portfolio/features/work/widgets/project_plate.dart';
import 'package:sayed_saad_portfolio/features/work/widgets/screenshot_shelf.dart';

/// One case study. The lead screenshot that was tapped flies into the middle
/// of a fan of the project's screens, beside the name at page scale; the
/// story and the facts follow in two columns.
class ProjectPage extends ConsumerWidget {
  const ProjectPage({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final project = findProjectBySlug(slug);
    if (project == null) return const NotFoundPage();

    final l10n = AppLocalizations.of(context);
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final adjacent = adjacentProjectsFor(slug);
    final shots = project.screenshots;

    void go(String target) => context.goApp(target);

    return AppShell(
      child: SectionShell(
        surface: SectionSurface.stage,
        topPadding: Spacing.xxxl,
        bottomPadding: Spacing.xxxl,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final tier = LayoutTier.fromWidth(constraints.maxWidth);
            final expanded = tier == LayoutTier.expanded;

            Widget screen(ProjectScreenshot shot, Size size) => Image.asset(
              shot.assetPath,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.medium,
              cacheWidth: (size.width * 2).round(),
            );

            // Only the lead screen carries the shared-element tag, so a
            // single picture travels between the card and this page.
            final Widget visual = shots.isEmpty
                ? MonogramTile(initials: monogramFor(project))
                : DeviceFan(
                    centerLabel: shots.first.caption.of(context),
                    center: (context, size) => Hero(
                      tag: projectHeroTag(project.slug),
                      child: screen(shots.first, size),
                    ),
                    start: shots.length > 1
                        ? (context, size) => screen(shots[1], size)
                        : null,
                    end: shots.length > 2
                        ? (context, size) => screen(shots[2], size)
                        : null,
                    startLabel: shots.length > 1
                        ? shots[1].caption.of(context)
                        : null,
                    endLabel: shots.length > 2
                        ? shots[2].caption.of(context)
                        : null,
                    // The centre is left still for the incoming flight; the
                    // wings open out behind it.
                    wrap: (phone, index) => index == 1
                        ? phone
                        : HeroReveal(
                            delay: Duration(milliseconds: 120 + index * 80),
                            offsetY: 30,
                            fromScale: 0.92,
                            child: phone,
                          ),
                  );

            final showcase = Align(
              alignment: Alignment.center,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: expanded ? 460 : 380),
                child: InteractiveDeviceFrame(child: visual),
              ),
            );

            final intro = HeroReveal(
              offsetY: 28,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: Spacing.lg,
                    runSpacing: Spacing.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      PortfolioTextLink(
                        label: l10n.caseStudyBackToWork,
                        leading: const GlyphIcon(Glyph.arrowBack),
                        onTap: () => go('/work'),
                      ),
                      Wrap(
                        spacing: Spacing.sm,
                        runSpacing: Spacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          StatusBadge(
                            label: localizedStatusLabel(l10n, project),
                            isSand: project.status == ProjectStatus.published,
                          ),
                          Text(
                            project.lastUpdated.of(context),
                            style: type.label14.copyWith(
                              color: colors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: Spacing.md),
                  Semantics(
                    header: true,
                    headingLevel: 1,
                    child: Text(
                      project.title.of(context),
                      style: type
                          .responsiveHero(tier)
                          .copyWith(color: colors.textPrimary),
                    ),
                  ),
                  const SizedBox(height: Spacing.sm),
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: LayoutTokens.maxProseWidth,
                    ),
                    child: Text(
                      project.tagline.of(context),
                      style: type.lead20.copyWith(color: colors.textSecondary),
                    ),
                  ),
                ],
              ),
            );

            final Widget opening = expanded
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(flex: 7, child: intro),
                      const SizedBox(width: Spacing.xxl),
                      Expanded(flex: 5, child: showcase),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      intro,
                      const SizedBox(height: Spacing.xl),
                      showcase,
                    ],
                  );

            // Selection is scoped to the prose, so the links and the shelf
            // around it keep their own pointer behaviour.
            final narrative = SelectionArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CaseStudyBlock(
                    heading: l10n.caseStudyOverviewHeading,
                    paragraphs: <String>[project.summary.of(context)],
                  ),
                  const SizedBox(height: Spacing.xl),
                  _CaseStudyBlock(
                    heading: l10n.caseStudyProblemHeading,
                    paragraphs: <String>[project.problem.of(context)],
                  ),
                  const SizedBox(height: Spacing.xl),
                  _CaseStudyBullets(
                    heading: l10n.caseStudyUsersHeading,
                    items: project.targetUsers
                        .map((item) => item.of(context))
                        .toList(),
                  ),
                  const SizedBox(height: Spacing.xl),
                  _CaseStudyBullets(
                    heading: l10n.caseStudyObjectivesHeading,
                    items: project.objectives
                        .map((item) => item.of(context))
                        .toList(),
                  ),
                  const SizedBox(height: Spacing.xl),
                  _CaseStudyBullets(
                    heading: l10n.caseStudyWhatItDoesHeading,
                    items: project.whatItDoes
                        .map((item) => item.of(context))
                        .toList(),
                  ),
                  const SizedBox(height: Spacing.xl),
                  _CaseStudyBullets(
                    heading: l10n.caseStudyHowItIsBuiltHeading,
                    items: project.howItIsBuilt
                        .map((item) => item.of(context))
                        .toList(),
                  ),
                  const SizedBox(height: Spacing.xl),
                  _CaseStudyBullets(
                    heading: l10n.caseStudyDecisionsHeading,
                    items: project.engineeringDecisions
                        .map((item) => item.of(context))
                        .toList(),
                  ),
                  if (project.outcome case final outcome?) ...[
                    const SizedBox(height: Spacing.xl),
                    _CaseStudyOutcome(text: outcome.of(context)),
                  ],
                ],
              ),
            );

            final facts = _CaseStudyFacts(project: project);

            final Widget story = expanded
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 8, child: narrative),
                      const SizedBox(width: Spacing.xxl),
                      Expanded(flex: 4, child: facts),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      narrative,
                      const SizedBox(height: Spacing.xl),
                      facts,
                    ],
                  );

            final adjacentLinks = <Widget>[
              if (adjacent.previous case final previous?)
                PortfolioTextLink(
                  label:
                      '${l10n.caseStudyPrevProject}: ${previous.title.of(context)}',
                  textStyle: type.heading24,
                  leading: const GlyphIcon(Glyph.arrowBack, size: 22),
                  onTap: () => context.goApp('/work/${previous.slug}'),
                ),
              if (adjacent.next case final next?)
                PortfolioTextLink(
                  label:
                      '${l10n.caseStudyNextProject}: ${next.title.of(context)}',
                  textStyle: type.heading24,
                  showArrow: true,
                  onTap: () => context.goApp('/work/${next.slug}'),
                ),
            ];

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                opening,
                const SizedBox(height: Spacing.xxxl),
                Container(height: 1, color: colors.line),
                const SizedBox(height: Spacing.xl),
                ScrollReveal(child: story),
                if (shots.isNotEmpty) ...[
                  const SizedBox(height: Spacing.xxxl),
                  Container(height: 1, color: colors.line),
                  const SizedBox(height: Spacing.xl),
                  ScrollReveal(
                    child: ScreenshotShelf(
                      screenshots: shots,
                      itemHeight: switch (tier) {
                        LayoutTier.compact => 300,
                        LayoutTier.medium => 340,
                        LayoutTier.expanded => 380,
                      },
                    ),
                  ),
                ],
                const SizedBox(height: Spacing.xxxl),
                ScrollReveal(
                  child: _CaseStudyCta(
                    onDiscuss: () {
                      ref
                          .read(analyticsProvider)
                          .track(
                            'cta_click',
                            path: '/work/${project.slug}',
                            locale: Localizations.localeOf(context)
                                .languageCode,
                            properties: <String, Object?>{
                              'cta': 'case_study_contact',
                              'project': project.slug,
                            },
                          );
                      context.goApp('/#contact');
                    },
                  ),
                ),
                const SizedBox(height: Spacing.xxxl),
                Container(height: 1, color: colors.line),
                const SizedBox(height: Spacing.sm),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final link in adjacentLinks)
                      Padding(
                        padding: const EdgeInsets.only(top: Spacing.xs),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: link,
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CaseStudyBlock extends StatelessWidget {
  const _CaseStudyBlock({required this.heading, required this.paragraphs});

  final String heading;
  final List<String> paragraphs;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: LayoutTokens.maxProseWidth),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CaseStudyHeading(heading),
          const SizedBox(height: Spacing.md),
          for (final text in paragraphs)
            Text(
              text,
              style: type.body18.copyWith(color: colors.textSecondary),
            ),
        ],
      ),
    );
  }
}

class _CaseStudyBullets extends StatelessWidget {
  const _CaseStudyBullets({required this.heading, required this.items});

  final String heading;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: LayoutTokens.maxProseWidth),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CaseStudyHeading(heading),
          const SizedBox(height: Spacing.md),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: Spacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 9),
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: colors.nileLight,
                        borderRadius: Radii.subtle,
                      ),
                    ),
                  ),
                  const SizedBox(width: Spacing.md),
                  Expanded(
                    child: Text(
                      item,
                      style: type.body16.copyWith(color: colors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _CaseStudyHeading extends StatelessWidget {
  const _CaseStudyHeading(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    return Semantics(
      header: true,
      headingLevel: 2,
      child: Text(
        label,
        style: type.heading24.copyWith(color: colors.textPrimary),
      ),
    );
  }
}

/// A claim that is backed by a public listing or release, set apart from the
/// narrative so it cannot be mistaken for a marketing estimate.
class _CaseStudyOutcome extends StatelessWidget {
  const _CaseStudyOutcome({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: LayoutTokens.maxProseWidth),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(Spacing.lg),
        decoration: BoxDecoration(
          color: colors.successOnForest.withValues(alpha: 0.08),
          borderRadius: Radii.card,
          border: Border.all(
            color: colors.successOnForest.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: GlyphIcon(
                Glyph.check,
                size: 18,
                color: colors.successOnForest,
              ),
            ),
            const SizedBox(width: Spacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.caseStudyOutcomeHeading,
                    style: type.overline().copyWith(
                      color: colors.successOnForest,
                    ),
                  ),
                  const SizedBox(height: Spacing.xxs),
                  Text(
                    text,
                    style: type.body16.copyWith(color: colors.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Closing conversion band: the case study ends on the problem the visitor
/// may share, not on a dead end.
class _CaseStudyCta extends StatelessWidget {
  const _CaseStudyCta({required this.onDiscuss});

  final VoidCallback onDiscuss;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Spacing.xl),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[colors.forestElevated, colors.nightDeep],
        ),
        borderRadius: Radii.panel,
        border: Border.all(color: colors.lineStrong),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.caseStudyCtaTitle,
            style: type.heading24.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: Spacing.sm),
          ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: LayoutTokens.maxProseWidth,
            ),
            child: Text(
              l10n.caseStudyCtaBody,
              style: type.body16.copyWith(color: colors.textSecondary),
            ),
          ),
          const SizedBox(height: Spacing.lg),
          PortfolioButton(
            label: l10n.caseStudyCtaButton,
            trailingArrow: true,
            onPressed: onDiscuss,
          ),
        ],
      ),
    );
  }
}

/// Status, role, platforms, stack and links on one ruled panel.
class _CaseStudyFacts extends StatelessWidget {
  const _CaseStudyFacts({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);

    return InteractiveCardSurface(
      borderRadius: Radii.panel,
      enableLift: false,
      spotlight: false,
      padding: const EdgeInsets.all(Spacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DefinitionList(
            entries: <DefinitionEntry>[
              (
                label: l10n.caseStudyFactsStatus,
                value: localizedStatusLabel(l10n, project),
              ),
              (label: l10n.caseStudyFactsRole, value: project.role.of(context)),
              (
                label: l10n.caseStudyFactsPlatforms,
                value: project.platforms
                    .map((platform) => bidiIsolate(platform.of(context)))
                    .join(' · '),
              ),
              (
                label: l10n.caseStudyFactsUpdated,
                value: project.lastUpdated.of(context),
              ),
            ],
          ),
          const SizedBox(height: Spacing.md),
          Text(
            l10n.caseStudyFactsStack,
            style: type.overline().copyWith(color: colors.textMuted),
          ),
          const SizedBox(height: Spacing.sm),
          Wrap(
            spacing: Spacing.xs,
            runSpacing: Spacing.xs,
            children: [
              for (final technology in project.stack)
                StackTag(label: technology),
            ],
          ),
          if (project.links.isNotEmpty) ...[
            const SizedBox(height: Spacing.lg),
            Container(height: 1, color: colors.line),
            const SizedBox(height: Spacing.md),
            Text(
              l10n.caseStudyLinksHeading,
              style: type.overline().copyWith(color: colors.textMuted),
            ),
            const SizedBox(height: Spacing.xs),
            for (final link in project.links)
              Padding(
                padding: const EdgeInsets.only(top: Spacing.xs),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: PortfolioTextLink(
                    label: localizedLinkLabel(l10n, link.kind),
                    externalUri: link.uri,
                    showArrow: true,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
