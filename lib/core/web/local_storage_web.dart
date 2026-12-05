import 'package:web/web.dart' as web;

import 'package:sayed_saad_portfolio/core/web/local_storage.dart';

class _BrowserLocalStore implements KeyValueStore {
  @override
  String? read(String key) {
    try {
      return web.window.localStorage.getItem(key);
    } catch (_) {
      return null;
    }
  }

  @override
  void write(String key, String value) {
    try {
      web.window.localStorage.setItem(key, value);
    } catch (_) {
      // Ignore storage quota or private-mode restrictions.
    }
  }
}

KeyValueStore createPlatformLocalStore() => _BrowserLocalStore();
