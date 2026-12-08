import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:sayed_saad_portfolio/core/localization/localized_text.dart';
import 'package:sayed_saad_portfolio/features/content/data/site_content.dart';
import 'package:sayed_saad_portfolio/features/work/data/projects.dart';
import 'package:sayed_saad_portfolio/features/work/domain/project.dart';

void main() {
  test(
    'English and Arabic ARB files have full key parity and non-empty strings',
    () {
      final enJson = jsonDecode(
        File('lib/core/l10n/app_en.arb').readAsStringSync(),
      ) as Map<String, dynamic>;
      final arJson = jsonDecode(
        File('lib/core/l10n/app_ar.arb').readAsStringSync(),
      ) as Map<String, dynamic>;

      final enKeys = enJson.keys.where((k) => !k.startsWith('@')).toSet();
      final arKeys = arJson.keys.where((k) => !k.startsWith('@')).toSet();

      expect(arKeys, equals(enKeys));
      for (final key in enKeys) {
        expect((enJson[key] as String).trim(), isNotEmpty, reason: 'en:$key');
        expect((arJson[key] as String).trim(), isNotEmpty, reason: 'ar:$key');
      }
    },
  );

  test('Projects satisfy integrity, unique slugs, HTTPS links, existing assets, and wording guard', () {
    final slugs = <String>{};
    final forbiddenEnglish = RegExp(
      r'\b(sole author|client project|download counts?|install counts?|downloads:\s*\d|installs:\s*\d)\b',
      caseSensitive: false,
    );

    void checkText(LocalizedText text, String label) {
      expect(text.hasBothNonEmpty, isTrue, reason: label);
      expect(
        forbiddenEnglish.hasMatch(text.en),
        isFalse,
        reason: '$label violated wording rule: ${text.en}',
      );
    }

    expect(File(heroTaliaScreenshotAsset).existsSync(), isTrue);

    for (final project in portfolioProjects) {
      expect(slugs.add(project.slug), isTrue, reason: project.slug);
      checkText(project.title, '${project.slug}.title');
      checkText(project.tagline, '${project.slug}.tagline');
      checkText(project.summary, '${project.slug}.summary');
      checkText(project.problem, '${project.slug}.problem');
      checkText(project.role, '${project.slug}.role');
      checkText(project.lastUpdated, '${project.slug}.lastUpdated');
      if (project.outcome case final outcome?) {
        checkText(outcome, '${project.slug}.outcome');
      }

      for (final item in project.targetUsers) {
        checkText(item, '${project.slug}.targetUsers');
      }
      for (final item in project.objectives) {
        checkText(item, '${project.slug}.objectives');
      }
      for (final item in project.whatItDoes) {
        checkText(item, '${project.slug}.whatItDoes');
      }
      for (final item in project.howItIsBuilt) {
        checkText(item, '${project.slug}.howItIsBuilt');
      }
      for (final item in project.engineeringDecisions) {
        checkText(item, '${project.slug}.engineeringDecisions');
      }
      for (final platform in project.platforms) {
        checkText(platform, '${project.slug}.platform');
      }
      for (final link in project.links) {
        expect(link.uri.scheme, 'https', reason: '${project.slug} link');
      }
      for (final shot in project.screenshots) {
        checkText(shot.caption, '${project.slug}.${shot.assetPath}');
        expect(
          File(shot.assetPath).existsSync(),
          isTrue,
          reason: 'Missing image asset ${shot.assetPath}',
        );
      }

      if (project.status == ProjectStatus.published) {
        expect(
          project.googlePlayUri,
          isNotNull,
          reason: '${project.slug} published without Google Play link',
        );
        expect(
          project.screenshots,
          isNotEmpty,
          reason: '${project.slug} published without screenshots',
        );
      }
    }
  });

  test('Editorial services, expertise, process, and about data are bilingual and linked to valid slugs', () {
    expect(
      portfolioServices.length,
      6,
      reason: 'The services index should cover all six V2 service areas.',
    );
    for (final service in portfolioServices) {
      expect(service.title.hasBothNonEmpty, isTrue);
      expect(service.deliverable.hasBothNonEmpty, isTrue);
      expect(service.whoItSuits.hasBothNonEmpty, isTrue);
    }
    for (final group in portfolioExpertise) {
      expect(group.title.hasBothNonEmpty, isTrue);
      expect(group.summary.hasBothNonEmpty, isTrue);
      expect(group.projectTitle.hasBothNonEmpty, isTrue);
      expect(group.capabilities, isNotEmpty);
      expect(findProjectBySlug(group.projectSlug), isNotNull);
    }
    for (final step in portfolioProcessSteps) {
      expect(step.number, isNotEmpty);
      expect(step.title.hasBothNonEmpty, isTrue);
      expect(step.description.hasBothNonEmpty, isTrue);
    }
    for (final paragraph in portfolioAbout.paragraphs) {
      expect(paragraph.hasBothNonEmpty, isTrue);
    }
    for (final fact in portfolioAbout.facts) {
      expect(fact.label.hasBothNonEmpty, isTrue);
      expect(fact.value.hasBothNonEmpty, isTrue);
    }
    expect(File(profilePortraitAsset).existsSync(), isTrue);
  });
}
