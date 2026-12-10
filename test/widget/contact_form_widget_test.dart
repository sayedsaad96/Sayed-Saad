import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/config/site_config.dart';
import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/design/theme.dart';
import 'package:sayed_saad_portfolio/core/localization/locale_controller.dart';
import 'package:sayed_saad_portfolio/core/localization/portfolio_localization_delegates.dart';
import 'package:sayed_saad_portfolio/features/contact/data/contact_repository.dart';
import 'package:sayed_saad_portfolio/features/contact/domain/contact_models.dart';
import 'package:sayed_saad_portfolio/features/contact/widgets/contact_section.dart';

class _WidgetFakeContactRepo implements ContactRepository {
  _WidgetFakeContactRepo({this.shouldFail = false});

  bool shouldFail;
  int calls = 0;

  @override
  Future<void> submit({
    required Uri endpoint,
    required ContactInquiry inquiry,
  }) async {
    calls++;
    if (shouldFail) {
      throw const ContactSubmissionException('Gateway error', statusCode: 502);
    }
  }
}

Widget _wrapContactHost({
  required SiteConfig config,
  required ContactRepository repo,
}) {
  return ProviderScope(
    overrides: [
      siteConfigProvider.overrideWithValue(config),
      contactRepositoryProvider.overrideWithValue(repo),
    ],
    child: MaterialApp(
      locale: enLocale,
      supportedLocales: supportedPortfolioLocales,
      localizationsDelegates: portfolioLocalizationsDelegates,
      theme: buildPortfolioTheme(enLocale),
      home: const Scaffold(
        body: SingleChildScrollView(
          // The app shell always provides this scope. The contact stage has
          // an ambient aurora loop, so it must be off for a settle to finish.
          child: AmbientMotionScope(enabled: false, child: ContactSection()),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('Contact form shows disabled notice when endpoint is empty', (
    WidgetTester tester,
  ) async {
    final repo = _WidgetFakeContactRepo();
    await tester.pumpWidget(
      _wrapContactHost(config: SiteConfig.fromRaw(), repo: repo),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('online inquiry form is disabled'),
      findsOneWidget,
    );
    expect(find.textContaining('sayedsaad.dev@gmail.com'), findsWidgets);
    expect(find.textContaining('+201114475758'), findsWidgets);
    expect(find.text('WhatsApp'), findsWidgets);

    await tester.ensureVisible(find.text('Send inquiry'));
    await tester.tap(find.text('Send inquiry'));
    await tester.pump();
    expect(repo.calls, 0);
  });

  testWidgets(
    'Enabled contact form validates, shows error/retry, and succeeds on 2xx',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final repo = _WidgetFakeContactRepo(shouldFail: true);
      await tester.pumpWidget(
        _wrapContactHost(
          config: SiteConfig.fromRaw(
            contactEndpointUrl: 'https://form.example/submit',
          ),
          repo: repo,
        ),
      );
      await tester.pumpAndSettle();

      // Trigger submit validation on empty fields
      await tester.ensureVisible(find.text('Send inquiry'));
      await tester.ensureVisible(find.text('Send inquiry'));
      await tester.tap(find.text('Send inquiry'));
      await tester.pump();
      expect(find.text('Please enter your name.'), findsOneWidget);
      expect(find.text('Please enter your email address.'), findsOneWidget);
      expect(
        find.text('Please describe your project briefly.'),
        findsOneWidget,
      );
      expect(repo.calls, 0);

      // Fill valid inputs and observe error state first
      final fields = find.byType(TextField);
      // Field 0 is visually hidden honeypot; visible fields are 1, 2, 3
      await tester.enterText(fields.at(1), 'Nadia Mansour');
      await tester.enterText(fields.at(2), 'nadia@company.com');
      await tester.enterText(
        fields.at(3),
        'Need a bilingual Flutter app with local SQLite storage.',
      );

      await tester.ensureVisible(find.text('Send inquiry'));
      await tester.tap(find.text('Send inquiry'));
      await tester.pumpAndSettle();
      expect(repo.calls, 1);
      expect(find.text('Could not send inquiry'), findsOneWidget);
      // The failure banner offers prefilled direct email and WhatsApp
      // fallbacks so the visitor's brief can still reach the owner.
      expect(find.text('Send by email instead'), findsOneWidget);
      expect(find.text('Send via WhatsApp instead'), findsOneWidget);

      // Retry when repository recovers
      repo.shouldFail = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(repo.calls, 2);
      expect(find.text('Inquiry sent'), findsOneWidget);
    },
  );
}
