import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/app/router/app_base_path.dart';
import 'package:sayed_saad_portfolio/core/analytics/analytics.dart';
import 'package:sayed_saad_portfolio/core/config/site_config.dart';
import 'package:sayed_saad_portfolio/core/design/motion/motion_scope.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/l10n/app_localizations.dart';
import 'package:sayed_saad_portfolio/core/localization/locale_controller.dart';
import 'package:sayed_saad_portfolio/core/web/browser_location.dart';
import 'package:sayed_saad_portfolio/core/web/document_meta.dart';
import 'package:sayed_saad_portfolio/features/home/home_page.dart';
import 'package:sayed_saad_portfolio/features/not_found/not_found_page.dart';
import 'package:sayed_saad_portfolio/features/work/data/projects.dart';
import 'package:sayed_saad_portfolio/features/work/project_page.dart';
import 'package:sayed_saad_portfolio/features/work/work_index_page.dart';

/// Clock overrides registered per router, so a router built with a
/// `clockOverride` keeps deterministic time for whoever mounts it.
final Expando<DateTime> _clockOverrides = Expando<DateTime>(
  'portfolioClockOverride',
);

/// Returns the override [createPortfolioRouter] registered for [router].
DateTime? clockOverrideFor(GoRouter router) => _clockOverrides[router];

/// Returns the initial router location for a browser address, including the
/// fragment so `/#contact` and `/work/talia-quran` survive a cold load.
///
/// Under a subpath deployment (GitHub Pages) the browser path carries the
/// served base prefix, which the routes know nothing about, so it is
/// stripped here; Flutter's web history applies the `<base href>` prefix
/// to browser URLs again on navigation.
String initialLocationFrom(Uri uri, {String? basePath}) {
  final logical = logicalPathFrom(uri.path, basePath: basePath);
  return uri.fragment.isEmpty ? logical : '$logical#${uri.fragment}';
}

/// Builds the application `GoRouter` with support for fragment deep links,
/// project case studies, and bilingual 404 fallback.
///
/// Every route is a [CustomTransitionPage], so only page content animates
/// between routes; the persistent header lives above the navigator.
GoRouter createPortfolioRouter({
  String? initialLocation,
  DateTime? clockOverride,
  String? basePath,
}) {
  GoRouter.optionURLReflectsImperativeAPIs = true;
  // Routes stay logical (unprefixed). The served base path (empty at the
  // domain root, `/Sayed-Saad` on GitHub Pages) is stripped from the
  // browser address for the initial location, and Flutter's web history
  // re-applies the `<base href>` prefix to browser URLs on navigation.
  final effectiveBasePath = normalizeAppBasePath(basePath ?? portfolioBasePath);
  final router = GoRouter(
    initialLocation:
        initialLocation ??
        (kIsWeb
            ? initialLocationFrom(readBrowserUri(), basePath: effectiveBasePath)
            : '/'),
    // Flutter web's default route name is the platform's path and query with
    // any `#fragment` deliberately removed. On web the address bar is the
    // source of truth for the initial location, so use the value built above
    // (which keeps the fragment) instead of the platform default.
    overridePlatformDefaultLocation: kIsWeb,
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        pageBuilder: (context, state) => _stagePage(
          key: state.pageKey,
          child: _RouteMetaSync(
            routePath: '/',
            builder: (context) => HomePage(initialFragment: state.uri.fragment),
          ),
        ),
      ),
      GoRoute(
        path: '/work',
        pageBuilder: (context, state) => _stagePage(
          key: state.pageKey,
          child: _RouteMetaSync(
            routePath: '/work',
            builder: (context) => const WorkIndexPage(),
          ),
        ),
      ),
      GoRoute(
        path: '/work/:slug',
        pageBuilder: (context, state) {
          final slug = state.pathParameters['slug'] ?? '';
          return _stagePage(
            key: state.pageKey,
            child: _RouteMetaSync(
              routePath: '/work/$slug',
              slug: slug,
              builder: (context) => ProjectPage(slug: slug),
            ),
          );
        },
      ),
    ],
    errorBuilder: (context, state) {
      return _RouteMetaSync(
        routePath: state.uri.path,
        noIndex: true,
        builder: (context) => const NotFoundPage(),
      );
    },
  );
  _clockOverrides[router] = clockOverride;
  registerRouterBasePath(router, effectiveBasePath);
  return router;
}

