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

Color _stageColorFor(String slug) {
  return switch (slug) {
    'talia-quran' => Palette.stageEmerald,
    'annex-group' => Palette.stageSlate,
    'taskloom' => Palette.stageSage,
    'talentedin' => Palette.stageIndigo,
    _ => Palette.nightDeep,
  };
}

/// Editorial case study monograph: an interactive single-device stage with
/// direct screen switching, quick-access links, an inline visual gallery
/// interlude, numbered engineering decisions, and adjacent project plates.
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
    final flagship = slug == 'talia-quran' || slug == 'annex-group';

    void go(String target) => context.goApp(target);

    void discuss({bool fromOpening = false}) {
      ref
          .read(analyticsProvider)
          .track(
            'cta_click',
            path: '/work/$slug',
            locale: Localizations.localeOf(context).languageCode,
            properties: <String, Object?>{
              'cta': fromOpening
                  ? 'case_study_opening_contact'
                  : 'case_study_contact',
              'project': slug,
            },
          );
      go('/#contact');
    }

    return AppShell(
      child: SectionShell(
        surface: SectionSurface.stage,
        topPadding: Spacing.xxl,
        bottomPadding: Spacing.xxxl,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final tier = LayoutTier.fromWidth(constraints.maxWidth);
            final expanded = tier == LayoutTier.expanded;
            final Widget showcase = _CaseStudyInteractiveStage(
              project: project,
              expanded: expanded,
              showThumbnails: flagship,
            );

            final links = Wrap(
              spacing: Spacing.sm,
              runSpacing: Spacing.xs,
              children: [
                for (final link in project.links)
                  PortfolioTextLink(
                    label: localizedLinkLabel(l10n, link.kind),
                    externalUri: link.uri,
                    showArrow: true,
                    pill: true,
                    outlined: true,
                  ),
              ],
            );

            final intro = HeroReveal(
              offsetY: 24,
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
                          if (projectHasReleaseDate(project))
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
                  if (flagship) ...[
                    const SizedBox(height: Spacing.md),
                    PortfolioButton(
                      label: l10n.caseStudyCtaButton,
                      onPressed: () => discuss(fromOpening: true),
                      trailingArrow: true,
                    ),
                    if (expanded) ...[
                      const SizedBox(height: Spacing.lg),
                      _FlagshipSummary(project: project),
                    ],
                  ],
                  if (project.links.isNotEmpty && (expanded || !flagship)) ...[
                    const SizedBox(height: Spacing.lg),
                    links,
                  ],
                ],
              ),
            );

            final Widget opening = expanded
                ? Row(
                    crossAxisAlignment: flagship
                        ? CrossAxisAlignment.start
                        : CrossAxisAlignment.center,
                    children: [
                      Expanded(flex: 7, child: intro),
                      const SizedBox(width: Spacing.xxl),
                      Expanded(flex: 5, child: showcase),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      intro,
                      SizedBox(height: flagship ? Spacing.lg : Spacing.xl),
                      showcase,
                      if (flagship) ...[
                        const SizedBox(height: Spacing.lg),
                        _FlagshipSummary(project: project),
                        if (project.links.isNotEmpty) ...[
                          const SizedBox(height: Spacing.md),
                          links,
                        ],
                      ],
                    ],
                  );

            final problemAndObjectives = expanded
                ? IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: AtelierPlate(
                            borderRadius: Radii.card,
                            backgroundColor: colors.nightRaised,
                            padding: const EdgeInsets.all(Spacing.lg),
                            child: _CaseStudyBlock(
                              heading: l10n.caseStudyProblemHeading,
                              paragraphs: <String>[project.problem.of(context)],
                            ),
                          ),
                        ),
                        const SizedBox(width: Spacing.lg),
                        Expanded(
                          child: AtelierPlate(
                            borderRadius: Radii.card,
                            backgroundColor: colors.nightRaised,
                            padding: const EdgeInsets.all(Spacing.lg),
                            child: _CaseStudyBullets(
                              heading: l10n.caseStudyObjectivesHeading,
                              items: project.objectives
                                  .map((item) => item.of(context))
                                  .toList(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AtelierPlate(
                        borderRadius: Radii.card,
                        backgroundColor: colors.nightRaised,
                        padding: const EdgeInsets.all(Spacing.lg),
                        child: _CaseStudyBlock(
                          heading: l10n.caseStudyProblemHeading,
                          paragraphs: <String>[project.problem.of(context)],
                        ),
                      ),
                      const SizedBox(height: Spacing.md),
                      AtelierPlate(
                        borderRadius: Radii.card,
                        backgroundColor: colors.nightRaised,
                        padding: const EdgeInsets.all(Spacing.lg),
                        child: _CaseStudyBullets(
                          heading: l10n.caseStudyObjectivesHeading,
                          items: project.objectives
                              .map((item) => item.of(context))
                              .toList(),
                        ),
                      ),
                    ],
                  );

            final productStory = SelectionArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CaseStudyBlock(
                    heading: l10n.caseStudyOverviewHeading,
                    paragraphs: <String>[project.summary.of(context)],
                  ),
                  const SizedBox(height: Spacing.xl),
                  problemAndObjectives,
                  const SizedBox(height: Spacing.xl),
                  _CaseStudyBullets(
                    heading: l10n.caseStudyUsersHeading,
                    items: project.targetUsers
                        .map((item) => item.of(context))
                        .toList(),
                  ),
                ],
              ),
            );

            final facts = _CaseStudyFacts(project: project);

            final Widget topStory = expanded
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 8, child: productStory),
                      const SizedBox(width: Spacing.xxl),
                      Expanded(flex: 4, child: facts),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      productStory,
                      const SizedBox(height: Spacing.xl),
                      facts,
                    ],
                  );

            final engineeringStory = SelectionArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                  _EngineeringDecisionsLedger(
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

            final adjacentLinks = <Widget>[
              if (adjacent.previous case final previous?)
                _AdjacentPlate(
                  caption: l10n.caseStudyPrevProject,
                  title: previous.title.of(context),
                  isNext: false,
                  onTap: () => context.goApp('/work/${previous.slug}'),
                ),
              if (adjacent.next case final next?)
                _AdjacentPlate(
                  caption: l10n.caseStudyNextProject,
                  title: next.title.of(context),
                  isNext: true,
                  onTap: () => context.goApp('/work/${next.slug}'),
                ),
            ];

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                opening,
                const SizedBox(height: Spacing.xxl),
                Container(height: 1, color: colors.line),
                const SizedBox(height: Spacing.xl),
                ScrollReveal(child: topStory),
                if (shots.isNotEmpty) ...[
                  const SizedBox(height: Spacing.xxl),
                  AtelierPlate(
                    borderRadius: Radii.panel,
                    backgroundColor: _stageColorFor(project.slug),
                    borderColor: colors.lineStrong,
                    padding: EdgeInsets.all(
                      tier == LayoutTier.compact ? Spacing.lg : Spacing.xl,
                    ),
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
                const SizedBox(height: Spacing.xxl),
                ScrollReveal(child: engineeringStory),
                const SizedBox(height: Spacing.xxxl),
                ScrollReveal(child: _CaseStudyCta(onDiscuss: discuss)),
                const SizedBox(height: Spacing.xxxl),
                Container(height: 1, color: colors.line),
                const SizedBox(height: Spacing.lg),
                if (adjacentLinks.length == 2 && !tier.isCompact)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: adjacentLinks[0]),
                        const SizedBox(width: Spacing.lg),
                        Expanded(child: adjacentLinks[1]),
                      ],
                    ),
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < adjacentLinks.length; i++) ...[
                        if (i > 0) const SizedBox(height: Spacing.md),
                        adjacentLinks[i],
                      ],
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

