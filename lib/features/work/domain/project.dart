import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/localization/localized_text.dart';

enum ProjectStatus { published, inDevelopment }

enum ProjectLinkKind { googlePlay, github, privacyPolicy }

@immutable
class ProjectLink {
  const ProjectLink({required this.kind, required this.uri});

  final ProjectLinkKind kind;
  final Uri uri;
}

@immutable
class ProjectScreenshot {
  const ProjectScreenshot({
    required this.assetPath,
    required this.caption,
    required this.aspectRatio,
    required this.sourceProvenance,
  });

  final String assetPath;
  final LocalizedText caption;
  final double aspectRatio;
  final String sourceProvenance;
}

@immutable
class Project {
  const Project({
    required this.slug,
    required this.title,
    required this.tagline,
    required this.summary,
    required this.problem,
    required this.targetUsers,
    required this.objectives,
    required this.whatItDoes,
    required this.howItIsBuilt,
    required this.engineeringDecisions,
    required this.status,
    required this.role,
    required this.platforms,
    required this.stack,
    required this.screenshots,
    required this.links,
    required this.lastUpdated,
    this.outcome,
    this.featured = false,
    this.isEarlierWork = false,
  });

  final String slug;
  final LocalizedText title;
  final LocalizedText tagline;
  final LocalizedText summary;

  /// The operational or product problem the project set out to solve.
  final LocalizedText problem;

  /// The people the product is built for.
  final List<LocalizedText> targetUsers;

  /// What the release had to achieve, in scope terms.
  final List<LocalizedText> objectives;

  final List<LocalizedText> whatItDoes;
  final List<LocalizedText> howItIsBuilt;

  /// Trade-offs and engineering choices made under real constraints.
  final List<LocalizedText> engineeringDecisions;

  /// Only claims that can be verified from a public listing or release.
  final LocalizedText? outcome;

  final ProjectStatus status;
  final LocalizedText role;
  final List<LocalizedText> platforms;
  final List<String> stack;
  final List<ProjectScreenshot> screenshots;
  final List<ProjectLink> links;
  final LocalizedText lastUpdated;
  final bool featured;
  final bool isEarlierWork;

  Uri? get googlePlayUri {
    for (final link in links) {
      if (link.kind == ProjectLinkKind.googlePlay) return link.uri;
    }
    return null;
  }
}
