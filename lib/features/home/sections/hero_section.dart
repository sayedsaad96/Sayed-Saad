import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/config/site_config.dart';
import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/design/typography.dart';
import 'package:sayed_saad_portfolio/core/l10n/app_localizations.dart';
import 'package:sayed_saad_portfolio/core/localization/localized_text.dart';
import 'package:sayed_saad_portfolio/core/widgets/device_fan.dart';
import 'package:sayed_saad_portfolio/core/widgets/glyphs.dart';
import 'package:sayed_saad_portfolio/core/widgets/portfolio_link.dart';
import 'package:sayed_saad_portfolio/core/widgets/section_shell.dart';
import 'package:sayed_saad_portfolio/features/work/data/projects.dart';
import 'package:sayed_saad_portfolio/features/work/domain/project.dart';

/// Introduces the portfolio's specialty beside a preview of Talia Quran.
class HeroSection extends ConsumerWidget {
  const HeroSection({
    super.key,
    required this.onStartProject,
    required this.onOpenFeaturedProject,
    required this.onOpenAllProjects,
  });

  final VoidCallback onStartProject;
  final VoidCallback onOpenFeaturedProject;
  final VoidCallback onOpenAllProjects;

  static const Duration _beat = Duration(milliseconds: 75);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = PortfolioColors.of(context);
    final locale = Localizations.localeOf(context);
    final textScale = MediaQuery.textScalerOf(context).scale(100) / 100;
    final type = PortfolioTypography.forLocale(locale, textScale: textScale);
    final config = ref.watch(siteConfigProvider);

    final talia = findProjectBySlug('talia-quran')!;
    const tickerItems = <String>[
      'Flutter',
      'Dart',
      'Riverpod',
      'BLoC / Cubit',
      'GoRouter',
      'Isar',
      'Drift SQLite',
      'Supabase',
      'Firebase',
      'Arabic RTL',
      'Offline-First',
    ];

    return SectionShell(
      surface: SectionSurface.stage,
      topPadding: Spacing.lg,
      bottomPadding: 0,
      bleed: const _StackTicker(items: tickerItems),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tier = LayoutTier.fromWidth(constraints.maxWidth);
          final expanded = tier == LayoutTier.expanded;

          final eyebrow = HeroReveal(
            offsetY: 12,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.nightRaised.withValues(alpha: 0.78),
                borderRadius: Radii.pill,
                border: Border.all(
                  color: colors.nileLight.withValues(alpha: 0.30),
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: colors.nileLight.withValues(alpha: 0.10),
                    blurRadius: 18,
                    spreadRadius: -4,
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Spacing.md,
                  vertical: 7,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PulsingBeacon(color: colors.nileLight, size: 6),
                    const SizedBox(width: Spacing.xs + 2),
                    Flexible(
                      child: Text(
                        l10n.heroEyebrow,
                        style: type.overline().copyWith(color: colors.nileLight),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );

          final headline = MaskedLineReveal(
            delay: _beat,
            child: Semantics(
              header: true,
              headingLevel: 1,
              child: ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (bounds) => LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: <Color>[
                    const Color(0xFFFFFFFF),
                    const Color(0xFFE4F7F5),
                    colors.sand,
                  ],
                  stops: const <double>[0.0, 0.62, 1.0],
                ).createShader(
                  bounds,
                  textDirection: Directionality.of(context),
                ),
                child: Text(
                  l10n.heroHeadline,
                  style: type
                      .responsiveHero(tier)
                      .copyWith(color: colors.textPrimary),
                ),
              ),
            ),
          );

          final lead = HeroReveal(
            delay: _beat * 2,
            offsetY: 20,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Text(
                l10n.heroSubheadline,
                style: type.body18.copyWith(color: colors.textSecondary),
              ),
            ),
          );

          final actions = HeroReveal(
            delay: _beat * 3,
            offsetY: 18,
            child: Wrap(
              spacing: Spacing.md,
              runSpacing: Spacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                PortfolioButton(
                  label: l10n.heroCtaStartProject,
                  size: expanded
                      ? PortfolioButtonSize.large
                      : PortfolioButtonSize.regular,
                  trailingArrow: true,
                  magnetic: true,
                  onPressed: onStartProject,
                ),
                PortfolioButton(
                  label: l10n.heroCtaFeaturedProject,
                  size: expanded
                      ? PortfolioButtonSize.large
                      : PortfolioButtonSize.regular,
                  variant: PortfolioButtonVariant.secondary,
                  trailingArrow: true,
                  onPressed: onOpenFeaturedProject,
                ),
              ],
            ),
          );

