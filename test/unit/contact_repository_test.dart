import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:sayed_saad_portfolio/features/contact/data/contact_repository.dart';
import 'package:sayed_saad_portfolio/features/contact/domain/contact_models.dart';
import 'package:sayed_saad_portfolio/features/content/domain/content_models.dart';

ContactInquiry _inquiry() => const ContactInquiry(
  name: '  Nadia Mansour  ',
  email: '  nadia@company.com ',
  projectType: InquiryProjectType.mobile,
  message: '  Need a bilingual Flutter app with local SQLite storage.  ',
  locale: 'en',
);

final Uri _endpoint = Uri.parse('https://formsubmit.co/ajax/test@example.com');

void main() {
  group('HttpContactRepository', () {
    test('POSTs the inquiry JSON with FormSubmit metadata', () async {
      http.Request? captured;
      final repo = HttpContactRepository(
        client: MockClient((request) async {
          captured = request;
          return http.Response(
            jsonEncode(<String, Object?>{'success': 'true'}),
            200,
            headers: const <String, String>{'content-type': 'application/json'},
          );
        }),
      );

      await repo.submit(endpoint: _endpoint, inquiry: _inquiry());

      final request = captured!;
      expect(request.method, 'POST');
      expect(request.url, _endpoint);
      expect(request.headers['Content-Type'], contains('application/json'));

      final payload = jsonDecode(request.body) as Map<String, Object?>;
      expect(payload['name'], 'Nadia Mansour');
      expect(payload['email'], 'nadia@company.com');
      expect(payload['projectType'], 'mobile');
      expect(
        payload['message'],
        'Need a bilingual Flutter app with local SQLite storage.',
      );
      expect(payload['locale'], 'en');
      expect(payload['_replyto'], 'nadia@company.com');
      expect(payload['_subject'], contains('Nadia Mansour'));
      expect(payload['_template'], 'table');
      expect(payload['_captcha'], 'false');
    });

    test('treats HTTP 200 with success "false" as a rejection', () async {
      final repo = HttpContactRepository(
        client: MockClient((request) async {
          return http.Response(
            jsonEncode(<String, Object?>{
              'success': 'false',
              'message':
                  "This form needs Activation. We've sent you an email "
                  "containing an 'Activate Form' link.",
            }),
            200,
            headers: const <String, String>{'content-type': 'application/json'},
          );
        }),
      );

      await expectLater(
        repo.submit(endpoint: _endpoint, inquiry: _inquiry()),
        throwsA(
          isA<ContactSubmissionException>()
              .having((e) => e.statusCode, 'statusCode', 200)
              .having((e) => e.message, 'message', contains('Activation')),
        ),
      );
    });

    test('accepts boolean success and empty 2xx bodies', () async {
      for (final response in <http.Response>[
        http.Response(jsonEncode(<String, Object?>{'success': true}), 200),
        http.Response('', 204),
      ]) {
        final repo = HttpContactRepository(
          client: MockClient((_) async => response),
        );
        await repo.submit(endpoint: _endpoint, inquiry: _inquiry());
      }
    });

    test('throws on non-2xx responses', () async {
      final repo = HttpContactRepository(
        client: MockClient((_) async => http.Response('boom', 500)),
      );

      await expectLater(
        repo.submit(endpoint: _endpoint, inquiry: _inquiry()),
        throwsA(
          isA<ContactSubmissionException>().having(
            (e) => e.statusCode,
            'statusCode',
            500,
          ),
        ),
      );
    });
  });

  group('inquiryMailtoUri', () {
    test('builds a prefilled, fully encoded draft to the owner', () {
      final uri = inquiryMailtoUri(
        recipientEmail: 'sayedsaad.dev@gmail.com',
        name: ' Nadia Mansour ',
        email: 'nadia@company.com',
        projectTypeLabel: 'Mobile app',
        message: 'Need a bilingual Flutter app.\nSecond line.',
      );

      expect(uri.scheme, 'mailto');
      expect(uri.path, 'sayedsaad.dev@gmail.com');
      // No literal spaces/newlines may leak into the URI itself.
      expect(uri.toString(), isNot(contains(' ')));
      expect(uri.toString(), isNot(contains('\n')));

      final params = uri.queryParameters;
      expect(params['subject'], contains('Nadia Mansour'));
      expect(params['subject'], contains('Mobile app'));
      final body = params['body']!;
      expect(body, contains('Name: Nadia Mansour'));
      expect(body, contains('Email: nadia@company.com'));
      expect(body, contains('Project type: Mobile app'));
      expect(body, contains('Need a bilingual Flutter app.'));
      expect(body, contains('Second line.'));
    });
  });

  group('inquiryWhatsappUri', () {
    test('builds a prefilled wa.me link with encoded inquiry details', () {
      final uri = inquiryWhatsappUri(
        whatsappNumber: '201114475758',
        name: ' Nadia Mansour ',
        email: 'nadia@company.com',
        projectTypeLabel: 'Mobile app',
        message: 'Need a bilingual Flutter app.\nSecond line.',
      );

      expect(uri.scheme, 'https');
      expect(uri.host, 'wa.me');
      expect(uri.path, '/201114475758');
      expect(uri.toString(), isNot(contains(' ')));
      expect(uri.toString(), isNot(contains('\n')));

      final text = uri.queryParameters['text']!;
      expect(text, contains('Nadia Mansour'));
      expect(text, contains('Mobile app'));
      expect(text, contains('Email: nadia@company.com'));
      expect(text, contains('Need a bilingual Flutter app.'));
      expect(text, contains('Second line.'));
    });
  });
}