/// Route transition: the incoming page fades in while rising a short
/// distance. Instant under reduced motion.
Page<dynamic> _stagePage({required LocalKey key, required Widget child}) {
  return CustomTransitionPage<dynamic>(
    key: key,
    child: child,
    transitionDuration: MotionTokens.page,
    reverseTransitionDuration: MotionTokens.exit,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return _StageTransition(animation: animation, child: child);
    },
  );
}

/// Owns its curved animations for the life of the route, so the transition
/// builder never leaks listeners while it is rebuilt every frame.
class _StageTransition extends StatefulWidget {
  const _StageTransition({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  State<_StageTransition> createState() => _StageTransitionState();
}

class _StageTransitionState extends State<_StageTransition> {
  late final CurvedAnimation _fade = CurvedAnimation(
    parent: widget.animation,
    curve: const Interval(0, 0.72, curve: Curves.easeOut),
  );
  late final CurvedAnimation _rise = CurvedAnimation(
    parent: widget.animation,
    curve: MotionTokens.decelerate,
  );
  late final Animation<Offset> _offset = Tween<Offset>(
    begin: const Offset(0, 0.025),
    end: Offset.zero,
  ).animate(_rise);
  late final Animation<double> _scale = Tween<double>(
    begin: 0.99,
    end: 1.0,
  ).animate(_rise);

  @override
  void dispose() {
    _fade.dispose();
    _rise.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (motionReduced(context)) return widget.child;
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _offset,
        child: ScaleTransition(
          scale: _scale,
          alignment: Alignment.topCenter,
          child: widget.child,
        ),
      ),
    );
  }
}

class _RouteMetaSync extends ConsumerStatefulWidget {
  const _RouteMetaSync({
    required this.routePath,
    required this.builder,
    this.slug,
    this.noIndex = false,
  });

  final String routePath;
  final WidgetBuilder builder;
  final String? slug;
  final bool noIndex;

  @override
  ConsumerState<_RouteMetaSync> createState() => _RouteMetaSyncState();
}

class _RouteMetaSyncState extends ConsumerState<_RouteMetaSync> {
  /// One view event per route, locale, and indexability state. Returning to a
  /// page after a push tracks a fresh view.
  String? _lastTrackedKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(localeControllerProvider);
    final config = ref.watch(siteConfigProvider);
    final isRtl = locale.languageCode == 'ar';

    final project = widget.slug == null
        ? null
        : findProjectBySlug(widget.slug!);
    final (title, description, effectiveNoIndex) = switch (widget.routePath) {
      '/' => (l10n.metaHomeTitle, l10n.metaHomeDescription, false),
      '/work' => (l10n.metaWorkTitle, l10n.metaWorkDescription, false),
      _ when widget.noIndex => (
        l10n.metaNotFoundTitle,
        l10n.notFoundBody,
        true,
      ),
      _ when widget.slug != null && project != null => (
        '${project.title.of(context)} — ${l10n.metaCaseStudySuffix}',
        project.tagline.of(context),
        false,
      ),
      _ => (l10n.metaNotFoundTitle, l10n.notFoundBody, true),
    };

    final isCurrent = ModalRoute.of(context)?.isCurrent ?? true;
    final trackKey =
        '${widget.routePath}|${locale.languageCode}|$effectiveNoIndex';
    if (!isCurrent) {
      _lastTrackedKey = null;
    } else if (_lastTrackedKey != trackKey) {
      _lastTrackedKey = trackKey;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
        syncDocumentMeta(
          title: title,
          description: description,
          localeCode: locale.languageCode,
          isRtl: isRtl,
          canonicalUrl: effectiveNoIndex
              ? null
              : config.canonicalUriForPath(widget.routePath)?.toString(),
          noIndex: effectiveNoIndex,
        );
        ref
            .read(analyticsProvider)
            .track(
              effectiveNoIndex ? 'page_not_found' : 'page_view',
              path: widget.routePath,
              locale: locale.languageCode,
            );
      });
    }

    return widget.builder(context);
  }
}
