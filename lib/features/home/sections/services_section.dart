import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/design/typography.dart';
import 'package:sayed_saad_portfolio/core/l10n/app_localizations.dart';
import 'package:sayed_saad_portfolio/core/widgets/glyphs.dart';
import 'package:sayed_saad_portfolio/core/widgets/portfolio_link.dart';
import 'package:sayed_saad_portfolio/core/widgets/section_shell.dart';
import 'package:sayed_saad_portfolio/features/content/data/site_content.dart';
import 'package:sayed_saad_portfolio/features/content/domain/content_models.dart';

/// Services as a ruled index rather than cards: each service is one row with
/// its title, what you get, who it suits and the way to start.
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
                  eyebrow: l10n.sectionServicesEyebrow,
                  title: l10n.sectionServicesTitle,
                  lead: l10n.sectionServicesLead,
                ),
              ),
              const SizedBox(height: Spacing.xl),
              // On wide layouts the two column labels are said once, above
              // the rows; on narrow ones each row repeats its own.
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
              for (var i = 0; i < portfolioServices.length; i++)
                ScrollReveal(
                  index: i,
                  child: _ServiceRow(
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

/// Shared four-column rhythm of a wide service row.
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
    required this.service,
    required this.tier,
    required this.stacked,
    required this.onStartWithService,
  });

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
    // Hover nudges the title toward the reading end and turns the row arrow
    // outward, into the link's own arrow.
    final active = _hovered && !reduced;

    final title = AnimatedContainer(
      duration: duration,
      curve: MotionTokens.easeOut,
      transform: Matrix4.translationValues(active ? (rtl ? -6 : 6) : 0, 0, 0),
      child: Text(
        service.title.of(context),
        style: type
            .responsiveDisplayMd(widget.tier)
            .copyWith(color: colors.textPrimary),
      ),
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
    final arrow = _RowArrow(active: active, rtl: rtl, duration: duration);

    final Widget body;
    if (widget.stacked) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: title),
              const SizedBox(width: Spacing.md),
              arrow,
            ],
          ),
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
        leading: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: title),
            const SizedBox(width: Spacing.md),
            arrow,
          ],
        ),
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
        padding: const EdgeInsets.symmetric(vertical: Spacing.xl),
        decoration: BoxDecoration(
          color: _hovered ? Palette.cardHover : Colors.transparent,
          border: Border(bottom: BorderSide(color: colors.line)),
        ),
        child: body,
      ),
    );
  }
}

/// Row marker: a quiet circle that lights up and tips outward on hover.
class _RowArrow extends StatelessWidget {
  const _RowArrow({
    required this.active,
    required this.rtl,
    required this.duration,
  });

  final bool active;
  final bool rtl;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: AnimatedRotation(
        turns: active ? (rtl ? 0.125 : -0.125) : 0,
        duration: duration,
        curve: MotionTokens.easeOut,
        child: AnimatedContainer(
          duration: duration,
          curve: MotionTokens.easeOut,
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active
                ? colors.nileLight.withValues(alpha: 0.16)
                : const Color(0x0AFFFFFF),
            border: Border.all(color: active ? colors.nileLight : colors.line),
          ),
          child: Center(
            child: GlyphIcon(
              Glyph.arrowForward,
              size: 16,
              color: active ? colors.nileLight : colors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}
