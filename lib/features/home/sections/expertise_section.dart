import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/app/router/app_base_path.dart';
import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/design/typography.dart';
import 'package:sayed_saad_portfolio/core/l10n/app_localizations.dart';
import 'package:sayed_saad_portfolio/core/localization/localized_text.dart';
import 'package:sayed_saad_portfolio/core/widgets/line_art.dart';
import 'package:sayed_saad_portfolio/core/widgets/portfolio_link.dart';
import 'package:sayed_saad_portfolio/core/widgets/section_shell.dart';
import 'package:sayed_saad_portfolio/features/content/data/site_content.dart';
import 'package:sayed_saad_portfolio/features/content/domain/content_models.dart';
import 'package:sayed_saad_portfolio/features/work/widgets/project_badges.dart';

/// Expertise as a unified architectural capability matrix: unequal spans divided
/// by intersecting hairline rules instead of six disconnected rounded boxes.
class ExpertiseSection extends StatelessWidget {
  const ExpertiseSection({super.key, this.sectionKey});

  final Key? sectionKey;

  static const List<LineGlyph> _glyphs = <LineGlyph>[
    LineGlyph.interfaces,
    LineGlyph.layers,
    LineGlyph.storage,
    LineGlyph.cloud,
    LineGlyph.documents,
    LineGlyph.checks,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = PortfolioColors.of(context);

    return SectionShell(
      sectionKey: sectionKey,
      surface: SectionSurface.nightRaised,
      topBorder: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final rows = switch (LayoutTier.fromWidth(constraints.maxWidth)) {
            LayoutTier.compact => const <List<int>>[
              [6],
              [6],
              [6],
              [6],
              [6],
              [6],
            ],
            LayoutTier.medium => const <List<int>>[
              [3, 3],
              [3, 3],
              [3, 3],
            ],
            LayoutTier.expanded => const <List<int>>[
              [4, 2],
              [2, 4],
              [3, 3],
            ],
          };

          final grid = <Widget>[];
          var groupIndex = 0;
          for (var r = 0; r < rows.length; r++) {
            final spans = rows[r];
            final hasBottomBorder = r + 1 < rows.length;
            final cells = <Widget>[];

            for (var c = 0; c < spans.length; c++) {
              final span = spans[c];
              final hasEndBorder = c + 1 < spans.length;
              cells.add(
                Expanded(
                  flex: span,
                  child: ScrollReveal(
                    index: groupIndex,
                    child: _ExpertiseMatrixCell(
                      index: groupIndex,
                      group: portfolioExpertise[groupIndex],
                      glyph: _glyphs[groupIndex],
                      wide: span >= 4,
                      hasEndBorder: hasEndBorder,
                      hasBottomBorder: hasBottomBorder,
                    ),
                  ),
                ),
              );
              groupIndex++;
            }

            grid.add(
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: cells,
                ),
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ScrollReveal(
                child: SectionHeader(
                  indexLabel: '04',
                  eyebrow: l10n.sectionExpertiseEyebrow,
                  title: l10n.sectionExpertiseTitle,
                  lead: l10n.sectionExpertiseLead,
                ),
              ),
              const SizedBox(height: Spacing.xl),
              Container(
                decoration: BoxDecoration(
                  color: colors.nightDeep.withValues(alpha: 0.55),
                  borderRadius: Radii.card,
                  border: Border.all(color: colors.lineStrong),
                ),
                child: ClipRRect(
                  borderRadius: Radii.card,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: grid,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ExpertiseMatrixCell extends StatefulWidget {
  const _ExpertiseMatrixCell({
    required this.index,
    required this.group,
    required this.glyph,
    required this.wide,
    required this.hasEndBorder,
    required this.hasBottomBorder,
  });

  final int index;
  final ExpertiseGroup group;
  final LineGlyph glyph;
  final bool wide;
  final bool hasEndBorder;
  final bool hasBottomBorder;

  @override
  State<_ExpertiseMatrixCell> createState() => _ExpertiseMatrixCellState();
}

class _ExpertiseMatrixCellState extends State<_ExpertiseMatrixCell> {
  final ValueNotifier<Offset?> _pointer = ValueNotifier<Offset?>(null);
  bool _hovered = false;

  @override
  void dispose() {
    _pointer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final reduced = motionReduced(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final duration = reduced ? Duration.zero : MotionTokens.base;
    final group = widget.group;

    final headerRow = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          bidiIsolate('0${widget.index + 1}'),
          style: type.telemetry(
            color: _hovered ? colors.sand : colors.textMuted,
          ),
        ),
        AnimatedContainer(
          duration: duration,
          curve: MotionTokens.easeOut,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: _hovered
                ? colors.nileLight.withValues(alpha: 0.12)
                : colors.nightDeep.withValues(alpha: 0.7),
            borderRadius: Radii.control,
            border: Border.all(
              color: _hovered
                  ? colors.nileLight.withValues(alpha: 0.45)
                  : colors.line,
            ),
            boxShadow: (!reduced && _hovered)
                ? <BoxShadow>[
                    BoxShadow(
                      color: colors.nileLight.withValues(alpha: 0.18),
                      blurRadius: 18,
                      spreadRadius: -4,
                    ),
                  ]
                : const <BoxShadow>[],
          ),
          child: AnimatedScale(
            scale: (!reduced && _hovered) ? 1.06 : 1.0,
            duration: duration,
            curve: MotionTokens.easeOut,
            child: LineGlyphIcon(widget.glyph, size: widget.wide ? 42 : 36),
          ),
        ),
      ],
    );

    final claim = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          group.title.of(context),
          style: type.heading24.copyWith(color: colors.textPrimary),
        ),
        const SizedBox(height: Spacing.xs),
        Text(
          group.summary.of(context),
          style: type.body16.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: Spacing.md),
        Wrap(
          spacing: Spacing.xs,
          runSpacing: Spacing.xs,
          children: [
            for (final item in group.capabilities) StackTag(label: item),
          ],
        ),
      ],
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onHover: (event) => _pointer.value = event.localPosition,
      onExit: (_) {
        setState(() => _hovered = false);
        _pointer.value = null;
      },
      child: AnimatedContainer(
        duration: duration,
        curve: MotionTokens.easeOut,
        decoration: BoxDecoration(
          color: _hovered
              ? colors.surface.withValues(alpha: 0.65)
              : Colors.transparent,
          border: Border(
            bottom: widget.hasBottomBorder
                ? BorderSide(color: colors.line)
                : BorderSide.none,
            right: (!rtl && widget.hasEndBorder)
                ? BorderSide(color: colors.line)
                : BorderSide.none,
            left: (rtl && widget.hasEndBorder)
                ? BorderSide(color: colors.line)
                : BorderSide.none,
          ),
        ),
        child: CustomPaint(
          painter: !reduced
              ? _CellSpotlightPainter(
                  pointer: _pointer,
                  color: colors.nileLight,
                )
              : null,
          child: Padding(
            padding: const EdgeInsets.all(Spacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    headerRow,
                    const SizedBox(height: Spacing.md),
                    claim,
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: Spacing.lg),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: PortfolioTextLink(
                      label:
                          '${l10n.expertiseDemonstratedIn}: ${group.projectTitle.of(context)}',
                      onTap: () =>
                          context.pushApp('/work/${group.projectSlug}'),
                      showArrow: true,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CellSpotlightPainter extends CustomPainter {
  _CellSpotlightPainter({required this.pointer, required this.color})
    : super(repaint: pointer);

  final ValueListenable<Offset?> pointer;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = pointer.value;
    if (center == null || size.isEmpty) return;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            color.withValues(alpha: 0.08),
            color.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: 220)),
    );
  }

  @override
  bool shouldRepaint(_CellSpotlightPainter oldDelegate) =>
      oldDelegate.color != color;
}