          final proof = HeroReveal(
            delay: _beat * 4,
            offsetY: 14,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.nightRaised.withValues(alpha: 0.56),
                borderRadius: Radii.card,
                border: Border.all(color: colors.line),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Spacing.md,
                  vertical: Spacing.sm,
                ),
                child: Wrap(
                  spacing: Spacing.lg,
                  runSpacing: Spacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: colors.sand.withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colors.sand.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Center(
                            child: GlyphIcon(
                              Glyph.check,
                              size: 13,
                              color: colors.sand,
                            ),
                          ),
                        ),
                        const SizedBox(width: Spacing.xs + 2),
                        Flexible(
                          child: Text(
                            l10n.heroProofLine,
                            style: type.label14.copyWith(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (config.googlePlayUrl != null)
                      PortfolioTextLink(
                        label: l10n.heroProofLink,
                        externalUri: config.googlePlayUrl,
                        showArrow: true,
                        dense: true,
                      ),
                    PortfolioTextLink(
                      label: l10n.workAllProjectsLink,
                      onTap: onOpenAllProjects,
                      showArrow: true,
                      dense: true,
                    ),
                  ],
                ),
              ),
            ),
          );

          final copy = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              eyebrow,
              SizedBox(height: expanded ? Spacing.md : Spacing.sm),
              headline,
              SizedBox(height: expanded ? Spacing.md : Spacing.sm),
              lead,
              SizedBox(height: expanded ? Spacing.lg + 4 : Spacing.md),
              actions,
              if (expanded) ...[const SizedBox(height: Spacing.lg), proof],
            ],
          );

          final stage = HeroReveal(
            offsetY: 12,
            fromScale: 0.98,
            child: _HeroInteractiveStage(project: talia, tier: tier),
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (expanded)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: 7, child: copy),
                    const SizedBox(width: Spacing.xl),
                    Expanded(flex: 5, child: stage),
                  ],
                )
              else ...[
                copy,
                const SizedBox(height: Spacing.lg),
                stage,
                const SizedBox(height: Spacing.md),
                proof,
              ],
              const SizedBox(height: Spacing.xl),
            ],
          );
        },
      ),
    );
  }
}

/// Interactive Hero showcase stage: centers a live 3D perspective phone
/// paired with depth-offset companion screens and clickable screen-selector
/// tabs so visitors can inspect real application screens right inside the Hero.
class _HeroInteractiveStage extends StatefulWidget {
  const _HeroInteractiveStage({required this.project, required this.tier});

  final Project project;
  final LayoutTier tier;

  @override
  State<_HeroInteractiveStage> createState() => _HeroInteractiveStageState();
}

