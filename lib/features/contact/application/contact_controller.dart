import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sayed_saad_portfolio/core/analytics/analytics.dart';
import 'package:sayed_saad_portfolio/core/config/site_config.dart';
import 'package:sayed_saad_portfolio/features/contact/data/contact_repository.dart';
import 'package:sayed_saad_portfolio/features/contact/domain/contact_models.dart';
import 'package:sayed_saad_portfolio/features/content/domain/content_models.dart';

class ContactDraftNotifier extends Notifier<InquiryProjectType> {
  @override
  InquiryProjectType build() => InquiryProjectType.mobile;

  void selectProjectType(InquiryProjectType type) {
    state = type;
  }
}

final contactDraftProvider =
    NotifierProvider<ContactDraftNotifier, InquiryProjectType>(
      ContactDraftNotifier.new,
    );

abstract final class ContactValidator {
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static ContactValidationError? validateName(String value) {
    if (value.trim().isEmpty) {
      return ContactValidationError.nameRequired;
    }
    return null;
  }

  static ContactValidationError? validateEmail(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return ContactValidationError.emailRequired;
    }
    if (!_emailPattern.hasMatch(trimmed)) {
      return ContactValidationError.emailInvalid;
    }
    return null;
  }

  static ContactValidationError? validateMessage(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return ContactValidationError.messageRequired;
    }
    if (trimmed.length < 20) {
      return ContactValidationError.messageTooShort;
    }
    return null;
  }
}

class ContactController extends Notifier<ContactFormState> {
  @override
  ContactFormState build() => const ContactFormState();

  void validateNameField(String value) {
    final error = ContactValidator.validateName(value);
    state = state.copyWith(nameError: error, clearNameError: error == null);
  }

  void validateEmailField(String value) {
    final error = ContactValidator.validateEmail(value);
    state = state.copyWith(emailError: error, clearEmailError: error == null);
  }

  void validateMessageField(String value) {
    final error = ContactValidator.validateMessage(value);
    state = state.copyWith(
      messageError: error,
      clearMessageError: error == null,
    );
  }

  Future<void> submit({
    required String name,
    required String email,
    required InquiryProjectType projectType,
    required String message,
    required String localeCode,
    String honeypot = '',
  }) async {
    if (state.status == ContactSubmissionStatus.submitting) return;

    if (honeypot.trim().isNotEmpty) {
      ref
          .read(analyticsProvider)
          .track(
            'contact_submit',
            path: '/',
            locale: localeCode,
            properties: <String, Object?>{'status': 'spam_blocked'},
          );
      state = state.copyWith(honeypotTriggered: true);
      return;
    }

    final config = ref.read(siteConfigProvider);
    final endpoint = config.contactEndpointUrl;
    if (endpoint == null) {
      return;
    }

    final nameErr = ContactValidator.validateName(name);
    final emailErr = ContactValidator.validateEmail(email);
    final messageErr = ContactValidator.validateMessage(message);

    if (nameErr != null || emailErr != null || messageErr != null) {
      state = ContactFormState(
        status: ContactSubmissionStatus.idle,
        nameError: nameErr,
        emailError: emailErr,
        messageError: messageErr,
      );
      return;
    }

    state = const ContactFormState(status: ContactSubmissionStatus.submitting);

    try {
      await ref
          .read(contactRepositoryProvider)
          .submit(
            endpoint: endpoint,
            inquiry: ContactInquiry(
              name: name,
              email: email,
              projectType: projectType,
              message: message,
              locale: localeCode,
            ),
          );
      ref
          .read(analyticsProvider)
          .track(
            'contact_submit',
            path: '/',
            locale: localeCode,
            properties: <String, Object?>{
              'status': 'success',
              'projectType': projectType.name,
            },
          );
      state = const ContactFormState(status: ContactSubmissionStatus.success);
    } catch (_) {
      ref
          .read(analyticsProvider)
          .track(
            'contact_submit',
            path: '/',
            locale: localeCode,
            properties: <String, Object?>{
              'status': 'error',
              'projectType': projectType.name,
            },
          );
      state = const ContactFormState(status: ContactSubmissionStatus.error);
    }
  }

  void reset() {
    state = const ContactFormState();
  }
}

final contactControllerProvider =
    NotifierProvider<ContactController, ContactFormState>(
      ContactController.new,
    );
