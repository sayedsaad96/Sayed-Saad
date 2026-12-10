import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/app/router/app_base_path.dart';
import 'package:sayed_saad_portfolio/app/router/fragment_scroll_controller.dart';
import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/l10n/app_localizations.dart';
import 'package:sayed_saad_portfolio/core/localization/locale_controller.dart';
import 'package:sayed_saad_portfolio/core/widgets/cairo_clock.dart';
import 'package:sayed_saad_portfolio/core/widgets/shell_telemetry.dart';
import 'package:sayed_saad_portfolio/core/widgets/site_header.dart';

/// Persistent chrome above every route: the floating header and the compact
/// menu.
///
/// Pages render only their own content and scroll view, so route transitions
/// animate content alone and the header never rebuilds between pages. Pages
/// report their scroll state through [ShellTelemetry]. Keyboard traversal
/// reaches the header after a page's own tab stops, because routes hand
/// traversal back to their parent scope at the edges.
class ShellChrome extends ConsumerStatefulWidget {
  const ShellChrome({
    super.key,
    required this.router,
    required this.child,
    this.clockOverride,
  });

  final GoRouter router;
  final Widget child;

  /// Freezes the clock and ambient loops; used by deterministic tests.
  final DateTime? clockOverride;

  @override
  ConsumerState<ShellChrome> createState() => _ShellChromeState();
}

class _ShellChromeState extends ConsumerState<ShellChrome> {
  final ShellTelemetry _telemetry = ShellTelemetry();
  final FocusNode _menuButtonFocusNode = FocusNode(debugLabel: 'menuButton');
  bool _menuOpen = false;
  bool _menuMounted = false;
  bool _routeCheckScheduled = false;
  late String _path;

  @override
  void initState() {
    super.initState();
    _path = widget.router.routerDelegate.currentConfiguration.uri.path;
    _telemetry.addListener(_onTelemetry);
    widget.router.routerDelegate.addListener(_onRouteChanged);
  }

  @override
  void dispose() {
    widget.router.routerDelegate.removeListener(_onRouteChanged);
    _telemetry
      ..removeListener(_onTelemetry)
      ..dispose();
    _menuButtonFocusNode.dispose();
    super.dispose();
  }

  void _onTelemetry() {
    if (mounted) setState(() {});
  }

