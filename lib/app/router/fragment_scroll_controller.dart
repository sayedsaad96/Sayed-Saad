import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/app/router/app_base_path.dart';

@immutable
class FragmentScrollRequest {
  const FragmentScrollRequest({
    required this.fragment,
    required this.sequence,
    this.preselectedProjectType,
  });

  final String fragment;
  final int sequence;
  final String? preselectedProjectType;
}

class FragmentScrollNotifier extends Notifier<FragmentScrollRequest?> {
  int _counter = 0;

  @override
  FragmentScrollRequest? build() => null;

  void requestScroll(String fragment, {String? preselectedProjectType}) {
    _counter++;
    state = FragmentScrollRequest(
      fragment: fragment,
      sequence: _counter,
      preselectedProjectType: preselectedProjectType,
    );
  }

  void navigateToFragment(
    BuildContext context,
    String fragment, {
    String? preselectedProjectType,
  }) {
    requestScroll(fragment, preselectedProjectType: preselectedProjectType);
    context.goApp('/#$fragment');
  }
}

final fragmentScrollProvider =
    NotifierProvider<FragmentScrollNotifier, FragmentScrollRequest?>(
      FragmentScrollNotifier.new,
    );
