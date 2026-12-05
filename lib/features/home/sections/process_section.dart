import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/design/typography.dart';
import 'package:sayed_saad_portfolio/core/l10n/app_localizations.dart';
import 'package:sayed_saad_portfolio/core/widgets/section_shell.dart';
import 'package:sayed_saad_portfolio/features/content/data/site_content.dart';
import 'package:sayed_saad_portfolio/features/content/domain/content_models.dart';

/// The working process as a timeline: the rule draws itself when it enters
/// the page and the step nodes pop onto it in sequence. It runs across the
/// page on wide layouts and down the reading edge on narrow ones.
class ProcessSection extends StatelessWidget {
  const ProcessSection({super.key, this.sectionKey});

  final Key? sectionKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SectionShell(
      sectionKey: sectionKey,
      surface: SectionSurface.night,
      topBorder: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final horizontal =
              LayoutTier.fromWidth(constraints.maxWidth) == LayoutTier.expanded;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ScrollReveal(
                child: SectionHeader(
                  eyebrow: l10n.sectionProcessEyebrow,
                  title: l10n.sectionProcessTitle,
                  lead: l10n.sectionProcessLead,
                ),
              ),
              const SizedBox(height: Spacing.xl + 8),
              if (horizontal)
                const _HorizontalTimeline(steps: portfolioProcessSteps)
              else
                const _VerticalTimeline(steps: portfolioProcessSteps),
            ],
          );
        },
      ),
    );
  }
}

/// Four steps across the page, each hanging under its own node.
class _HorizontalTimeline extends StatelessWidget {
  const _HorizontalTimeline({required this.steps});

  final List<ProcessStep> steps;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 24,
          child: Stack(
            children: [
              // The rule starts and ends at the first and last node.
              PositionedDirectional(
                start: 7,
                end: 7,
                top: 11.5,
                child: const DrawnLine(axis: Axis.horizontal),
              ),
              Row(
                children: [
                  for (var i = 0; i < steps.length; i++)
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: _TimelineNode(index: i),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: Spacing.lg),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < steps.length; i++) ...[
              if (i > 0) const SizedBox(width: Spacing.lg),
              Expanded(child: _ProcessStep(step: steps[i], numberSize: 72)),
            ],
          ],
        ),
      ],
    );
  }
}

/// The steps stacked down a rule on the reading edge.
class _VerticalTimeline extends StatelessWidget {
  const _VerticalTimeline({required this.steps});

  final List<ProcessStep> steps;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 28,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _TimelineNode(index: i),
                      if (i < steps.length - 1) ...[
                        const SizedBox(height: Spacing.sm),
                        // Centred under the node, which is 14 wide.
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(
                              start: 6.5,
                            ),
                            child: const DrawnLine(axis: Axis.vertical),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: Spacing.md),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: Spacing.xl),
                    child: _ProcessStep(step: steps[i], numberSize: 56),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// A step number set as a large outline: it gives the sequence its rhythm
/// without competing with the titles.
class _ProcessStep extends StatelessWidget {
  const _ProcessStep({required this.step, required this.numberSize});

  final ProcessStep step;
  final double numberSize;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = colors.textSecondary.withValues(alpha: 0.9);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: step.number,
          excludeSemantics: true,
          child: MediaQuery.withNoTextScaling(
            child: Text(
              step.number,
              style: type.displayXl.copyWith(
                fontSize: numberSize,
                height: 1,
                letterSpacing: -0.04 * numberSize,
                foreground: outline,
              ),
            ),
          ),
        ),
        const SizedBox(height: Spacing.md),
        Semantics(
          header: true,
          headingLevel: 3,
          child: Text(
            step.title.of(context),
            style: type.heading24.copyWith(color: colors.textPrimary),
          ),
        ),
        const SizedBox(height: Spacing.xs),
        Text(
          step.description.of(context),
          style: type.body16.copyWith(color: colors.textSecondary),
        ),
      ],
    );
  }
}

/// A node that pops onto the rule once the timeline scrolls into view. Each
/// node waits for its own beat inside the shared drawing duration.
class _TimelineNode extends StatefulWidget {
  const _TimelineNode({required this.index});

  final int index;

  @override
  State<_TimelineNode> createState() => _TimelineNodeState();
}

class _TimelineNodeState extends State<_TimelineNode>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: MotionTokens.draw,
  );
  late final CurvedAnimation _pop = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      (widget.index * 0.12).clamp(0.0, 0.6),
      (widget.index * 0.12 + 0.4).clamp(0.0, 1.0),
      curve: MotionTokens.pop,
    ),
  );
  bool _started = false;

  void _handleVisible(bool visible) {
    if (!visible || _started || !mounted) return;
    _started = true;
    _controller.forward();
  }

  @override
  void dispose() {
    _pop.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);

    // A ring in the section ground hides the rule where the node sits.
    final node = Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: colors.sand,
        shape: BoxShape.circle,
        border: Border.all(color: colors.night, width: 3),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colors.sand.withValues(alpha: 0.45),
            blurRadius: 14,
            spreadRadius: -2,
          ),
        ],
      ),
    );

    if (motionReduced(context)) return node;
    return ViewportObserver(
      onChange: _handleVisible,
      child: ScaleTransition(scale: _pop, child: node),
    );
  }
}