  /// The router reports its initial route during the first build, so the
  /// path is always reconciled after the frame.
  void _onRouteChanged() {
    if (_routeCheckScheduled || !mounted) return;
    _routeCheckScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _routeCheckScheduled = false;
      if (!mounted) return;
      final next = widget.router.routerDelegate.currentConfiguration.uri.path;
      if (next != _path) setState(() => _path = next);
    });
  }

  void _openMenu() {
    setState(() {
      _menuMounted = true;
      _menuOpen = true;
    });
  }

  void _closeMenu() {
    if (!_menuOpen) return;
    setState(() => _menuOpen = false);
  }

  /// Called once the overlay's exit animation has finished, so focus returns
  /// to the menu button only after it is focusable again.
  void _handleMenuClosed() {
    setState(() => _menuMounted = false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _menuButtonFocusNode.canRequestFocus) {
        _menuButtonFocusNode.requestFocus();
      }
    });
  }

  void _selectLocale(Locale locale) {
    ref.read(localeControllerProvider.notifier).setLocale(locale);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = PortfolioColors.of(context);
    final locale = ref.watch(localeControllerProvider);
    final snapshot = _telemetry.snapshot;
    final logicalPath = logicalPathFrom(
      _path,
      basePath: basePathForRouter(widget.router),
    );
    final isWork = logicalPath.startsWith('/work');

    void goToFragment(String fragment) {
      ref.read(fragmentScrollProvider.notifier).requestScroll(fragment);
      widget.router.goApp('/#$fragment');
    }

    final headerDestinations = <NavDestination>[
      NavDestination(
        label: l10n.navWork,
        isActive: isWork || snapshot.section == 'work',
        onTap: () => goToFragment('work'),
      ),
      NavDestination(
        label: l10n.navServices,
        isActive: snapshot.section == 'services',
        onTap: () => goToFragment('services'),
      ),
      NavDestination(
        label: l10n.navAbout,
        isActive: snapshot.section == 'about',
        onTap: () => goToFragment('about'),
      ),
      NavDestination(
        label: l10n.navContact,
        isActive: snapshot.section == 'contact',
        onTap: () => goToFragment('contact'),
      ),
    ];

    final compactDestinations = <NavDestination>[
      NavDestination(
        label: l10n.navAllProjects,
        isActive: isWork,
        onTap: () => widget.router.pushApp('/work'),
      ),
      NavDestination(
        label: l10n.navWork,
        isActive: snapshot.section == 'work',
        onTap: () => goToFragment('work'),
      ),
      NavDestination(
        label: l10n.navServices,
        isActive: snapshot.section == 'services',
        onTap: () => goToFragment('services'),
      ),
      NavDestination(
        label: l10n.navAbout,
        isActive: snapshot.section == 'about',
        onTap: () => goToFragment('about'),
      ),
      NavDestination(
        label: l10n.navExpertise,
        isActive: snapshot.section == 'expertise',
        onTap: () => goToFragment('expertise'),
      ),
      NavDestination(
        label: l10n.navProcess,
        isActive: snapshot.section == 'process',
        onTap: () => goToFragment('process'),
      ),
      NavDestination(
        label: l10n.navContact,
        isActive: snapshot.section == 'contact',
        onTap: () => goToFragment('contact'),
      ),
    ];

    return ShellScope(
      telemetry: _telemetry,
      child: ClockOverrideScope(
        now: widget.clockOverride,
        child: AmbientMotionScope(
          enabled: widget.clockOverride == null,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ExcludeFocus(
                excluding: _menuMounted,
                child: ExcludeSemantics(
                  excluding: _menuMounted,
                  child: widget.child,
                ),
              ),
              // When the bar condenses, dim the strip of page visible above
              // and around the floating capsule so bright screenshots do not
              // cut across the top edge of the viewport.
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height:
                    LayoutTokens.headerHeight +
                    Spacing.lg +
                    MediaQuery.paddingOf(context).top,
                child: IgnorePointer(
                  child: AnimatedOpacity(
                    opacity: snapshot.isScrolled ? 1 : 0,
                    duration: motionReduced(context)
                        ? Duration.zero
                        : MotionTokens.base,
                    curve: MotionTokens.easeOut,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: <Color>[
                            colors.nightDeep,
                            colors.nightDeep,
                            colors.nightDeep.withValues(alpha: 0),
                          ],
                          stops: const <double>[0, 0.42, 1],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: ExcludeFocus(
                  excluding: _menuMounted,
                  child: ExcludeSemantics(
                    excluding: _menuMounted,
                    child: SiteHeader(
                      isScrolled: snapshot.isScrolled,
                      scrollProgress: snapshot.progress,
                      destinations: headerDestinations,
                      currentLocale: locale,
                      onSelectLocale: _selectLocale,
                      onStartProject: () => goToFragment('contact'),
                      onLogoTap: () {
                        if (logicalPath == '/' &&
                            _telemetry.snapshot.offset > 0) {
                          _telemetry.scrollToTop();
                        } else if (logicalPath != '/') {
                          widget.router.goApp('/');
                        }
                      },
                      onOpenMenu: _menuOpen ? _closeMenu : _openMenu,
                      isMenuOpen: _menuOpen,
                      menuButtonFocusNode: _menuButtonFocusNode,
                      clockOverride: widget.clockOverride,
                    ),
                  ),
                ),
              ),
              if (_menuMounted)
                CompactNavOverlay(
                  open: _menuOpen,
                  destinations: compactDestinations,
                  currentLocale: locale,
                  onSelectLocale: _selectLocale,
                  onStartProject: () => goToFragment('contact'),
                  onLogoTap: () => widget.router.goApp('/'),
                  onClose: _closeMenu,
                  onClosed: _handleMenuClosed,
                  clockOverride: widget.clockOverride,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
