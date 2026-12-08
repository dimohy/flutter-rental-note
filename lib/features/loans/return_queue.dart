import 'dart:convert';

import 'demo_storage.dart';

enum ReturnStatus { queued, checking, completed }

class PendingReturn {
  const PendingReturn({
    required this.loanId,
    required this.operationId,
    required this.status,
  });

  factory PendingReturn.fromJson(Map<String, Object?> json) {
    return PendingReturn(
      loanId: json['loanId'] as String,
      operationId: json['operationId'] as String,
      status: ReturnStatus.values.byName(json['status'] as String),
    );
  }

  final String loanId;
  final String operationId;
  final ReturnStatus status;

  PendingReturn withStatus(ReturnStatus nextStatus) => PendingReturn(
    loanId: loanId,
    operationId: operationId,
    status: nextStatus,
  );

  Map<String, Object?> toJson() => {
    'loanId': loanId,
    'operationId': operationId,
    'status': status.name,
  };
}

abstract interface class ReturnTransport {
  Future<void> confirmReturn(PendingReturn request);
}

/// The storage may have succeeded even though the confirmation was lost.
class ReturnResponseLost implements Exception {
  const ReturnResponseLost();
}

class ReturnQueue {
  ReturnQueue(this._storage, this._transport, this._newOperationId);

  static const _key = 'rental-note.pending-return';
  final DemoStorage _storage;
  final ReturnTransport _transport;
  final String Function() _newOperationId;

  Future<PendingReturn?> read() async {
    final raw = await _storage.read(_key);
    return raw == null
        ? null
        : PendingReturn.fromJson(jsonDecode(raw) as Map<String, Object?>);
  }

  /// Record the status and identifier together before the first send.
  Future<PendingReturn> record(String loanId) async {
    final existing = await read();
    if (existing != null) {
      if (existing.loanId != loanId) {
        throw StateError('이 실습에서는 대여 기록 한 건만 처리합니다.');
      }
      return existing;
    }

    return _write(
      PendingReturn(
        loanId: loanId,
        operationId: _newOperationId(),
        status: ReturnStatus.queued,
      ),
    );
  }

  Future<PendingReturn> send() async {
    final current = await read();
    if (current == null) throw StateError('보낼 반납 요청이 없습니다.');
    if (current.status == ReturnStatus.completed) return current;

    // Persist this state before sending so an interrupted app can retry.
    final checking = await _write(current.withStatus(ReturnStatus.checking));
    try {
      await _transport.confirmReturn(checking);
    } on ReturnResponseLost {
      return checking;
    }
    return _write(checking.withStatus(ReturnStatus.completed));
  }

  Future<PendingReturn> _write(PendingReturn request) async {
    await _storage.write(_key, jsonEncode(request.toJson()));
    return request;
  }

  Future<void> reset() => _storage.remove(_key);
}
