import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/app/router/app_base_path.dart';
import 'package:sayed_saad_portfolio/app/router/fragment_scroll_controller.dart';
import 'package:sayed_saad_portfolio/core/analytics/analytics.dart';
import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/widgets/app_shell.dart';
import 'package:sayed_saad_portfolio/features/contact/application/contact_controller.dart';
import 'package:sayed_saad_portfolio/features/contact/widgets/contact_section.dart';
import 'package:sayed_saad_portfolio/features/content/domain/content_models.dart';
import 'package:sayed_saad_portfolio/features/home/sections/about_section.dart';
import 'package:sayed_saad_portfolio/features/home/sections/expertise_section.dart';
import 'package:sayed_saad_portfolio/features/home/sections/hero_section.dart';
import 'package:sayed_saad_portfolio/features/home/sections/process_section.dart';
import 'package:sayed_saad_portfolio/features/home/sections/services_section.dart';
import 'package:sayed_saad_portfolio/features/home/sections/work_section.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key, this.initialFragment = ''});

  final String initialFragment;

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final ScrollController _scrollController = ScrollController();

  final GlobalKey _workKey = GlobalKey(debugLabel: 'section_work');
  final GlobalKey _servicesKey = GlobalKey(debugLabel: 'section_services');
  final GlobalKey _aboutKey = GlobalKey(debugLabel: 'section_about');
  final GlobalKey _expertiseKey = GlobalKey(debugLabel: 'section_expertise');
  final GlobalKey _processKey = GlobalKey(debugLabel: 'section_process');
  final GlobalKey _contactKey = GlobalKey(debugLabel: 'section_contact');

  static const List<String> _fragments = <String>[
    'work',
    'services',
    'about',
    'expertise',
    'process',
    'contact',
  ];

  String? _activeSection;
  double? _lastTrackedOffset;
  Timer? _sectionSettleTimer;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_trackActiveSection);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _trackActiveSection();
      if (widget.initialFragment.isNotEmpty) {
        _scrollToFragment(widget.initialFragment);
      }
    });
  }

  @override
  void didUpdateWidget(covariant HomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialFragment.isNotEmpty &&
        widget.initialFragment != oldWidget.initialFragment) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _scrollToFragment(widget.initialFragment);
      });
    }
  }

  GlobalKey? _keyForFragment(String fragment) {
    return switch (fragment.toLowerCase()) {
      'work' => _workKey,
      'services' => _servicesKey,
      'about' => _aboutKey,
      'expertise' => _expertiseKey,
      'process' => _processKey,
      'contact' => _contactKey,
      _ => null,
    };
  }

  /// Vertical room the floating header takes at the top of the page.
  double _headerRoom() =>
      LayoutTokens.headerHeight + MediaQuery.paddingOf(context).top;

  /// How far the top of a section sits below the top edge of the page's
  /// scroll view as currently laid out, or null before its first layout.
  double? _depthOf(GlobalKey? key) {
    final renderObject = key?.currentContext?.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return null;
    final viewport = RenderAbstractViewport.maybeOf(renderObject);
    final RenderBox? viewportBox = viewport is RenderBox
        ? viewport as RenderBox
        : null;
    if (viewportBox == null || !viewportBox.hasSize) return null;
    return renderObject.localToGlobal(Offset.zero).dy -
        viewportBox.localToGlobal(Offset.zero).dy;
  }

  /// Reports which section sits under the header, so the navigation can
  /// highlight it. Re-measured only once the page has moved a meaningful
  /// distance.
  void _trackActiveSection() {
    if (!mounted || !_scrollController.hasClients) return;
    final position = _scrollController.position;
    final offset = position.pixels;
    final last = _lastTrackedOffset;
    if (last != null &&
        (offset - last).abs() < 24 &&
        offset > 0 &&
        offset < position.maxScrollExtent - 1) {
      // Measured positions can cross a section boundary in the last few
      // pixels of an eased scroll or a wheel flick. Re-check once the page
      // has come to rest so the navigation never highlights the section
      // before the one on screen.
      _settleActiveSection();
      return;
    }
    _lastTrackedOffset = offset;

    // A section is current from the moment its top is this far down the
    // page: anywhere under the bar, or in the strip just beneath it.
    final threshold = _headerRoom() + 120;
    String? next;
    for (final fragment in _fragments) {
      final depth = _depthOf(_keyForFragment(fragment));
      if (depth != null && depth <= threshold) next = fragment;
    }
    if (next != _activeSection) setState(() => _activeSection = next);
  }

  void _settleActiveSection() {
    if (_sectionSettleTimer?.isActive ?? false) return;
    _sectionSettleTimer = Timer(const Duration(milliseconds: 160), () {
      _sectionSettleTimer = null;
      if (!mounted || !_scrollController.hasClients) return;
      _lastTrackedOffset = null;
      _trackActiveSection();
    });
  }

  /// Lands the section just under the floating header rather than at the
  /// very top edge, where the header would cover it.
  void _scrollToFragment(String fragment) {
    if (!_scrollController.hasClients) return;
    final depth = _depthOf(_keyForFragment(fragment));
    if (depth == null) return;
    final position = _scrollController.position;
    final target = (position.pixels + depth - _headerRoom() - Spacing.md).clamp(
      0.0,
      position.maxScrollExtent,
    );
    if (motionReduced(context)) {
      _scrollController.jumpTo(target);
      return;
    }
    _scrollController.animateTo(
      target,
      duration: MotionTokens.enter,
      curve: MotionTokens.decelerate,
    );
  }

  void _startWithService(InquiryProjectType projectType) {
    ref
        .read(analyticsProvider)
        .track(
          'cta_click',
          path: '/',
          locale: Localizations.localeOf(context).languageCode,
          properties: <String, Object?>{
            'cta': 'service_start',
            'projectType': projectType.name,
          },
        );
    ref.read(contactDraftProvider.notifier).selectProjectType(projectType);
    ref
        .read(fragmentScrollProvider.notifier)
        .navigateToFragment(context, 'contact');
  }

  @override
  void dispose() {
    _sectionSettleTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<FragmentScrollRequest?>(fragmentScrollProvider, (prev, next) {
      if (next == null) return;
      if (prev?.sequence == next.sequence) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _scrollToFragment(next.fragment);
      });
    });

    return AppShell(
      scrollController: _scrollController,
      activeSection: _activeSection,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HeroSection(
            onStartProject: () {
              ref
                  .read(analyticsProvider)
                  .track(
                    'cta_click',
                    path: '/',
                    locale: Localizations.localeOf(context).languageCode,
                    properties: <String, Object?>{'cta': 'hero_start_project'},
                  );
              ref
                  .read(fragmentScrollProvider.notifier)
                  .navigateToFragment(context, 'contact');
            },
            onOpenFeaturedProject: () {
              ref
                  .read(analyticsProvider)
                  .track(
                    'cta_click',
                    path: '/',
                    locale: Localizations.localeOf(context).languageCode,
                    properties: <String, Object?>{
                      'cta': 'hero_featured_case_study',
                      'project': 'talia-quran',
                    },
                  );
              context.pushApp('/work/talia-quran');
            },
            onOpenAllProjects: () {
              ref
                  .read(analyticsProvider)
                  .track(
                    'cta_click',
                    path: '/',
                    locale: Localizations.localeOf(context).languageCode,
                    properties: <String, Object?>{'cta': 'hero_all_projects'},
                  );
              context.pushApp('/work');
            },
          ),
          WorkSection(sectionKey: _workKey),
          ServicesSection(
            sectionKey: _servicesKey,
            onStartWithService: _startWithService,
          ),
          AboutSection(sectionKey: _aboutKey),
          ExpertiseSection(sectionKey: _expertiseKey),
          ProcessSection(sectionKey: _processKey),
          ContactSection(sectionKey: _contactKey),
        ],
      ),
    );
  }
}
