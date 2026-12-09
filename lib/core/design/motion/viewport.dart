import 'package:material_ui/material_ui.dart';

/// Reports when [child] enters or leaves the nearest scroll viewport.
///
/// Listens to the nearest `Scrollable` position, so it works inside the app
/// shell's single scroll view without needing its controller, and only
/// measures in a post-frame callback so layout is never read mid-frame.
/// Anything that cannot be measured counts as visible, so content gated on it
/// is never left hidden.
class ViewportObserver extends StatefulWidget {
  const ViewportObserver({
    super.key,
    required this.child,
    required this.onChange,
    this.preload = 240,
  });

  final Widget child;
  final ValueChanged<bool> onChange;

  /// How far beyond the viewport edge an element still counts as visible.
  final double preload;

  @override
  State<ViewportObserver> createState() => _ViewportObserverState();
}

class _ViewportObserverState extends State<ViewportObserver> {
  ScrollPosition? _position;
  bool? _visible;
  bool _checkScheduled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _attach();
    _scheduleCheck();
  }

  void _attach() {
    final next = Scrollable.maybeOf(context)?.position;
    if (identical(next, _position)) return;
    _position?.removeListener(_scheduleCheck);
    _position = next;
    _position?.addListener(_scheduleCheck);
  }

  void _detach() {
    _position?.removeListener(_scheduleCheck);
    _position = null;
  }

  void _scheduleCheck() {
    if (_checkScheduled || !mounted) return;
    _checkScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkScheduled = false;
      if (!mounted) return;
      _checkVisibility();
    });
  }

  void _checkVisibility() {
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) {
      _report(true);
      return;
    }
    final viewport = Scrollable.maybeOf(context)?.context.findRenderObject();
    final viewportBox = viewport is RenderBox && viewport.hasSize
        ? viewport
        : null;
    final viewportHeight =
        viewportBox?.size.height ?? MediaQuery.sizeOf(context).height;
    final origin = renderObject.localToGlobal(Offset.zero);
    final top = viewportBox?.globalToLocal(origin).dy ?? origin.dy;
    final bottom = top + renderObject.size.height;
    _report(
      top <= viewportHeight + widget.preload && bottom >= -widget.preload,
    );
  }

  void _report(bool visible) {
    if (visible == _visible) return;
    _visible = visible;
    widget.onChange(visible);
  }

  @override
  void dispose() {
    _detach();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
