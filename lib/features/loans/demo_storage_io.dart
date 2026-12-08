import 'dart:io';

import 'demo_storage.dart';

DemoStorage createDemoStorage() => _FileDemoStorage();

class _FileDemoStorage implements DemoStorage {
  final _directory = Directory(
    '${Platform.environment['LOCALAPPDATA'] ?? Directory.systemTemp.path}'
    '${Platform.pathSeparator}FlutterRentalNote',
  );

  File _file(String key) =>
      File('${_directory.path}${Platform.pathSeparator}$key.json');

  @override
  Future<String?> read(String key) async {
    final file = _file(key);
    return await file.exists() ? file.readAsString() : null;
  }

  @override
  Future<void> write(String key, String value) async {
    await _directory.create(recursive: true);
    final file = _file(key);
    final staged = File('${file.path}.tmp');
    await staged.writeAsString(value, flush: true);
    await staged.rename(file.path);
  }

  @override
  Future<void> remove(String key) async {
    final file = _file(key);
    if (await file.exists()) await file.delete();
  }
}
