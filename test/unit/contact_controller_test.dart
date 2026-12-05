import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sayed_saad_portfolio/core/config/site_config.dart';
import 'package:sayed_saad_portfolio/features/contact/application/contact_controller.dart';
import 'package:sayed_saad_portfolio/features/contact/data/contact_repository.dart';
import 'package:sayed_saad_portfolio/features/contact/domain/contact_models.dart';
import 'package:sayed_saad_portfolio/features/content/domain/content_models.dart';

class _FakeContactRepository implements ContactRepository {
  bool shouldFail = false;
  final List<ContactInquiry> sent = <ContactInquiry>[];
  Uri? lastEndpoint;

  @override
  Future<void> submit({
    required Uri endpoint,
    required ContactInquiry inquiry,
  }) async {
    lastEndpoint = endpoint;
    if (shouldFail) {
      throw const ContactSubmissionException('Server error', statusCode: 500);
    }
    sent.add(inquiry);
  }
}

void main() {
  test(
    'Field validation returns expected error codes and accepts valid input',
    () {
      expect(
        ContactValidator.validateName('   '),
        ContactValidationError.nameRequired,
      );
      expect(ContactValidator.validateName('Nadia'), isNull);

      expect(
        ContactValidator.validateEmail(''),
        ContactValidationError.emailRequired,
      );
      expect(
        ContactValidator.validateEmail('bad@email'),
        ContactValidationError.emailInvalid,
      );
      expect(ContactValidator.validateEmail('nadia@company.com'), isNull);

      expect(
        ContactValidator.validateMessage(''),
        ContactValidationError.messageRequired,
      );
      expect(
        ContactValidator.validateMessage('Too short'),
        ContactValidationError.messageTooShort,
      );
      expect(
        ContactValidator.validateMessage(
          'Looking to build an offline-first Flutter app.',
        ),
        isNull,
      );
    },
  );

  test(
    'Submitting with unset endpoint or filled honeypot never hits repository',
    () async {
      final repo = _FakeContactRepository();
      final disabledContainer = ProviderContainer(
        overrides: [
          siteConfigProvider.overrideWithValue(SiteConfig.fromRaw()),
          contactRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(disabledContainer.dispose);

      await disabledContainer
          .read(contactControllerProvider.notifier)
          .submit(
            name: 'Nadia',
            email: 'nadia@example.com',
            projectType: InquiryProjectType.mobile,
            message: 'Need a mobile app built in Flutter.',
            localeCode: 'en',
          );
      expect(repo.sent, isEmpty);
      expect(
        disabledContainer.read(contactControllerProvider).status,
        ContactSubmissionStatus.idle,
      );

      final botContainer = ProviderContainer(
        overrides: [
          siteConfigProvider.overrideWithValue(
            SiteConfig.fromRaw(
              contactEndpointUrl: 'https://form.example/submit',
            ),
          ),
          contactRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(botContainer.dispose);

      await botContainer
          .read(contactControllerProvider.notifier)
          .submit(
            name: 'Bot',
            email: 'bot@example.com',
            projectType: InquiryProjectType.web,
            message: 'Automated spam payload that is long enough.',
            localeCode: 'en',
            honeypot: 'https://spam.example',
          );
      expect(repo.sent, isEmpty);
      expect(
        botContainer.read(contactControllerProvider).honeypotTriggered,
        isTrue,
      );
    },
  );

  test(
    'Controller transitions to success on 2xx and error on failure then resets',
    () async {
      final repo = _FakeContactRepository();
      final container = ProviderContainer(
        overrides: [
          siteConfigProvider.overrideWithValue(
            SiteConfig.fromRaw(
              contactEndpointUrl: 'https://form.example/submit',
            ),
          ),
          contactRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(contactControllerProvider.notifier)
          .submit(
            name: 'Nadia Mansour',
            email: 'nadia@company.com',
            projectType: InquiryProjectType.business,
            message: 'We need a bilingual Arabic and English retail sales app.',
            localeCode: 'ar',
          );

      expect(
        container.read(contactControllerProvider).status,
        ContactSubmissionStatus.success,
      );
      expect(repo.lastEndpoint.toString(), 'https://form.example/submit');
      expect(repo.sent.single.toJson(), <String, String>{
        'name': 'Nadia Mansour',
        'email': 'nadia@company.com',
        'projectType': 'business',
        'message': 'We need a bilingual Arabic and English retail sales app.',
        'locale': 'ar',
      });

      repo.shouldFail = true;
      await container
          .read(contactControllerProvider.notifier)
          .submit(
            name: 'Nadia Mansour',
            email: 'nadia@company.com',
            projectType: InquiryProjectType.business,
            message: 'Retrying after transient failure with valid length.',
            localeCode: 'en',
          );
      expect(
        container.read(contactControllerProvider).status,
        ContactSubmissionStatus.error,
      );

      container.read(contactControllerProvider.notifier).reset();
      expect(
        container.read(contactControllerProvider).status,
        ContactSubmissionStatus.idle,
      );
    },
  );
}
