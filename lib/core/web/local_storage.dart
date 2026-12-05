import 'package:sayed_saad_portfolio/core/web/local_storage_stub.dart'
    if (dart.library.js_interop) 'package:sayed_saad_portfolio/core/web/local_storage_web.dart';

abstract interface class KeyValueStore {
  String? read(String key);
  void write(String key, String value);
}

class MemoryKeyValueStore implements KeyValueStore {
  MemoryKeyValueStore([Map<String, String>? initial])
    : _data = Map<String, String>.from(initial ?? const <String, String>{});

  final Map<String, String> _data;

  @override
  String? read(String key) => _data[key];

  @override
  void write(String key, String value) {
    _data[key] = value;
  }
}

KeyValueStore createLocalStore() => createPlatformLocalStore();
