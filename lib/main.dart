import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/app/app.dart';
import 'package:sayed_saad_portfolio/core/web/url_strategy.dart';

SemanticsHandle? _webSemanticsHandle;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  configurePathUrlStrategy();
  if (kIsWeb) {
    _webSemanticsHandle ??= SemanticsBinding.instance.ensureSemantics();
  }
  runApp(const ProviderScope(child: SayedPortfolioApp()));
}
