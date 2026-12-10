/// The platform's current address. Native builds have no browser fragment.
Uri readBrowserUri() => Uri.base;

String readBrowserHash() =>
    Uri.base.fragment.isEmpty ? '' : '#${Uri.base.fragment}';
