import 'package:web/web.dart' as web;

void syncDocumentMeta({
  required String title,
  required String description,
  required String localeCode,
  required bool isRtl,
  String? canonicalUrl,
  bool noIndex = false,
}) {
  final doc = web.document;
  doc.title = title;

  final html = doc.documentElement;
  if (html != null) {
    html.setAttribute('lang', localeCode);
    html.setAttribute('dir', isRtl ? 'rtl' : 'ltr');
  }

  _setMetaByName(doc, 'description', description);
  _setMetaByProperty(doc, 'og:title', title);
  _setMetaByProperty(doc, 'og:description', description);
  _setMetaByName(doc, 'twitter:title', title);
  _setMetaByName(doc, 'twitter:description', description);

  if (noIndex) {
    _setMetaByName(doc, 'robots', 'noindex, nofollow');
  } else {
    doc.querySelector('meta[name="robots"]')?.remove();
  }

  if (canonicalUrl != null && canonicalUrl.isNotEmpty) {
    _setCanonicalLink(doc, canonicalUrl);
    _setMetaByProperty(doc, 'og:url', canonicalUrl);
  } else {
    doc.querySelector('link[rel="canonical"]')?.remove();
    doc.querySelector('meta[property="og:url"]')?.remove();
  }
}

String? readBrowserLanguageCode() {
  try {
    final language = web.window.navigator.language;
    if (language.isEmpty) return null;
    return language.split(RegExp('[-_]')).first.toLowerCase();
  } catch (_) {
    return null;
  }
}

void _setMetaByName(web.Document doc, String name, String content) {
  final existing = doc.querySelector('meta[name="$name"]');
  final meta =
      (existing as web.HTMLMetaElement?) ??
      (doc.createElement('meta') as web.HTMLMetaElement
        ..setAttribute('name', name));
  meta.content = content;
  if (existing == null) {
    doc.head?.append(meta);
  }
}

void _setMetaByProperty(web.Document doc, String property, String content) {
  final existing = doc.querySelector('meta[property="$property"]');
  final meta =
      (existing as web.HTMLMetaElement?) ??
      (doc.createElement('meta') as web.HTMLMetaElement
        ..setAttribute('property', property));
  meta.content = content;
  if (existing == null) {
    doc.head?.append(meta);
  }
}

void _setCanonicalLink(web.Document doc, String href) {
  final existing = doc.querySelector('link[rel="canonical"]');
  final link =
      (existing as web.HTMLLinkElement?) ??
      (doc.createElement('link') as web.HTMLLinkElement..rel = 'canonical');
  link.href = href;
  if (existing == null) {
    doc.head?.append(link);
  }
}
