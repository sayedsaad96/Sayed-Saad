import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/design/typography.dart';
import 'package:sayed_saad_portfolio/core/l10n/app_localizations.dart';
import 'package:sayed_saad_portfolio/core/localization/localized_text.dart';
import 'package:sayed_saad_portfolio/core/widgets/definition_list.dart';
import 'package:sayed_saad_portfolio/core/widgets/device_fan.dart';
import 'package:sayed_saad_portfolio/core/widgets/portfolio_link.dart';
import 'package:sayed_saad_portfolio/features/work/domain/project.dart';
import 'package:sayed_saad_portfolio/features/work/widgets/project_badges.dart';
import 'package:sayed_saad_portfolio/features/work/widgets/screenshot_shelf.dart';

String localizedLinkLabel(AppLocalizations l10n, ProjectLinkKind kind) {
  return switch (kind) {
    ProjectLinkKind.googlePlay => l10n.linkGooglePlay,
    ProjectLinkKind.github => l10n.linkGitHub,
    ProjectLinkKind.privacyPolicy => l10n.linkPrivacyPolicy,
  };
}

String localizedStatusLabel(AppLocalizations l10n, Project project) {
  if (project.isEarlierWork) return l10n.workEarlierLabel;
  return switch (project.status) {
    ProjectStatus.published => l10n.workPublishedLabel,
    ProjectStatus.inDevelopment => l10n.workInDevelopmentLabel,
  };
}

/// A release date only exists once a project ships. In-development work uses
/// the status pill as its single state marker instead of repeating the same
/// words in an "updated" field.
bool projectHasReleaseDate(Project project) =>
    project.status != ProjectStatus.inDevelopment;

/// Shared-element tag of a project's lead screenshot, so it can fly from any
/// showcase plate onto the case study page.
String projectHeroTag(String slug) => 'project-screen-$slug';

/// Optional index badge, publishing state, and last update date.
class _ProjectMeta extends StatelessWidget {
  const _ProjectMeta({required this.project, this.indexLabel});

  final Project project;
  final String? indexLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);

    return Wrap(
      spacing: Spacing.sm,
      runSpacing: Spacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (indexLabel case final idx?) ...[
          Text(idx, style: type.telemetry(color: colors.nileLight)),
          Container(width: 12, height: 1, color: colors.lineStrong),
        ],
        StatusBadge(
          label: localizedStatusLabel(l10n, project),
          isSand: project.status == ProjectStatus.published,
        ),
        if (projectHasReleaseDate(project))
          Text(
            project.lastUpdated.of(context),
            style: type.label14.copyWith(color: colors.textMuted),
          ),
      ],
    );
  }
}

/// The case study link followed by the project's public links.
class _ProjectLinks extends StatelessWidget {
  const _ProjectLinks({required this.project, required this.onOpenCaseStudy});

  final Project project;
  final VoidCallback onOpenCaseStudy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: Spacing.md,
      runSpacing: Spacing.xs,
      children: [
        PortfolioTextLink(
          label: l10n.caseStudyOverviewHeading,
          onTap: onOpenCaseStudy,
          showArrow: true,
        ),
        for (final link in project.links)
          PortfolioTextLink(
            label: localizedLinkLabel(l10n, link.kind),
            externalUri: link.uri,
            showArrow: true,
          ),
      ],
    );
  }
}

/// One store screenshot in a slim architectural phone frame; zooms slightly
/// inside its clip under the cursor.
class _FramedShot extends StatelessWidget {
  const _FramedShot({required this.shot, required this.height, this.heroTag});

  final ProjectScreenshot shot;
  final double height;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final width = height * shot.aspectRatio;
    final picture = HoverScaleClip(
      borderRadius: Radii.subtle,
      hoverScale: 1.04,
      child: Image.asset(
        shot.assetPath,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
        cacheWidth: (width * 2).round(),
      ),
    );
    final Widget content = switch (heroTag) {
      final tag? => Hero(tag: tag, child: picture),
      null => picture,
    };
    return PhoneFrame(
      screenWidth: width,
      screenHeight: height,
      semanticLabel: shot.caption.of(context),
      child: content,
    );
  }
}

/// Two screenshots offset with architectural perspective depth, keeping the lead
/// screenshot foremost.
class _ShotPair extends StatelessWidget {
  const _ShotPair({required this.shots, required this.height, this.heroTag});

