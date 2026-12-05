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

/// Status pill and the last update date, as one quiet line.
class _ProjectMeta extends StatelessWidget {
  const _ProjectMeta({required this.project});

  final Project project;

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
        StatusBadge(
          label: localizedStatusLabel(l10n, project),
          isSand: project.status == ProjectStatus.published,
        ),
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

/// Shared-element tag of a project's lead screenshot, so it can fly from any
/// card onto the project page.
String projectHeroTag(String slug) => 'project-screen-$slug';

/// One store screenshot in a phone frame; the picture zooms slightly under
/// the cursor.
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

/// Two screenshots leaning against each other, for narrow tiles. The lead
/// screenshot sits in front.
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
    final offset = frameWidth * 0.62;

    return SizedBox(
      width: frameWidth + offset,
      height: height + PhoneFrame.bezel * 2 + Spacing.md,
      child: Stack(
        children: [
          PositionedDirectional(
            start: 0,
            top: Spacing.md,
            child: Transform.rotate(
              angle: -0.06,
              child: _FramedShot(shot: shots[1], height: height),
            ),
          ),
          PositionedDirectional(
            start: offset,
            top: 0,
            child: Transform.rotate(
              angle: 0.04,
              child: _FramedShot(
                shot: shots[0],
                height: height,
                heroTag: heroTag,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Typographic tile for a project that has no screenshots to show: its
/// initials, outlined over a hairline grid. Decorative by design.
class MonogramTile extends StatelessWidget {
  const MonogramTile({super.key, required this.initials});

  final String initials;

  static const double size = 184;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final fontSize = size * 0.46;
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
          border: Border.all(color: colors.line),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0x14FFFFFF), Color(0x05FFFFFF)],
          ),
        ),
        child: CustomPaint(
          painter: _HairlineGridPainter(color: colors.line),
          child: Center(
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
    final paint = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..strokeWidth = 1;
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

/// The featured project as one wide stage: its story, facts and links on the
/// reading side, and a shelf of screenshots running off the far edge.
class FeaturedTaliaPlate extends StatelessWidget {
  const FeaturedTaliaPlate({
    super.key,
    required this.project,
    required this.onOpenCaseStudy,
    this.heroTag,
  });

  final Project project;
  final VoidCallback onOpenCaseStudy;

  /// Tag given to the lead screenshot in the shelf.
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final platformText = project.platforms
        .map((platform) => bidiIsolate(platform.of(context)))
        .join(' · ');

    return InteractiveCardSurface(
      borderRadius: Radii.panel,
      enableLift: false,
      spotlight: false,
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
                  _ProjectMeta(project: project),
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
                  Padding(
                    padding: EdgeInsets.fromLTRB(pad, 0, pad, pad),
                    child: shelf,
                  ),
                ],
              );
            }

            // The shelf sits on its own darker stage, reaching the far edge
            // of the plate, so the screenshots appear to run off it.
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
                        color: colors.nightDeep.withValues(alpha: 0.55),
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

/// A project told in one card: status, title, tagline, a pair of screenshots
/// and its links.
class SpreadProjectPlate extends StatelessWidget {
  const SpreadProjectPlate({
    super.key,
    required this.project,
    required this.onOpenCaseStudy,
    this.maxScreenshots = 2,
    this.heroTag,
  });

  /// Tag given to the lead screenshot.
  final String? heroTag;
  final Project project;
  final VoidCallback onOpenCaseStudy;
  final int maxScreenshots;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final previewShots = project.screenshots.take(maxScreenshots).toList();

    return InteractiveCardSurface(
      borderRadius: Radii.card,
      padding: const EdgeInsets.all(Spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ProjectMeta(project: project),
              const SizedBox(height: Spacing.md),
              Text(
                project.title.of(context),
                style: type.heading24.copyWith(color: colors.textPrimary),
              ),
              const SizedBox(height: Spacing.xs),
              Text(
                project.tagline.of(context),
                style: type.body16.copyWith(color: colors.textSecondary),
              ),
              if (previewShots.isNotEmpty) ...[
                const SizedBox(height: Spacing.lg),
                Wrap(
                  spacing: Spacing.lg,
                  runSpacing: Spacing.lg,
                  children: [
                    for (var i = 0; i < previewShots.length; i++)
                      _FramedShot(
                        shot: previewShots[i],
                        height: 230,
                        heroTag: i == 0 ? heroTag : null,
                      ),
                  ],
                ),
              ],
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: Spacing.lg),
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
              _ProjectLinks(project: project, onOpenCaseStudy: onOpenCaseStudy),
            ],
          ),
        ],
      ),
    );
  }
}

/// Compact project card for the grid tiles. With [split] the text and the
/// picture sit side by side; otherwise the picture follows the text.
class ProjectTile extends StatelessWidget {
  const ProjectTile({
    super.key,
    required this.project,
    required this.onOpenCaseStudy,
    this.split = false,
    this.heroTag,
  });

  final Project project;
  final VoidCallback onOpenCaseStudy;
  final bool split;

  /// Tag given to the lead screenshot.
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final shots = project.screenshots.take(2).toList();

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ProjectMeta(project: project),
        const SizedBox(height: Spacing.sm),
        Text(
          project.title.of(context),
          style: type.heading24.copyWith(color: colors.textPrimary),
        ),
        const SizedBox(height: 2),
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
        _ProjectLinks(project: project, onOpenCaseStudy: onOpenCaseStudy),
      ],
    );

    // Projects still without screenshots get their initials instead of a
    // mock-up: nothing on the site shows an interface that does not exist.
    final Widget visual = Align(
      alignment: AlignmentDirectional.centerStart,
      child: shots.isEmpty
          ? MonogramTile(initials: monogramFor(project))
          : _ShotPair(shots: shots, height: 180, heroTag: heroTag),
    );

    return InteractiveCardSurface(
      borderRadius: Radii.card,
      padding: const EdgeInsets.all(Spacing.lg),
      child: !split
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                text,
                const SizedBox(height: Spacing.lg),
                visual,
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 5, child: text),
                const SizedBox(width: Spacing.xl),
                Expanded(flex: 4, child: visual),
              ],
            ),
    );
  }
}
