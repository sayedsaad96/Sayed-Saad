import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Path prefix the app is served under, compiled in with
/// `--dart-define=APP_BASE_PATH=...` (the build tool derives it from
/// `--base-href`). Empty for domain-root deployments (Vercel, local dev);
/// `/Sayed-Saad` for the GitHub Pages project site, which is served from a
/// subpath of the user domain.
final String portfolioBasePath = normalizeAppBasePath(
  const String.fromEnvironment('APP_BASE_PATH'),
);

/// Normalizes a base path to `''` (domain root) or a leading-slash path
/// without a trailing slash, e.g. `/Sayed-Saad`.
String normalizeAppBasePath(String raw) {
  var value = raw.trim();
  if (value.isEmpty || value == '/') return '';
  if (!value.startsWith('/')) value = '/$value';
  while (value.length > 1 && value.endsWith('/')) {
    value = value.substring(0, value.length - 1);
  }
  return value == '/' ? '' : value;
}

/// Strips the served base path from a browser [path], giving the logical
/// in-app path (`/Sayed-Saad/work` becomes `/work`, the bare prefix `/`).
String logicalPathFrom(String path, {String? basePath}) {
  final base = normalizeAppBasePath(basePath ?? portfolioBasePath);
  if (base.isEmpty) return path.isEmpty ? '/' : path;
  if (path == base) return '/';
  if (path.startsWith('$base/')) return path.substring(base.length);
  return path.isEmpty ? '/' : path;
}

final Expando<String> _routerBasePaths = Expando<String>(
  'portfolioRouterBasePath',
);

/// Registers the base path [createPortfolioRouter] built [router] with, so
/// chrome code can map browser paths back to logical in-app paths.
void registerRouterBasePath(GoRouter router, String basePath) {
  _routerBasePaths[router] = normalizeAppBasePath(basePath);
}

/// The base path [router] was created with, or `''` when it was not a
/// portfolio router (e.g. a bare test router).
String basePathForRouter(GoRouter router) => _routerBasePaths[router] ?? '';

/// Base-path-aware navigation for the portfolio router. Locations stay
/// logical (unprefixed); the web history layer applies the `<base href>`
/// prefix to the browser URL itself.
extension PortfolioGoRouterNavigation on GoRouter {
  void goApp(String location) => go(location);

  Future<Object?> pushApp(String location) => push<Object?>(location);
}

/// [BuildContext] counterpart of [PortfolioGoRouterNavigation].
extension PortfolioBuildContextNavigation on BuildContext {
  void goApp(String location) => GoRouter.of(this).goApp(location);

  Future<Object?> pushApp(String location) =>
      GoRouter.of(this).pushApp(location);
}
