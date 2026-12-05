import 'package:material_ui/material_ui.dart';

/// What the persistent shell chrome needs to know about the page on top: how
/// far it is scrolled and which section sits under the header.
@immutable
class ShellSnapshot {
  const ShellSnapshot({this.offset = 0, this.maxExtent = 0, this.section});

  final double offset;
  final double maxExtent;
  final String? section;

  bool get isScrolled => offset > 24;

  double get progress =>
      maxExtent > 0 ? (offset / maxExtent).clamp(0.0, 1.0) : 0.0;

  @override
  bool operator ==(Object other) =>
      other is ShellSnapshot &&
      other.offset == offset &&
      other.maxExtent == maxExtent &&
      other.section == section;

  @override
  int get hashCode => Object.hash(offset, maxExtent, section);
}

/// Bridge between page frames (which own the scroll views) and the shell
/// chrome (which floats above every page). Only the topmost route publishes.
class ShellTelemetry extends ChangeNotifier {
  ShellSnapshot _snapshot = const ShellSnapshot();
  VoidCallback? _scrollToTop;
  Object? _scrollToTopOwner;

  ShellSnapshot get snapshot => _snapshot;

  void publish(ShellSnapshot next) {
    if (next == _snapshot) return;
    _snapshot = next;
    notifyListeners();
  }

  /// Registers the topmost page's way back to its start.
  void attachScrollToTop(Object owner, VoidCallback action) {
    _scrollToTopOwner = owner;
    _scrollToTop = action;
  }

  void detachScrollToTop(Object owner) {
    if (!identical(owner, _scrollToTopOwner)) return;
    _scrollToTopOwner = null;
    _scrollToTop = null;
  }

  void scrollToTop() => _scrollToTop?.call();
}

/// Exposes the telemetry to every page below the chrome.
class ShellScope extends InheritedWidget {
  const ShellScope({super.key, required this.telemetry, required super.child});

  final ShellTelemetry telemetry;

  static ShellTelemetry? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ShellScope>()?.telemetry;

  @override
  bool updateShouldNotify(ShellScope oldWidget) => false;
}
