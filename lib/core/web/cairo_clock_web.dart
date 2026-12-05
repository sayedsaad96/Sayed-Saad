import 'dart:js_interop';

@JS('Intl.DateTimeFormat')
extension type _IntlDateTimeFormat._(JSObject _) implements JSObject {
  external factory _IntlDateTimeFormat(
    String locale,
    _DateTimeFormatOptions options,
  );
  external String format(JSObject date);
}

@JS()
@anonymous
extension type _DateTimeFormatOptions._(JSObject _) implements JSObject {
  external factory _DateTimeFormatOptions({
    String timeZone,
    String hour,
    String minute,
    String hourCycle,
  });
}

@JS('Date')
extension type _JsDate._(JSObject _) implements JSObject {
  external factory _JsDate();
  external factory _JsDate.fromMilliseconds(int ms);
}

String formatCairoClockNow({DateTime? nowOverride}) {
  try {
    final formatter = _IntlDateTimeFormat(
      'en-GB',
      _DateTimeFormatOptions(
        timeZone: 'Africa/Cairo',
        hour: '2-digit',
        minute: '2-digit',
        hourCycle: 'h23',
      ),
    );
    final jsDate = nowOverride == null
        ? _JsDate()
        : _JsDate.fromMilliseconds(nowOverride.millisecondsSinceEpoch);
    return formatter.format(jsDate);
  } catch (_) {
    final utc = (nowOverride ?? DateTime.now()).toUtc();
    final cairo = utc.add(const Duration(hours: 2));
    final hh = cairo.hour.toString().padLeft(2, '0');
    final mm = cairo.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }
}
