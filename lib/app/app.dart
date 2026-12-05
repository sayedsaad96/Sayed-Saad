import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/app/router/app_router.dart';
import 'package:sayed_saad_portfolio/core/design/theme.dart';
import 'package:sayed_saad_portfolio/core/l10n/app_localizations.dart';
import 'package:sayed_saad_portfolio/core/localization/locale_controller.dart';
import 'package:sayed_saad_portfolio/core/localization/portfolio_localization_delegates.dart';
import 'package:sayed_saad_portfolio/core/widgets/shell_chrome.dart';

class SayedPortfolioApp extends ConsumerStatefulWidget {
  const SayedPortfolioApp({super.key, this.router, this.clockOverride});

  final GoRouter? router;
  final DateTime? clockOverride;

  @override
  ConsumerState<SayedPortfolioApp> createState() => _SayedPortfolioAppState();
}

class _SayedPortfolioAppState extends ConsumerState<SayedPortfolioApp> {
  GoRouter? _ownedRouter;

  GoRouter get _router {
    return widget.router ??
        (_ownedRouter ??= createPortfolioRouter(
          clockOverride: widget.clockOverride,
        ));
  }

  @override
  void dispose() {
    _ownedRouter?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeControllerProvider);
    final router = _router;

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).siteBrandName,
      theme: buildPortfolioTheme(locale),
      locale: locale,
      supportedLocales: supportedPortfolioLocales,
      localizationsDelegates: portfolioLocalizationsDelegates,
      routerConfig: router,
      builder: (context, child) => ShellChrome(
        router: router,
        clockOverride: widget.clockOverride ?? clockOverrideFor(router),
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
