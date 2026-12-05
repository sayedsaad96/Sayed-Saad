String formatCairoClockNow({DateTime? nowOverride}) {
  final utc = (nowOverride ?? DateTime.now()).toUtc();
  final cairo = utc.add(const Duration(hours: 2));
  final hh = cairo.hour.toString().padLeft(2, '0');
  final mm = cairo.minute.toString().padLeft(2, '0');
  return '$hh:$mm';
}
