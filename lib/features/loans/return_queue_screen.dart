import 'package:flutter/material.dart';

import 'demo_return_server.dart';
import 'return_queue.dart';

class ReturnQueueScreen extends StatefulWidget {
  const ReturnQueueScreen({
    required this.queue,
    required this.server,
    super.key,
  });

  final ReturnQueue queue;
  final DemoReturnServer server;

  @override
  State<ReturnQueueScreen> createState() => _ReturnQueueScreenState();
}

class _ReturnQueueScreenState extends State<ReturnQueueScreen> {
  PendingReturn? _request;
  int _storedReturns = 0;
  bool _online = true;
  bool _running = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final request = await widget.queue.read();
    final count = await widget.server.recordCount();
    if (!mounted) return;
    setState(() {
      _request = request;
      _storedReturns = count;
      _running = false;
    });
  }

  Future<void> _perform(Future<void> Function() action) async {
    setState(() => _running = true);
    try {
      await action();
    } finally {
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = switch (_request?.status) {
      null => '대여 중',
      ReturnStatus.queued => '전송 대기',
      ReturnStatus.checking => '처리 확인 중',
      ReturnStatus.completed => '반납 완료',
    };
    final canSend =
        _request != null &&
        _request?.status != ReturnStatus.completed &&
        _online &&
        !_running;

    return Scaffold(
      appBar: AppBar(title: const Text('종합 실습 · 오프라인 반납')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('드릴', style: Theme.of(context).textTheme.headlineMedium),
              Semantics(liveRegion: true, child: Text(status)),
              const SizedBox(height: 12),
              if (_request case final request?)
                Text('요청 ID: ${request.operationId}'),
              Text('가상 서버 반납 기록: $_storedReturns건'),
              if (widget.server.attemptIds.isNotEmpty)
                Text('전송한 ID: ${widget.server.attemptIds.join(', ')}'),
              SwitchListTile(
                title: const Text('연결됨'),
                value: _online,
                onChanged: _running
                    ? null
                    : (value) => setState(() => _online = value),
              ),
              SwitchListTile(
                title: const Text('저장 후 첫 응답 끊기'),
                value: widget.server.loseNextResponse,
                onChanged: _running
                    ? null
                    : (value) => setState(
                        () => widget.server.loseNextResponse = value,
                      ),
              ),
              FilledButton(
                onPressed: _running || _request != null
                    ? null
                    : () => _perform(() async {
                        await widget.queue.record('drill');
                        if (_online) await widget.queue.send();
                      }),
                child: const Text('반납'),
              ),
              OutlinedButton(
                onPressed: canSend ? () => _perform(widget.queue.send) : null,
                child: const Text('다시 보내기'),
              ),
              OutlinedButton(
                onPressed: _running
                    ? null
                    : () => _perform(() async {
                        await widget.queue.reset();
                        await widget.server.reset();
                      }),
                child: const Text('실습 데이터 초기화'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