  final List<ProjectScreenshot> shots;
  final double height;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    if (shots.isEmpty) return const SizedBox.shrink();
    if (shots.length == 1) {
      return _FramedShot(shot: shots.first, height: height, heroTag: heroTag);
    }
    final frameWidth = height * shots.first.aspectRatio + PhoneFrame.bezel * 2;
    final offset = frameWidth * 0.68;

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.center,
      child: SizedBox(
        width: frameWidth + offset,
        height: height + PhoneFrame.bezel * 2 + Spacing.md,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            PositionedDirectional(
              start: offset,
              top: Spacing.md,
              child: Transform.rotate(
                angle: 0.045,
                child: _FramedShot(shot: shots[1], height: height * 0.94),
              ),
            ),
            PositionedDirectional(
              start: 0,
              top: 0,
              child: Transform.rotate(
                angle: -0.035,
                child: _FramedShot(
                  shot: shots[0],
                  height: height,
                  heroTag: heroTag,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Typographic blueprint tile for a project without UI screenshots yet:
/// outlined monogram over a hairline coordinate grid.
class MonogramTile extends StatelessWidget {
  const MonogramTile({super.key, required this.initials, this.size = 184});

  final String initials;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final fontSize = size * 0.44;
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = colors.nileLight.withValues(alpha: 0.9);

    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: Radii.card,
          border: Border.all(color: colors.lineStrong),
          color: colors.nightDeep,
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 0.9,
            colors: <Color>[
              colors.nileLight.withValues(alpha: 0.14),
              colors.nightDeep,
            ],
          ),
          boxShadow: PortfolioShadows.card(colors),
        ),
        child: CustomPaint(
          painter: _HairlineGridPainter(color: colors.line),
          child: Stack(
            children: [
              Center(
                child: MediaQuery.withNoTextScaling(
                  child: Text(
                    initials,
                    style: type.displayLg.copyWith(
                      fontSize: fontSize,
                      height: 1,
                      letterSpacing: -0.04 * fontSize,
                      foreground: outline,
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                top: 10,
                start: 10,
                child: PulsingBeacon(color: colors.nileLight, size: 5.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HairlineGridPainter extends CustomPainter {
  const _HairlineGridPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.longestSide * 0.6;
    final paint = Paint()
      ..strokeWidth = 1
      ..shader = RadialGradient(
        colors: <Color>[
          color.withValues(alpha: 0.9),
          color.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    for (var i = 1; i < 4; i++) {
      final x = size.width * i / 4;
      final y = size.height * i / 4;
      canvas
        ..drawLine(Offset(x, 0), Offset(x, size.height), paint)
        ..drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_HairlineGridPainter oldDelegate) =>
      oldDelegate.color != color;
}

String monogramFor(Project project) {
  return project.title.en
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .take(2)
      .map((word) => word[0].toUpperCase())
      .join();
}

/// 01 · Flagship wide stage: story, facts and links on the reading side, and a
/// cinema shelf of screenshots on a deep emerald plinth.
class FeaturedTaliaPlate extends StatelessWidget {
  const FeaturedTaliaPlate({
    super.key,
    required this.project,
    required this.onOpenCaseStudy,
    this.heroTag,
    this.indexLabel = '01',
  });

  final Project project;
  final VoidCallback onOpenCaseStudy;
  final String? heroTag;
  final String? indexLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final platformText = project.platforms
        .map((platform) => bidiIsolate(platform.of(context)))
        .join(' · ');

    return AtelierPlate(
      borderRadius: Radii.panel,
      backgroundColor: colors.nightRaised,
      borderColor: colors.lineStrong,
      spotlight: true,
      child: ClipRRect(
        borderRadius: Radii.panel,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final tier = LayoutTier.fromWidth(constraints.maxWidth);
            final expanded = tier == LayoutTier.expanded;
            final pad = tier == LayoutTier.compact ? Spacing.lg : Spacing.xl;

            final intro = Padding(
              padding: EdgeInsets.all(pad),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ProjectMeta(project: project, indexLabel: indexLabel),
                  const SizedBox(height: Spacing.md),
                  Text(
                    project.title.of(context),
                    style: type
                        .responsiveDisplayMd(tier)
                        .copyWith(color: colors.textPrimary),
                  ),
                  const SizedBox(height: Spacing.xs),
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: LayoutTokens.maxProseWidth,
                    ),
                    child: Text(
                      project.tagline.of(context),
                      style: type.lead20.copyWith(color: colors.textSecondary),
                    ),
                  ),
                  const SizedBox(height: Spacing.lg),
                  DefinitionList(
                    entries: <DefinitionEntry>[
                      (
                        label: l10n.caseStudyFactsRole,
                        value: project.role.of(context),
                      ),
                      (
                        label: l10n.caseStudyFactsPlatforms,
                        value: platformText,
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
                      for (final item in project.stack) StackTag(label: item),
                    ],
                  ),
                  const SizedBox(height: Spacing.lg),
                  _ProjectLinks(
                    project: project,
                    onOpenCaseStudy: onOpenCaseStudy,
                  ),
                ],
              ),
            );

            final shelf = ScreenshotShelf(
              screenshots: project.screenshots,
              heroTag: heroTag,
              itemHeight: switch (tier) {
                LayoutTier.compact => 280,
                LayoutTier.medium => 340,
                LayoutTier.expanded => 400,
              },
            );

            if (!expanded) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  intro,
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Palette.stageEmerald,
                      gradient: RadialGradient(
                        center: const Alignment(0.15, -0.2),
                        radius: 0.95,
                        colors: <Color>[
                          colors.nileLight.withValues(alpha: 0.14),
                          Palette.stageEmerald,
                        ],
                      ),
                      border: Border(top: BorderSide(color: colors.line)),
                    ),
                    padding: EdgeInsets.all(pad),
                    child: shelf,
                  ),
                ],
              );
            }

            return Stack(
              children: [
                PositionedDirectional(
                  top: 0,
                  bottom: 0,
                  end: 0,
                  width: constraints.maxWidth * 7 / 12,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Palette.stageEmerald,
                        gradient: RadialGradient(
                          center: const Alignment(0.0, -0.15),
                          radius: 0.95,
                          colors: <Color>[
                            colors.nileLight.withValues(alpha: 0.15),
                            Palette.stageEmerald,
                          ],
                        ),
                        border: BorderDirectional(
                          start: BorderSide(color: colors.line),
                        ),
                      ),
                    ),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: intro),
                    Expanded(
                      flex: 7,
                      child: Padding(
                        padding: EdgeInsets.all(pad),
                        child: shelf,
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

/// 02 · Reversed editorial spread for Annex Group: visual stage on the reading
/// start (slate atmospheric backdrop + staggered screens with parallax) and
/// problem-led narrative on the end.
class AnnexEditorialPlate extends StatelessWidget {
  const AnnexEditorialPlate({
    super.key,
    required this.project,
    required this.onOpenCaseStudy,
    this.heroTag,
    this.indexLabel = '02',
  });

  final Project project;
  final VoidCallback onOpenCaseStudy;
  final String? heroTag;
  final String? indexLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final shots = project.screenshots.take(2).toList();

    return AtelierPlate(
      borderRadius: Radii.panel,
      backgroundColor: colors.nightRaised,
      borderColor: colors.lineStrong,
      spotlight: true,
      child: ClipRRect(
        borderRadius: Radii.panel,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final tier = LayoutTier.fromWidth(constraints.maxWidth);
            final expanded = tier == LayoutTier.expanded;
            final pad = tier == LayoutTier.compact ? Spacing.lg : Spacing.xl;

            final visualStage = Container(
              decoration: BoxDecoration(
                color: Palette.stageSlate,
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 0.9,
                  colors: <Color>[
                    colors.nileLight.withValues(alpha: 0.14),
                    Palette.stageSlate,
                  ],
                ),
                border: expanded
                    ? BorderDirectional(end: BorderSide(color: colors.line))
                    : Border(bottom: BorderSide(color: colors.line)),
              ),
              child: CustomPaint(
                painter: _HairlineGridPainter(color: colors.line),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: pad,
                    vertical: expanded ? Spacing.xxl : Spacing.xl,
                  ),
                  child: Center(
                    child: Parallax(
                      factor: 0.04,
                      maxShift: 20,
                      child: _ShotPair(
                        shots: shots,
                        height: expanded ? 280 : 220,
                        heroTag: heroTag,
                      ),
                    ),
                  ),
                ),
              ),
            );

            final story = Padding(
              padding: EdgeInsets.all(pad),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _ProjectMeta(project: project, indexLabel: indexLabel),
                  const SizedBox(height: Spacing.md),
                  Text(
                    project.title.of(context),
                    style: type
                        .responsiveDisplayMd(tier)
                        .copyWith(color: colors.textPrimary),
                  ),
                  const SizedBox(height: Spacing.xs),
                  Text(
                    project.tagline.of(context),
                    style: type.lead20.copyWith(color: colors.textSecondary),
                  ),
                  const SizedBox(height: Spacing.md),
                  Text(
                    project.problem.of(context),
                    style: type.body16.copyWith(color: colors.textMuted),
                  ),
                  const SizedBox(height: Spacing.lg),
                  DefinitionList(
                    entries: <DefinitionEntry>[
                      (
                        label: l10n.caseStudyFactsPlatforms,
                        value: project.platforms
                            .map((p) => bidiIsolate(p.of(context)))
                            .join(' · '),
                      ),
                    ],
                  ),
                  const SizedBox(height: Spacing.md),
                  Wrap(
                    spacing: Spacing.xs,
                    runSpacing: Spacing.xs,
                    children: [
                      for (final item in project.stack.take(6))
                        StackTag(label: item),
                    ],
                  ),
                  const SizedBox(height: Spacing.lg),
                  _ProjectLinks(
                    project: project,
                    onOpenCaseStudy: onOpenCaseStudy,
                  ),
                ],
              ),
            );

            if (!expanded) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [visualStage, story],
              );
            }

            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 6, child: visualStage),
                  Expanded(flex: 6, child: story),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// 05 · Full-width architectural blueprint plate for Mini Business OS (no
/// mockups, keeping strictly to verified project reality).
class MiniOsBlueprintPlate extends StatelessWidget {
  const MiniOsBlueprintPlate({
    super.key,
    required this.project,
    required this.onOpenCaseStudy,
    this.indexLabel = '05',
  });

  final Project project;
  final VoidCallback onOpenCaseStudy;
  final String? indexLabel;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);

    return AtelierPlate(
      borderRadius: Radii.panel,
      backgroundColor: colors.nightDeep,
      borderColor: colors.lineStrong,
      spotlight: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tier = LayoutTier.fromWidth(constraints.maxWidth);
          final expanded = tier == LayoutTier.expanded;
          final pad = tier == LayoutTier.compact ? Spacing.lg : Spacing.xl;

          final blueprintPanel = Padding(
            padding: EdgeInsets.all(pad),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                MonogramTile(
                  initials: monogramFor(project),
                  size: expanded ? 196 : 156,
                ),
                const SizedBox(height: Spacing.md),
                Text(
                  project.platforms
                      .map((p) => bidiIsolate(p.of(context)))
                      .join(' · '),
                  style: type.label14.copyWith(color: colors.nileLight),
                ),
              ],
            ),
          );

          final narrative = Padding(
            padding: EdgeInsets.all(pad),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _ProjectMeta(project: project, indexLabel: indexLabel),
                const SizedBox(height: Spacing.md),
                Text(
                  project.title.of(context),
                  style: type
                      .responsiveDisplayMd(tier)
                      .copyWith(color: colors.textPrimary),
                ),
                const SizedBox(height: Spacing.xs),
                Text(
                  project.tagline.of(context),
                  style: type.lead20.copyWith(color: colors.textSecondary),
                ),
                const SizedBox(height: Spacing.md),
                Text(
                  project.summary.of(context),
                  style: type.body16.copyWith(color: colors.textMuted),
                ),
                const SizedBox(height: Spacing.lg),
                Wrap(
                  spacing: Spacing.xs,
                  runSpacing: Spacing.xs,
                  children: [
                    for (final item in project.stack) StackTag(label: item),
                  ],
                ),
                const SizedBox(height: Spacing.lg),
                Container(height: 1, color: colors.line),
                const SizedBox(height: Spacing.xs),
                _ProjectLinks(
                  project: project,
                  onOpenCaseStudy: onOpenCaseStudy,
                ),
              ],
            ),
          );

          if (!expanded) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [blueprintPanel, narrative],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(flex: 4, child: blueprintPanel),
              Container(width: 1, height: 260, color: colors.line),
              Expanded(flex: 8, child: narrative),
            ],
          );
        },
      ),
    );
  }
}

