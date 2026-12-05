import 'package:material_ui/material_ui.dart';

/// Controls whether continuous ambient animations (aurora drift, marquee,
/// floating devices, live beacons) run. Disabled in deterministic widget tests
/// through `clockOverride`, and whenever the user prefers reduced motion.
class AmbientMotionScope extends InheritedWidget {
  const AmbientMotionScope({
    super.key,
    required this.enabled,
    required super.child,
  });

  final bool enabled;

  /// True when ambient loops may run: the scope allows it and the user has not
  /// requested reduced motion.
  static bool isEnabled(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<AmbientMotionScope>();
    final animationsOff = MediaQuery.disableAnimationsOf(context);
    return !animationsOff && (scope?.enabled ?? true);
  }

  @override
  bool updateShouldNotify(AmbientMotionScope oldWidget) =>
      enabled != oldWidget.enabled;
}

/// Whether the user asked for reduced motion.
bool motionReduced(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context);