class _FlagshipSummary extends StatelessWidget {
  const _FlagshipSummary({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final isTalia = project.slug == 'talia-quran';
    final outcome = project.outcome;
    final entries = <(LocalizedText, LocalizedText)>[
      (
        const LocalizedText(en: 'The challenge', ar: 'التحدي'),
        isTalia
            ? const LocalizedText(
                en: 'Bring reading, listening and memorization into one offline-first practice.',
                ar: 'جمع القراءة والاستماع والحفظ في تجربة واحدة تعمل بلا اتصال أولاً.',
              )
            : const LocalizedText(
                en: 'Replace paper-based field sales with a connected order-to-invoice workflow.',
                ar: 'تحويل المبيعات الميدانية الورقية إلى مسار متكامل من الطلب حتى الفاتورة.',
              ),
      ),
      (const LocalizedText(en: 'My role', ar: 'دوري'), project.role),
      if (outcome != null)
        (const LocalizedText(en: 'What shipped', ar: 'ما أنجزته'), outcome),
    ];
    return AtelierPlate(
      borderRadius: Radii.card,
      backgroundColor: colors.nightRaised,
      borderColor: colors.lineStrong,
      accentColor: colors.sand,
      spotlight: true,
      padding: const EdgeInsets.all(Spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < entries.length; i++) ...[
            if (i > 0) Divider(height: Spacing.lg, color: colors.line),
            Text(
              entries[i].$1.of(context),
              style: type.label14.copyWith(
                color: colors.sand,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: Spacing.xs),
            Text(
              entries[i].$2.of(context),
              style: type.label14.copyWith(color: colors.textPrimary),
            ),
          ],
        ],
      ),
    );
  }
}