/// Editorial showcase card with a tinted visual stage for its phone frames.
class SpreadProjectPlate extends StatelessWidget {
  const SpreadProjectPlate({
    super.key,
    required this.project,
    required this.onOpenCaseStudy,
    this.maxScreenshots = 2,
    this.heroTag,
    this.stageTint,
    this.indexLabel,
  });

  final String? heroTag;
  final Project project;
  final VoidCallback onOpenCaseStudy;
  final int maxScreenshots;
  final Color? stageTint;
  final String? indexLabel;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final previewShots = project.screenshots.take(maxScreenshots).toList();

    return InteractiveCardSurface(
      borderRadius: Radii.card,
      backgroundColor: colors.nightRaised,
      hoverBackgroundColor: colors.surface,
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: Radii.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (previewShots.isNotEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: Spacing.lg,
                      vertical: Spacing.xl,
                    ),
                    decoration: BoxDecoration(
                      color: stageTint ?? Palette.stageSage,
                      gradient: RadialGradient(
                        center: Alignment.center,
                        radius: 0.95,
                        colors: <Color>[
                          colors.nileLight.withValues(alpha: 0.12),
                          stageTint ?? Palette.stageSage,
                        ],
                      ),
                      border: Border(bottom: BorderSide(color: colors.line)),
                    ),
                    child: Center(
                      child: Wrap(
                        spacing: Spacing.lg,
                        runSpacing: Spacing.lg,
                        alignment: WrapAlignment.center,
                        children: [
                          for (var i = 0; i < previewShots.length; i++)
                            _FramedShot(
                              shot: previewShots[i],
                              height: 224,
                              heroTag: i == 0 ? heroTag : null,
                            ),
                        ],
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Spacing.lg,
                    Spacing.lg,
                    Spacing.lg,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ProjectMeta(project: project, indexLabel: indexLabel),
                      const SizedBox(height: Spacing.md),
                      Text(
                        project.title.of(context),
                        style: type.heading24.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: Spacing.xs),
                      Text(
                        project.tagline.of(context),
                        style: type.body16.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(Spacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: Spacing.xs,
                    runSpacing: Spacing.xs,
                    children: [
                      for (final item in project.stack.take(5))
                        StackTag(label: item),
                    ],
                  ),
                  const SizedBox(height: Spacing.md),
                  Container(height: 1, color: colors.line),
                  const SizedBox(height: Spacing.xs),
                  _ProjectLinks(
                    project: project,
                    onOpenCaseStudy: onOpenCaseStudy,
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

/// Compact architectural project tile: pairs narrative with either an angled
/// screenshot duo on a tinted plinth or an architectural monogram.
class ProjectTile extends StatelessWidget {
  const ProjectTile({
    super.key,
    required this.project,
    required this.onOpenCaseStudy,
    this.split = false,
    this.heroTag,
    this.stageTint,
    this.indexLabel,
  });

  final Project project;
  final VoidCallback onOpenCaseStudy;
  final bool split;
  final String? heroTag;
  final Color? stageTint;
  final String? indexLabel;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final shots = project.screenshots.take(2).toList();

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ProjectMeta(project: project, indexLabel: indexLabel),
            const SizedBox(height: Spacing.sm),
            Text(
              project.title.of(context),
              style: type.heading24.copyWith(color: colors.textPrimary),
            ),
            const SizedBox(height: 4),
            Text(
              project.platforms
                  .map((platform) => bidiIsolate(platform.of(context)))
                  .join(' · '),
              style: type.label14.copyWith(color: colors.textMuted),
            ),
            const SizedBox(height: Spacing.sm),
            Text(
              project.tagline.of(context),
              style: type.body16.copyWith(color: colors.textSecondary),
            ),
            const SizedBox(height: Spacing.md),
            Wrap(
              spacing: Spacing.xs,
              runSpacing: Spacing.xs,
              children: [
                for (final item in project.stack.take(4)) StackTag(label: item),
              ],
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: Spacing.md),
            Container(height: 1, color: colors.line),
            const SizedBox(height: Spacing.xs),
            _ProjectLinks(project: project, onOpenCaseStudy: onOpenCaseStudy),
          ],
        ),
      ],
    );

    final Widget visual = Container(
      padding: const EdgeInsets.all(Spacing.md),
      decoration: BoxDecoration(
        color: stageTint ?? Palette.stageIndigo,
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 0.95,
          colors: <Color>[
            colors.nileLight.withValues(alpha: 0.12),
            stageTint ?? Palette.stageIndigo,
          ],
        ),
        borderRadius: Radii.control,
        border: Border.all(color: colors.line),
      ),
      child: Center(
        child: shots.isEmpty
            ? MonogramTile(initials: monogramFor(project), size: 156)
            : _ShotPair(shots: shots, height: 184, heroTag: heroTag),
      ),
    );

    return InteractiveCardSurface(
      borderRadius: Radii.card,
      backgroundColor: colors.nightRaised,
      hoverBackgroundColor: colors.surface,
      padding: const EdgeInsets.all(Spacing.lg),
      child: !split
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                visual,
                const SizedBox(height: Spacing.lg),
                text,
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 6, child: text),
                const SizedBox(width: Spacing.xl),
                Expanded(flex: 5, child: visual),
              ],
            ),
    );
  }
}
