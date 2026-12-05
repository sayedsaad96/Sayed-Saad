import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/design/typography.dart';
import 'package:sayed_saad_portfolio/core/l10n/app_localizations.dart';
import 'package:sayed_saad_portfolio/core/localization/localized_text.dart';
import 'package:sayed_saad_portfolio/core/web/cairo_clock.dart';

/// Exposes the shell's frozen clock, so every clock on a page (the floating
/// header, the profile tile) shows the same instant and widget tests stay
/// deterministic without threading the override through every section.
class ClockOverrideScope extends InheritedWidget {
  const ClockOverrideScope({
    super.key,
    required this.now,
    required super.child,
  });

  /// Fixed time to display, or null to follow the wall clock.
  final DateTime? now;

  static DateTime? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<ClockOverrideScope>()
        ?.now;
  }

  @override
  bool updateShouldNotify(ClockOverrideScope oldWidget) => now != oldWidget.now;
}

/// Live Cairo (`Africa/Cairo`) wall clock in Western digits with tabular
/// figures, so the digits never jitter as minutes change.
///
/// Shows [nowOverride] when given, else the time from [ClockOverrideScope],
/// else the wall clock.
class CairoClock extends StatefulWidget {
  const CairoClock({super.key, this.nowOverride});

  final DateTime? nowOverride;

  @override
  State<CairoClock> createState() => _CairoClockState();
}

class _CairoClockState extends State<CairoClock> {
  Timer? _timer;

  /// The instant this state is frozen on; null while following the clock.
  DateTime? _frozenOn;
  late String _formattedTime;

  @override
  void initState() {
    super.initState();
    _frozenOn = widget.nowOverride;
    _formattedTime = formatCairoClockNow(nowOverride: _frozenOn);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync(widget.nowOverride ?? ClockOverrideScope.maybeOf(context));
  }

  @override
  void didUpdateWidget(covariant CairoClock oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync(widget.nowOverride ?? ClockOverrideScope.maybeOf(context));
  }

  /// Re-reads the instant to show and keeps the minute tick running only
  /// while the clock follows the wall clock.
  void _sync(DateTime? frozenOn) {
    if (frozenOn != _frozenOn) {
      _frozenOn = frozenOn;
      _timer?.cancel();
      _timer = null;
      _formattedTime = formatCairoClockNow(nowOverride: frozenOn);
    }
    if (_frozenOn == null && _timer == null) _scheduleNextMinuteTick();
  }

  void _scheduleNextMinuteTick() {
    _timer?.cancel();
    final now = DateTime.now();
    final msUntilNextMinute = (60 - now.second) * 1000 - now.millisecond + 150;
    _timer = Timer(
      Duration(milliseconds: msUntilNextMinute.clamp(500, 61000)),
      () {
        if (!mounted) return;
        setState(() {
          _formattedTime = formatCairoClockNow();
        });
        _scheduleNextMinuteTick();
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);

    return Semantics(
      label: l10n.cairoTimeSemantic(_formattedTime),
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PulsingBeacon(color: colors.nileLight, size: 6.5),
            const SizedBox(width: Spacing.xs),
            Flexible(
              child: Text(
                '${l10n.cairoTimeLabel} · ${bidiIsolate(_formattedTime)}',
                style: type.label14.copyWith(
                  color: colors.textSecondary,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
