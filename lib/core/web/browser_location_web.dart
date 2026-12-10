import 'package:web/web.dart' as web;

/// The browser's current address, including query and fragment.
///
/// `Uri.base` can resolve against the document's `<base href>` and drop the
/// fragment, which is exactly the part a section deep link needs.
Uri readBrowserUri() {
  try {
    final href = web.window.location.href;
    if (href.isNotEmpty) return Uri.parse(href);
  } catch (_) {
    // Fall through to the platform value below.
  }
  return Uri.base;
}

/// The address bar's `#fragment`, including the leading `#`, or an empty
/// string.
String readBrowserHash() {
  try {
    return web.window.location.hash;
  } catch (_) {
    return Uri.base.fragment.isEmpty ? '' : '#${Uri.base.fragment}';
  }
}