class _HeroInteractiveStageState extends State<_HeroInteractiveStage> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final reduced = motionReduced(context);
    final shots = widget.project.screenshots;

    final slides = <({String asset, String label})>[
      (asset: heroTaliaScreenshotAsset, label: l10n.heroPhoneCaption),
      for (var i = 0; i < 3 && i < shots.length; i++)
        (asset: shots[i].assetPath, label: shots[i].caption.of(context)),
    ];

    final current = slides[_selected.clamp(0, slides.length - 1)];
    final backAsset = slides[(_selected + 1) % slides.length].asset;
    final expanded = widget.tier == LayoutTier.expanded;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final phoneWidth = switch (widget.tier) {
      LayoutTier.compact => 156.0,
      LayoutTier.medium => 204.0,
      LayoutTier.expanded => 228.0,
    };
    final phoneHeight = phoneWidth / PhoneFrame.aspectRatio;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AtelierPlate(
          borderRadius: Radii.panel,
          backgroundColor: Palette.stageEmerald.withValues(alpha: 0.72),
          borderColor: colors.lineStrong,
          spotlight: true,
          padding: EdgeInsets.all(expanded ? Spacing.lg : Spacing.md),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: colors.sand,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: Spacing.xs),
                        Flexible(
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
                      ],
                    ),
                  ),
                  const SizedBox(width: Spacing.sm),
                  Text(
                    bidiIsolate('0${_selected + 1} / 0${slides.length}'),
                    style: type.telemetry(color: colors.nileLight),
                  ),
                ],
              ),
              const SizedBox(height: Spacing.md),
              Parallax(
                factor: 0.05,
                maxShift: 26,
                child: InteractiveDeviceFrame(
                  maxTilt: 0.06,
                  floatAmplitude: 5,
                  child: SizedBox(
                    height: phoneHeight + PhoneFrame.bezel * 2 + 12,
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        // Dual-tone radial atelier halo shifting subtly per slide.
                        Positioned.fill(
                          child: IgnorePointer(
                            child: AnimatedContainer(
                              duration: reduced
                                  ? Duration.zero
                                  : MotionTokens.enter,
                              curve: MotionTokens.decelerate,
                              decoration: BoxDecoration(
                                gradient: RadialGradient(
                                  center: Alignment(
                                    _selected.isEven ? 0.15 : -0.15,
                                    -0.1,
                                  ),
                                  radius: 0.95,
                                  colors: <Color>[
                                    (_selected.isEven
                                            ? colors.nileLight
                                            : colors.sand)
                                        .withValues(alpha: 0.22),
                                    colors.nile.withValues(alpha: 0.10),
                                    Colors.transparent,
                                  ],
                                  stops: const <double>[0.0, 0.48, 1.0],
                                ),
                              ),
                            ),
                          ),
                        ),
                        // Depth-offset companion screen tucked behind.
                        Transform.translate(
                          offset: Offset(
                            isRtl ? -phoneWidth / 4 : phoneWidth / 4,
                            14,
                          ),
                          child: Transform.rotate(
                            angle: isRtl ? -0.09 : 0.09,
                            child: Opacity(
                              opacity: 0.45,
                              child: ExcludeSemantics(
                                child: PhoneFrame(
                                  screenWidth: phoneWidth * 0.84,
                                  screenHeight: phoneHeight * 0.84,
                                  child: Image.asset(
                                    backAsset,
                                    fit: BoxFit.cover,
                                    filterQuality: FilterQuality.low,
                                    cacheWidth: (phoneWidth * 1.6).round(),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        // Primary interactive screen.
                        GestureDetector(
                          onTap: () => setState(
                            () => _selected = (_selected + 1) % slides.length,
                          ),
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: PhoneFrame(
                              screenWidth: phoneWidth,
                              screenHeight: phoneHeight,
                              semanticLabel: current.label,
                              child: AnimatedSwitcher(
                                duration: reduced
                                    ? Duration.zero
                                    : MotionTokens.base,
                                switchInCurve: MotionTokens.decelerate,
                                transitionBuilder: (child, animation) {
                                  if (reduced) return child;
                                  return FadeTransition(
                                    opacity: animation,
                                    child: ScaleTransition(
                                      scale: Tween<double>(
                                        begin: 0.96,
                                        end: 1.0,
                                      ).animate(animation),
                                      child: child,
                                    ),
                                  );
                                },
                                child: Image.asset(
                                  current.asset,
                                  key: ValueKey<String>(current.asset),
                                  fit: BoxFit.cover,
                                  filterQuality: FilterQuality.medium,
                                  cacheWidth: (phoneWidth * 2).round(),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: Spacing.md),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: Spacing.sm,
                  runSpacing: Spacing.xs,
                  children: [
                    Text(
                      current.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: type.label12.copyWith(color: colors.textSecondary),
                    ),
                    MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.35,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i < slides.length; i++) ...[
                            if (i > 0) const SizedBox(width: 4),
                            _StageStepDot(
                              index: i,
                              selected: i == _selected,
                              label: slides[i].label,
                              onTap: () => setState(() => _selected = i),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Spacing.sm),
              Container(height: 1, color: colors.line),
              const SizedBox(height: Spacing.sm),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  spacing: Spacing.xs,
                  runSpacing: Spacing.xs,
                  children: const <Widget>[
                    _StageCapabilityPill(
                      label: LocalizedText(
                        en: 'Offline-first',
                        ar: 'يعمل بلا اتصال',
                      ),
                    ),
                    _StageCapabilityPill(
                      label: LocalizedText(
                        en: 'Arabic RTL',
                        ar: 'عربي RTL',
                      ),
                    ),
                    _StageCapabilityPill(
                      label: LocalizedText(en: 'Flutter', ar: 'Flutter'),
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

class _StageCapabilityPill extends StatelessWidget {
  const _StageCapabilityPill({required this.label});

  final LocalizedText label;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.nightDeep.withValues(alpha: 0.65),
        borderRadius: Radii.subtle,
        border: Border.all(color: colors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          bidiIsolate(label.of(context)),
          style: type.label12.copyWith(color: colors.textMuted),
        ),
      ),
    );
  }
}

class _StageStepDot extends StatefulWidget {
  const _StageStepDot({
    required this.index,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final int index;
  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  State<_StageStepDot> createState() => _StageStepDotState();
}

class _StageStepDotState extends State<_StageStepDot> {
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
      label: widget.label,
      onTap: widget.onTap,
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
            constraints: const BoxConstraints(minWidth: 36, minHeight: 44),
            child: Center(
              child: AnimatedContainer(
                duration: reduced ? Duration.zero : MotionTokens.quick,
                curve: MotionTokens.easeOut,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: widget.selected
                      ? colors.sand
                      : (_hovered
                            ? colors.lineStrong
                            : colors.nightDeep.withValues(alpha: 0.65)),
                  borderRadius: Radii.subtle,
                  border: Border.all(
                    color: _focused
                        ? colors.nileLight
                        : (widget.selected ? colors.sand : colors.line),
                    width: _focused ? 2 : 1,
                  ),
                ),
                child: Text(
                  '0${widget.index + 1}',
                  style: type.telemetry(
                    color: widget.selected
                        ? colors.night
                        : colors.textSecondary,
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

/// Full-width ticker of the technologies behind the featured app. It is
/// decoration, so it is hidden from assistive technology and stops entirely
/// under reduced motion.
class _StackTicker extends StatelessWidget {
  const _StackTicker({required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);

    return ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
        decoration: BoxDecoration(
          color: colors.nightDeep.withValues(alpha: 0.7),
          border: Border(
            top: BorderSide(color: colors.line),
            bottom: BorderSide(color: colors.line),
          ),
        ),
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (bounds) => const LinearGradient(
            colors: <Color>[
              Color(0x00FFFFFF),
              Color(0xFFFFFFFF),
              Color(0xFFFFFFFF),
              Color(0x00FFFFFF),
            ],
            stops: <double>[0, 0.08, 0.92, 1],
          ).createShader(bounds),
          child: Marquee(
            gap: Spacing.lg,
            children: <Widget>[
              for (var i = 0; i < items.length; i++) ...[
                _TickerItem(label: items[i], warmAccent: i.isOdd),
                if (i + 1 < items.length) const SizedBox(width: Spacing.lg),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TickerItem extends StatelessWidget {
  const _TickerItem({required this.label, this.warmAccent = false});

  final String label;
  final bool warmAccent;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final dotColor = warmAccent ? colors.sand : colors.nileLight;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.nightRaised.withValues(alpha: 0.65),
        borderRadius: Radii.pill,
        border: Border.all(color: colors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 5,
              height: 5,
              transform: Matrix4.rotationZ(0.7854),
              decoration: BoxDecoration(
                color: dotColor.withValues(alpha: 0.9),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: dotColor.withValues(alpha: 0.55),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
            const SizedBox(width: Spacing.sm),
            Text(
              bidiIsolate(label),
              style: type.label14.copyWith(color: colors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