extension on LayoutTier {
  bool get isCompact => this == LayoutTier.compact;
}

/// Interactive single-screen device stage on the case study hero: switches
/// smoothly between verified app screens while preserving the lead Hero tag.
class _CaseStudyInteractiveStage extends StatefulWidget {
  const _CaseStudyInteractiveStage({
    required this.project,
    required this.expanded,
    required this.showThumbnails,
  });

  final Project project;
  final bool expanded;
  final bool showThumbnails;

  @override
  State<_CaseStudyInteractiveStage> createState() =>
      _CaseStudyInteractiveStageState();
}

class _CaseStudyInteractiveStageState
    extends State<_CaseStudyInteractiveStage> {
  int _selected = 0;

  @override
  void didUpdateWidget(covariant _CaseStudyInteractiveStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.project.slug != widget.project.slug) _selected = 0;
  }

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final reduced = motionReduced(context);
    final shots = widget.project.screenshots;

    if (shots.isEmpty) {
      return AtelierPlate(
        borderRadius: Radii.panel,
        backgroundColor: colors.nightDeep,
        borderColor: colors.lineStrong,
        padding: const EdgeInsets.all(Spacing.xl),
        child: Center(
          child: InteractiveDeviceFrame(
            child: MonogramTile(
              initials: monogramFor(widget.project),
              size: widget.expanded ? 220 : 180,
            ),
          ),
        ),
      );
    }

    final safeIndex = _selected.clamp(0, shots.length - 1);
    final current = shots[safeIndex];
    final phoneWidth = widget.expanded ? 226.0 : 200.0;
    final phoneHeight = phoneWidth / current.aspectRatio;
    final screenLabel = const LocalizedText(
      en: 'Screen',
      ar: 'الشاشة',
    ).of(context);

    Widget buildScreen(ProjectScreenshot shot, {required bool useHero}) {
      final img = Image.asset(
        shot.assetPath,
        key: ValueKey<String>(shot.assetPath),
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
        cacheWidth: (phoneWidth * 2).round(),
      );
      if (!useHero) return img;
      return Hero(tag: projectHeroTag(widget.project.slug), child: img);
    }

    return AtelierPlate(
      borderRadius: Radii.panel,
      backgroundColor: _stageColorFor(widget.project.slug),
      borderColor: colors.lineStrong,
      spotlight: true,
      padding: EdgeInsets.all(widget.expanded ? Spacing.lg : Spacing.md),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  widget.project.title.of(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type.label14.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: Spacing.sm),
              Text(
                bidiIsolate('0${safeIndex + 1} / 0${shots.length}'),
                style: type.telemetry(color: colors.nileLight),
              ),
            ],
          ),
          const SizedBox(height: Spacing.md),
          Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        radius: 0.85,
                        colors: <Color>[
                          colors.nileLight.withValues(alpha: 0.16),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              InteractiveDeviceFrame(
                child: PhoneFrame(
                  screenWidth: phoneWidth,
                  screenHeight: phoneHeight,
                  semanticLabel: current.caption.of(context),
                  child: AnimatedSwitcher(
                    duration: reduced ? Duration.zero : MotionTokens.base,
                    switchInCurve: MotionTokens.decelerate,
                    child: buildScreen(current, useHero: safeIndex == 0),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: Spacing.md),
          Semantics(
            liveRegion: true,
            child: Text(
              current.caption.of(context),
              textAlign: TextAlign.center,
              style: type.label14.copyWith(color: colors.textSecondary),
            ),
          ),
          if (shots.length > 1) ...[
            const SizedBox(height: Spacing.sm),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                for (var i = 0; i < shots.length; i++)
                  _ShotDot(
                    index: i,
                    selected: i == safeIndex,
                    label:
                        '$screenLabel ${i + 1}: ${shots[i].caption.of(context)}',
                    thumbnailAsset: widget.showThumbnails
                        ? shots[i].assetPath
                        : null,
                    onTap: () => setState(() => _selected = i),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ShotDot extends StatelessWidget {
  const _ShotDot({
    required this.index,
    required this.selected,
    required this.label,
    required this.onTap,
    this.thumbnailAsset,
  });

  final int index;
  final bool selected;
  final String label;
  final VoidCallback onTap;
  final String? thumbnailAsset;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final asset = thumbnailAsset;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: Radii.subtle,
        focusColor: colors.nileLight,
        child: SizedBox(
          width: 44,
          height: 48,
          child: Center(
            child: asset != null
                ? Container(
                    width: 40,
                    height: 46,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      borderRadius: Radii.subtle,
                      border: Border.all(
                        color: selected ? colors.sand : colors.lineStrong,
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: Image.asset(
                      asset,
                      cacheWidth: 80,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      excludeFromSemantics: true,
                    ),
                  )
                : DecoratedBox(
                    decoration: BoxDecoration(
                      color: selected
                          ? colors.sand
                          : colors.nightDeep.withValues(alpha: 0.72),
                      borderRadius: Radii.subtle,
                      border: Border.all(
                        color: selected ? colors.sand : colors.lineStrong,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      child: Text(
                        '0${index + 1}',
                        style: type.telemetry(
                          color: selected ? colors.night : colors.textSecondary,
                        ),
                      ),
                    ),
                  ),
          ),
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

class _EngineeringDecisionsLedger extends StatelessWidget {
  const _EngineeringDecisionsLedger({
    required this.heading,
    required this.items,
  });

  final String heading;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CaseStudyHeading(heading),
        const SizedBox(height: Spacing.md),
        AtelierPlate(
          borderRadius: Radii.card,
          backgroundColor: colors.nightRaised,
          borderColor: colors.lineStrong,
          accentColor: colors.sand,
          spotlight: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < items.length; i++)
                Container(
                  padding: const EdgeInsets.all(Spacing.lg),
                  decoration: BoxDecoration(
                    border: i + 1 < items.length
                        ? Border(bottom: BorderSide(color: colors.line))
                        : null,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bidiIsolate('0${i + 1}'),
                        style: type.telemetry(color: colors.sand),
                      ),
                      const SizedBox(width: Spacing.lg),
                      Expanded(
                        child: Text(
                          items[i],
                          style: type.body16.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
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

class _CaseStudyCta extends StatelessWidget {
  const _CaseStudyCta({required this.onDiscuss});

  final VoidCallback onDiscuss;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);

    return AtelierPlate(
      borderRadius: Radii.panel,
      backgroundColor: colors.nightRaised,
      borderColor: colors.sand.withValues(alpha: 0.45),
      accentColor: colors.sand,
      spotlight: true,
      padding: const EdgeInsets.all(Spacing.xl),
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
            magnetic: true,
            onPressed: onDiscuss,
          ),
        ],
      ),
    );
  }
}

class _AdjacentPlate extends StatelessWidget {
  const _AdjacentPlate({
    required this.caption,
    required this.title,
    required this.isNext,
    required this.onTap,
  });

  final String caption;
  final String title;
  final bool isNext;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);

    return AtelierPlate(
      borderRadius: Radii.card,
      backgroundColor: colors.nightRaised,
      borderColor: colors.line,
      spotlight: true,
      padding: const EdgeInsets.all(Spacing.lg),
      child: Column(
        crossAxisAlignment: isNext
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Text(
            caption,
            style: type.overline().copyWith(color: colors.textMuted),
          ),
          const SizedBox(height: Spacing.xs),
          PortfolioTextLink(
            label: '$caption: $title',
            textStyle: type.heading24,
            leading: isNext ? null : const GlyphIcon(Glyph.arrowBack, size: 22),
            showArrow: isNext,
            onTap: onTap,
          ),
        ],
      ),
    );
  }
}

class _CaseStudyFacts extends StatelessWidget {
  const _CaseStudyFacts({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);

    return AtelierPlate(
      borderRadius: Radii.panel,
      backgroundColor: colors.nightRaised,
      borderColor: colors.lineStrong,
      spotlight: true,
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
              if (projectHasReleaseDate(project))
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
