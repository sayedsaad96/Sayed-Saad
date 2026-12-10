import 'dart:ui' as ui;
import 'dart:ui_web' as ui_web;

import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:sayed_saad_portfolio/core/web/browser_location.dart';

/// Path-based URLs for the site, with the browser's `#fragment` kept as part
/// of the current location.
///
/// Flutter's default path strategy drops the fragment when it first tags the
/// browser history entry. That erased cold loads of `/#contact` before the
/// router could read them. Keeping the fragment in the location lets the
/// router parse it as a fragment while leaving normal path navigation
/// unchanged.
void configurePathUrlStrategy() {
  setUrlStrategy(_FragmentPreservingPathUrlStrategy());
}

/// A [PathUrlStrategy] that reads the address bar's fragment into [getPath].
///
/// The fragment is not part of the app's route path; the router receives it as
/// `GoRouterState.uri.fragment` and scrolls the matching section.
class _FragmentPreservingPathUrlStrategy implements UrlStrategy {
  final PathUrlStrategy _delegate = PathUrlStrategy();

  @override
  String getPath() {
    final path = _delegate.getPath();
    final fragment = readBrowserHash();
    if (fragment.isEmpty || fragment == '#' || path.contains('#')) {
      return path;
    }
    return '$path$fragment';
  }

  @override
  Object? getState() => _delegate.getState();

  @override
  String prepareExternalUrl(String internalUrl) =>
      _delegate.prepareExternalUrl(internalUrl);

  @override
  void pushState(Object? state, String title, String url) =>
      _delegate.pushState(state, title, url);

  @override
  void replaceState(Object? state, String title, String url) =>
      _delegate.replaceState(state, title, url);

  @override
  Future<void> go(int count) => _delegate.go(count);

  @override
  ui.VoidCallback addPopStateListener(ui_web.PopStateListener fn) =>
      _delegate.addPopStateListener(fn);
}
