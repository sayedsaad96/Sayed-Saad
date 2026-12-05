import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'package:sayed_saad_portfolio/features/contact/domain/contact_models.dart';

class ContactSubmissionException implements Exception {
  const ContactSubmissionException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'ContactSubmissionException($statusCode): $message';
}

abstract interface class ContactRepository {
  Future<void> submit({required Uri endpoint, required ContactInquiry inquiry});
}

class HttpContactRepository implements ContactRepository {
  HttpContactRepository({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  @override
  Future<void> submit({
    required Uri endpoint,
    required ContactInquiry inquiry,
  }) async {
    final response = await _client
        .post(
          endpoint,
          headers: const <String, String>{
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode(_payloadFor(inquiry)),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ContactSubmissionException(
        'Endpoint returned status ${response.statusCode}',
        statusCode: response.statusCode,
      );
    }

    _ensureAccepted(response);
  }

  /// FormSubmit reads the underscore-prefixed metadata keys; generic relays
  /// ignore fields they do not recognise. `_replyto` makes the visitor the
  /// recipient of a direct reply, and `_captcha` is unnecessary for AJAX.
  Map<String, String> _payloadFor(ContactInquiry inquiry) {
    return <String, String>{
      ...inquiry.toJson(),
      '_replyto': inquiry.email.trim(),
      '_subject':
          'Project inquiry (${inquiry.projectType.name}) — '
          '${inquiry.name.trim()}',
      '_template': 'table',
      '_captcha': 'false',
    };
  }

  /// FormSubmit answers HTTP 200 with `{"success": false}` when it rejects a
  /// submission, for example before the destination address is activated. A
  /// 2xx alone is therefore not proof of delivery.
  void _ensureAccepted(http.Response response) {
    final body = response.body.trim();
    if (body.isEmpty) return;

    final Object? decoded;
    try {
      decoded = jsonDecode(body);
    } on FormatException {
      return;
    }
    if (decoded is! Map<String, Object?>) return;

    final success = decoded['success'];
    final accepted =
        success == null ||
        success == true ||
        (success is String && success.trim().toLowerCase() == 'true');
    if (accepted) return;

    final message = decoded['message'];
    throw ContactSubmissionException(
      message is String && message.trim().isNotEmpty
          ? message.trim()
          : 'Endpoint rejected the submission',
      statusCode: response.statusCode,
    );
  }
}

final contactRepositoryProvider = Provider<ContactRepository>((ref) {
  return HttpContactRepository();
});
