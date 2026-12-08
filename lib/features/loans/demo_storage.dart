export 'demo_storage_io.dart'
    if (dart.library.js_interop) 'demo_storage_web.dart'
    show createDemoStorage;

abstract interface class DemoStorage {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
}
