import 'dart:convert';

import 'demo_storage.dart';
import 'return_queue.dart';

/// An in-process server stand-in with storage separate from the app's queue.
class DemoReturnServer implements ReturnTransport {
  DemoReturnServer(this._storage);

  static const _key = 'rental-note.demo-server-returns';
  final DemoStorage _storage;
  final List<String> _attemptIds = [];

  bool loseNextResponse = false;
  List<String> get attemptIds => List.unmodifiable(_attemptIds);

  Future<Map<String, Object?>> _readReturns() async {
    final raw = await _storage.read(_key);
    return raw == null ? {} : jsonDecode(raw) as Map<String, Object?>;
  }

  Future<int> recordCount() async => (await _readReturns()).length;

  @override
  Future<void> confirmReturn(PendingReturn request) async {
    _attemptIds.add(request.operationId);
    final returns = await _readReturns();
    if (!returns.containsKey(request.loanId)) {
      returns[request.loanId] = request.operationId;
      await _storage.write(_key, jsonEncode(returns));
    }
    if (loseNextResponse) {
      loseNextResponse = false;
      throw const ReturnResponseLost();
    }
  }

  Future<void> reset() async {
    await _storage.remove(_key);
    _attemptIds.clear();
    loseNextResponse = false;
  }
}
