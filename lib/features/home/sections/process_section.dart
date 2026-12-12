import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/design/typography.dart';
import 'package:sayed_saad_portfolio/core/l10n/app_localizations.dart';
import 'package:sayed_saad_portfolio/core/widgets/section_shell.dart';
import 'package:sayed_saad_portfolio/features/content/data/site_content.dart';
import 'package:sayed_saad_portfolio/features/content/domain/content_models.dart';

/// Working process as a blueprint timeline: self-drawing track, spring-popped
/// nodes, and interactive step numerals that illuminate on hover.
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
                  indexLabel: '05',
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
              PositionedDirectional(
                start: 7,
                end: 7,
                top: 11.5,
                child: DrawnLine(
                  axis: Axis.horizontal,
                  thickness: 1.5,
                  gradient: LinearGradient(
                    colors: <Color>[
                      PortfolioColors.of(context).nileLight.withValues(alpha: 0.65),
                      PortfolioColors.of(context).sand.withValues(alpha: 0.75),
                      PortfolioColors.of(context).nileLight.withValues(alpha: 0.65),
                    ],
                  ),
                ),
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
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(
                              start: 6.5,
                            ),
                            child: DrawnLine(
                              axis: Axis.vertical,
                              thickness: 1.5,
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: <Color>[
                                  PortfolioColors.of(context)
                                      .nileLight
                                      .withValues(alpha: 0.65),
                                  PortfolioColors.of(context)
                                      .sand
                                      .withValues(alpha: 0.75),
                                ],
                              ),
                            ),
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

class _ProcessStep extends StatefulWidget {
  const _ProcessStep({required this.step, required this.numberSize});

  final ProcessStep step;
  final double numberSize;

  @override
  State<_ProcessStep> createState() => _ProcessStepState();
}

class _ProcessStepState extends State<_ProcessStep> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final reduced = motionReduced(context);
    final duration = reduced ? Duration.zero : MotionTokens.quick;

    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = _hovered
          ? colors.sand
          : colors.nileLight.withValues(alpha: 0.78);
    final lift = (!reduced && _hovered) ? -4.0 : 0.0;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: duration,
        curve: MotionTokens.easeOut,
        transform: Matrix4.translationValues(0, lift, 0),
        padding: const EdgeInsets.all(Spacing.lg),
        decoration: BoxDecoration(
          color: _hovered
              ? colors.surface.withValues(alpha: 0.85)
              : colors.nightRaised.withValues(alpha: 0.65),
          borderRadius: Radii.card,
          border: Border.all(
            color: _hovered
                ? colors.nileLight.withValues(alpha: 0.45)
                : colors.line,
          ),
          boxShadow: PortfolioShadows.card(
            colors,
            hovered: _hovered && !reduced,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedContainer(
              duration: duration,
              height: 2,
              width: _hovered ? 48 : 24,
              decoration: BoxDecoration(
                borderRadius: Radii.pill,
                gradient: LinearGradient(
                  colors: <Color>[
                    _hovered ? colors.sand : colors.nileLight,
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            const SizedBox(height: Spacing.md),
            Semantics(
              label: widget.step.number,
              excludeSemantics: true,
              child: MediaQuery.withNoTextScaling(
                child: Text(
                  widget.step.number,
                  style: type.displayXl.copyWith(
                    fontSize: widget.numberSize,
                    height: 1,
                    letterSpacing: -0.04 * widget.numberSize,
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
                widget.step.title.of(context),
                style: type.heading24.copyWith(color: colors.textPrimary),
              ),
            ),
            const SizedBox(height: Spacing.xs),
            Text(
              widget.step.description.of(context),
              style: type.body16.copyWith(color: colors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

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

    final node = Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: colors.sand,
        shape: BoxShape.circle,
        border: Border.all(color: colors.night, width: 3),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colors.sand.withValues(alpha: 0.55),
            blurRadius: 16,
            spreadRadius: 1,
          ),
          BoxShadow(
            color: colors.nileLight.withValues(alpha: 0.25),
            blurRadius: 22,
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
