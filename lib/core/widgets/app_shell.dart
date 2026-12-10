import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/app/router/app_base_path.dart';
import 'package:sayed_saad_portfolio/app/router/fragment_scroll_controller.dart';
import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/widgets/shell_telemetry.dart';
import 'package:sayed_saad_portfolio/core/widgets/site_footer.dart';
import 'package:sayed_saad_portfolio/core/widgets/skip_link.dart';

/// One page's frame: the page's own scroll view (so its position survives
/// push and pop) with room for the floating header at its top, the skip link
/// below the header, and the footer.
///
/// The frame lives inside its route, so the skip link is the first tab stop
/// of every page. It publishes scroll state to the shell chrome, but only
/// while its route is the topmost one, so a page revealed by a back
/// navigation resumes control.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({
    super.key,
    required this.child,
    this.scrollController,
    this.activeSection,
  });

  final Widget child;
  final ScrollController? scrollController;

  /// Fragment id of the section currently under the header, if any.
  final String? activeSection;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  final FocusNode _mainFocusNode = FocusNode(debugLabel: 'mainContent');
  ScrollController? _ownedScrollController;
  ShellTelemetry? _telemetry;
  bool _publishScheduled = false;
  Locale? _lastLocale;
  double? _pendingLocaleScrollFraction;

  ScrollController get _effectiveController {
    return widget.scrollController ??
        (_ownedScrollController ??= ScrollController());
  }

  @override
  void initState() {
    super.initState();
    _telemetry = ShellScope.maybeOf(context);
    _effectiveController.addListener(_schedulePublish);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _telemetry ??= ShellScope.maybeOf(context);
    final currentLocale = Localizations.localeOf(context);
    if (_lastLocale != null && _lastLocale != currentLocale) {
      final controller = _effectiveController;
      if (controller.hasClients && controller.position.maxScrollExtent > 0) {
        final pixels = controller.position.pixels;
        if (pixels > 80) {
          _pendingLocaleScrollFraction =
              (pixels / controller.position.maxScrollExtent).clamp(0.0, 1.0);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            final fraction = _pendingLocaleScrollFraction;
            _pendingLocaleScrollFraction = null;
            if (fraction == null || !controller.hasClients) return;
            final max = controller.position.maxScrollExtent;
            if (max > 0) {
              controller.jumpTo((fraction * max).clamp(0.0, max));
            }
          });
        }
      }
    }
    _lastLocale = currentLocale;
    _schedulePublish();
  }

  @override
  void didUpdateWidget(covariant AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController?.removeListener(_schedulePublish);
      _effectiveController.addListener(_schedulePublish);
    }
    if (oldWidget.activeSection != widget.activeSection) _schedulePublish();
  }

  void _schedulePublish() {
    if (_publishScheduled || !mounted) return;
    _publishScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _publishScheduled = false;
      _publish();
    });
  }

  void _publish() {
    if (!mounted) return;
    final telemetry = _telemetry;
    if (telemetry == null) return;
    if (!(ModalRoute.isCurrentOf(context) ?? true)) return;
    final controller = _effectiveController;
    if (!controller.hasClients) return;
    final position = controller.position;
    telemetry
      ..attachScrollToTop(this, () => _scrollToTop(controller))
      ..publish(
        ShellSnapshot(
          offset: position.pixels,
          maxExtent: position.maxScrollExtent,
          section: widget.activeSection,
        ),
      );
  }

  void _scrollToTop(ScrollController controller) {
    if (!controller.hasClients) return;
    if (motionReduced(context)) {
      controller.jumpTo(0);
      return;
    }
    controller.animateTo(
      0,
      duration: MotionTokens.enter,
      curve: MotionTokens.decelerate,
    );
  }

  void _navigateToFragment(String fragment) {
    ref.read(fragmentScrollProvider.notifier).requestScroll(fragment);
    context.goApp('/#$fragment');
  }

  @override
  void dispose() {
    _effectiveController.removeListener(_schedulePublish);
    _telemetry?.detachScrollToTop(this);
    _ownedScrollController?.dispose();
    _mainFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final headerRoom = LayoutTokens.headerHeight + topInset;

    return Scaffold(
      body: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: Stack(
          children: [
            // The page scrolls under the transparent header, so its own
            // ground and backdrop reach the very top instead of stopping in a
            // hard edge below the bar. The room the header needs is a pinned,
            // invisible sliver: content slides beneath it, and whatever the
            // page scrolls into view (focus, caret) is revealed below the bar.
            FocusTraversalOrder(
              order: const NumericFocusOrder(1),
              child: Scrollbar(
                controller: _effectiveController,
                child: CustomScrollView(
                  controller: _effectiveController,
                  slivers: [
                    SliverPersistentHeader(
                      pinned: true,
                      delegate: _HeaderRoom(extent: headerRoom),
                    ),
                    SliverToBoxAdapter(
                      child: Focus(
                        focusNode: _mainFocusNode,
                        child: widget.child,
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: SiteFooter(
                        onNavigateHome: () => context.goApp('/'),
                        onNavigateWork: () => context.pushApp('/work'),
                        onNavigateFragment: _navigateToFragment,
                        onNavigateTop: () => _scrollToTop(_effectiveController),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Sits below the floating header so the revealed chip is never
            // covered by it.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.only(
                    top: LayoutTokens.headerHeight,
                  ),
                  child: FocusTraversalOrder(
                    order: const NumericFocusOrder(0),
                    child: SkipLink(
                      onActivate: () => _mainFocusNode.requestFocus(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Invisible pinned space that keeps the floating header clear of the page it
/// belongs to, and tells the scroll view how much of its top is covered.
class _HeaderRoom extends SliverPersistentHeaderDelegate {
  const _HeaderRoom({required this.extent});

  final double extent;

  @override
  double get minExtent => extent;

  @override
  double get maxExtent => extent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    // The box must fill the extent: the header reports the child's height as
    // its paint extent, and a smaller box is an invalid sliver geometry.
    return SizedBox(width: double.infinity, height: extent);
  }

  @override
  bool shouldRebuild(covariant _HeaderRoom oldDelegate) =>
      oldDelegate.extent != extent;
}
