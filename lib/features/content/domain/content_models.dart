import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/localization/localized_text.dart';

enum InquiryProjectType { mobile, web, mvp, business, other }

@immutable
class ServiceItem {
  const ServiceItem({
    required this.id,
    required this.projectType,
    required this.title,
    required this.deliverable,
    required this.whoItSuits,
  });

  final String id;
  final InquiryProjectType projectType;
  final LocalizedText title;
  final LocalizedText deliverable;
  final LocalizedText whoItSuits;
}

@immutable
class ExpertiseGroup {
  const ExpertiseGroup({
    required this.id,
    required this.title,
    required this.summary,
    required this.capabilities,
    required this.projectSlug,
    required this.projectTitle,
  });

  final String id;
  final LocalizedText title;
  final LocalizedText summary;
  final List<String> capabilities;
  final String projectSlug;
  final LocalizedText projectTitle;
}

@immutable
class ProcessStep {
  const ProcessStep({
    required this.number,
    required this.title,
    required this.description,
  });

  final String number;
  final LocalizedText title;
  final LocalizedText description;
}

@immutable
class AboutFact {
  const AboutFact({required this.label, required this.value});

  final LocalizedText label;
  final LocalizedText value;
}

@immutable
class AboutContent {
  const AboutContent({required this.paragraphs, required this.facts});

  final List<LocalizedText> paragraphs;
  final List<AboutFact> facts;
}
