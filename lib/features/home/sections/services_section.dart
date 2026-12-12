import 'package:material_ui/material_ui.dart';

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

const List<LineGlyph> _serviceGlyphs = <LineGlyph>[
  LineGlyph.interfaces,
  LineGlyph.layers,
  LineGlyph.checks,
  LineGlyph.documents,
  LineGlyph.cloud,
  LineGlyph.storage,
];

/// Services as an interactive architectural ledger: numbered rows between
/// hairline rules, hover edge bar, and one unmistakable CTA per service.
class ServicesSection extends StatelessWidget {
  const ServicesSection({
    super.key,
    required this.onStartWithService,
    this.sectionKey,
  });

  final ValueChanged<InquiryProjectType> onStartWithService;
  final Key? sectionKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SectionShell(
      sectionKey: sectionKey,
      surface: SectionSurface.nightRaised,
      topBorder: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tier = LayoutTier.fromWidth(constraints.maxWidth);
          // Below this width the title column is too narrow for words like
          // "development" and would break them mid-word; rows stack instead.
          final stacked = constraints.maxWidth < 900;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ScrollReveal(
                child: SectionHeader(
                  indexLabel: '02',
                  eyebrow: l10n.sectionServicesEyebrow,
                  title: l10n.sectionServicesTitle,
                  lead: l10n.sectionServicesLead,
                ),
              ),
              const SizedBox(height: Spacing.xl),
              if (!stacked)
                Padding(
                  padding: const EdgeInsets.only(bottom: Spacing.md),
                  child: _ServiceColumns(
                    leading: const SizedBox.shrink(),
                    deliverable: Text(
                      l10n.serviceDeliverableLabel,
                      style: _captionStyle(context),
                    ),
                    suited: Text(
                      l10n.serviceWhoItSuitsLabel,
                      style: _captionStyle(context),
                    ),
                    action: const SizedBox.shrink(),
                  ),
                ),
              Container(height: 1, color: PortfolioColors.of(context).line),
              for (var i = 0; i < portfolioServices.length; i++)
                ScrollReveal(
                  index: i,
                  child: _ServiceRow(
                    index: i,
                    service: portfolioServices[i],
                    tier: tier,
                    stacked: stacked,
                    onStartWithService: onStartWithService,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

TextStyle _captionStyle(BuildContext context) {
  return PortfolioTypography.of(context)
      .overline()
      .copyWith(color: PortfolioColors.of(context).textMuted);
}

class _ServiceColumns extends StatelessWidget {
  const _ServiceColumns({
    required this.leading,
    required this.deliverable,
    required this.suited,
    required this.action,
  });

  final Widget leading;
  final Widget deliverable;
  final Widget suited;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 4, child: leading),
        const SizedBox(width: Spacing.xl),
        Expanded(flex: 4, child: deliverable),
        const SizedBox(width: Spacing.xl),
        Expanded(flex: 3, child: suited),
        const SizedBox(width: Spacing.xl),
        Expanded(flex: 2, child: action),
      ],
    );
  }
}

class _ServiceRow extends StatefulWidget {
  const _ServiceRow({
    required this.index,
    required this.service,
    required this.tier,
    required this.stacked,
    required this.onStartWithService,
  });

  final int index;
  final ServiceItem service;
  final LayoutTier tier;
  final bool stacked;
  final ValueChanged<InquiryProjectType> onStartWithService;

  @override
  State<_ServiceRow> createState() => _ServiceRowState();
}

class _ServiceRowState extends State<_ServiceRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final reduced = motionReduced(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final duration = reduced ? Duration.zero : MotionTokens.base;
    final service = widget.service;
    final active = _hovered && !reduced;
    final indexLabel = bidiIsolate('0${widget.index + 1}');

    final glyph = _serviceGlyphs[widget.index % _serviceGlyphs.length];

    final titleBlock = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              indexLabel,
              style: type.telemetry(
                color: _hovered ? colors.sand : colors.nileLight,
              ),
            ),
            const SizedBox(height: Spacing.xs),
            AnimatedContainer(
              duration: duration,
              curve: MotionTokens.easeOut,
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: _hovered
                    ? colors.nileLight.withValues(alpha: 0.12)
                    : colors.nightDeep.withValues(alpha: 0.72),
                borderRadius: Radii.control,
                border: Border.all(
                  color: _hovered
                      ? colors.nileLight.withValues(alpha: 0.5)
                      : colors.line,
                ),
              ),
              child: Center(child: LineGlyphIcon(glyph, size: 22)),
            ),
          ],
        ),
        const SizedBox(width: Spacing.md),
        Expanded(
          child: AnimatedContainer(
            duration: duration,
            curve: MotionTokens.easeOut,
            transform: Matrix4.translationValues(
              active ? (rtl ? -6 : 6) : 0,
              0,
              0,
            ),
            child: Text(
              service.title.of(context),
              style: type
                  .responsiveDisplayMd(widget.tier)
                  .copyWith(color: colors.textPrimary),
            ),
          ),
        ),
      ],
    );

    final deliverable = Text(
      service.deliverable.of(context),
      style: type.body16.copyWith(color: colors.textSecondary),
    );
    final suited = Text(
      service.whoItSuits.of(context),
      style: type.body16.copyWith(color: colors.textMuted),
    );
    final start = Align(
      alignment: AlignmentDirectional.centerStart,
      child: PortfolioTextLink(
        label: l10n.serviceActionPrefix,
        onTap: () => widget.onStartWithService(service.projectType),
        showArrow: true,
      ),
    );

    final Widget body;
    if (widget.stacked) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          titleBlock,
          const SizedBox(height: Spacing.md),
          Text(l10n.serviceDeliverableLabel, style: _captionStyle(context)),
          const SizedBox(height: Spacing.xs),
          deliverable,
          const SizedBox(height: Spacing.md),
          Text(l10n.serviceWhoItSuitsLabel, style: _captionStyle(context)),
          const SizedBox(height: Spacing.xs),
          suited,
          const SizedBox(height: Spacing.lg),
          start,
        ],
      );
    } else {
      body = _ServiceColumns(
        leading: titleBlock,
        deliverable: deliverable,
        suited: suited,
        action: start,
      );
    }

    return MouseRegion(
      cursor: SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: duration,
        curve: MotionTokens.easeOut,
        padding: EdgeInsetsDirectional.only(
          start: _hovered ? Spacing.sm : 0,
          end: _hovered ? Spacing.xs : 0,
          top: Spacing.xl,
          bottom: Spacing.xl,
        ),
        decoration: BoxDecoration(
          color: _hovered
              ? colors.surface.withValues(alpha: 0.55)
              : Colors.transparent,
          gradient: _hovered
              ? LinearGradient(
                  begin: AlignmentDirectional.centerStart,
                  end: AlignmentDirectional.centerEnd,
                  colors: <Color>[
                    colors.nileLight.withValues(alpha: 0.08),
                    Colors.transparent,
                  ],
                  stops: const <double>[0.0, 0.55],
                )
              : null,
          border: Border(
            bottom: BorderSide(color: colors.line),
            left: rtl
                ? BorderSide.none
                : BorderSide(
                    color: _hovered ? colors.sand : Colors.transparent,
                    width: 2.5,
                  ),
            right: rtl
                ? BorderSide(
                    color: _hovered ? colors.sand : Colors.transparent,
                    width: 2.5,
                  )
                : BorderSide.none,
          ),
        ),
        child: body,
      ),
    );
  }
}
