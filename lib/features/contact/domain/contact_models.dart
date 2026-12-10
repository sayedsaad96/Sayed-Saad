import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/features/content/domain/content_models.dart';

enum ContactSubmissionStatus { idle, submitting, success, error }

enum ContactValidationError {
  nameRequired,
  emailRequired,
  emailInvalid,
  messageRequired,
  messageTooShort,
}

@immutable
class ContactInquiry {
  const ContactInquiry({
    required this.name,
    required this.email,
    required this.projectType,
    required this.message,
    required this.locale,
  });

  final String name;
  final String email;
  final InquiryProjectType projectType;
  final String message;
  final String locale;

  Map<String, String> toJson() {
    return <String, String>{
      'name': name.trim(),
      'email': email.trim(),
      'projectType': projectType.name,
      'message': message.trim(),
      'locale': locale,
    };
  }
}

String _inquirySummaryBody({
  required String name,
  required String email,
  required String projectTypeLabel,
  required String message,
}) {
  return '''
Name: ${name.trim()}
Email: ${email.trim()}
Project type: $projectTypeLabel

${message.trim()}''';
}

/// Builds a `mailto:` draft addressed to the site owner that carries the
/// same inquiry the HTTP relay would have sent. This is the fallback for
/// visitors whose submission failed (for example while the relay address
/// still awaits activation), so their brief is never lost.
Uri inquiryMailtoUri({
  required String recipientEmail,
  required String name,
  required String email,
  required String projectTypeLabel,
  required String message,
}) {
  final subject = 'Project inquiry ($projectTypeLabel) — ${name.trim()}';
  final body = _inquirySummaryBody(
    name: name,
    email: email,
    projectTypeLabel: projectTypeLabel,
    message: message,
  );
  // encodeComponent (not queryParameters) so spaces and newlines become
  // %20/%0A, which every mail client decodes inside a mailto draft.
  return Uri.parse(
    'mailto:${recipientEmail.trim()}'
    '?subject=${Uri.encodeComponent(subject)}'
    '&body=${Uri.encodeComponent(body)}',
  );
}

/// Builds a `https://wa.me/` chat link prefilled with the visitor's inquiry.
Uri inquiryWhatsappUri({
  required String whatsappNumber,
  required String name,
  required String email,
  required String projectTypeLabel,
  required String message,
}) {
  final body = _inquirySummaryBody(
    name: name,
    email: email,
    projectTypeLabel: projectTypeLabel,
    message: message,
  );
  final text = 'Project inquiry ($projectTypeLabel) — ${name.trim()}\n\n$body';
  return Uri.parse(
    'https://wa.me/${whatsappNumber.trim()}?text=${Uri.encodeComponent(text)}',
  );
}

@immutable
class ContactFormState {
  const ContactFormState({
    this.status = ContactSubmissionStatus.idle,
    this.nameError,
    this.emailError,
    this.messageError,
    this.honeypotTriggered = false,
  });

  final ContactSubmissionStatus status;
  final ContactValidationError? nameError;
  final ContactValidationError? emailError;
  final ContactValidationError? messageError;
  final bool honeypotTriggered;

  ContactFormState copyWith({
    ContactSubmissionStatus? status,
    ContactValidationError? nameError,
    bool clearNameError = false,
    ContactValidationError? emailError,
    bool clearEmailError = false,
    ContactValidationError? messageError,
    bool clearMessageError = false,
    bool? honeypotTriggered,
  }) {
    return ContactFormState(
      status: status ?? this.status,
      nameError: clearNameError ? null : (nameError ?? this.nameError),
      emailError: clearEmailError ? null : (emailError ?? this.emailError),
      messageError: clearMessageError
          ? null
          : (messageError ?? this.messageError),
      honeypotTriggered: honeypotTriggered ?? this.honeypotTriggered,
    );
  }
}
