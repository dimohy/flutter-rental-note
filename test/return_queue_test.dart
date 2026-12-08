import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rental_note/features/loans/demo_return_server.dart';
import 'package:rental_note/features/loans/demo_storage.dart';
import 'package:rental_note/features/loans/return_queue.dart';
import 'package:rental_note/features/loans/return_queue_screen.dart';

class MemoryDemoStorage implements DemoStorage {
  final _items = <String, String>{};

  @override
  Future<String?> read(String key) async => _items[key];

  @override
  Future<void> write(String key, String value) async {
    _items[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _items.remove(key);
  }
}

void main() {
  test('R3: 재실행해도 대기 상태와 처음 요청 ID를 함께 읽는다', () async {
    final storage = MemoryDemoStorage();
    final first = ReturnQueue(storage, DemoReturnServer(storage), () => 'op-1');
    await first.record('drill');

    final reopened = ReturnQueue(
      storage,
      DemoReturnServer(storage),
      () => 'op-2',
    );
    final restored = await reopened.record('drill');
    expect(restored.status, ReturnStatus.queued);
    expect(restored.operationId, 'op-1');
  });

  test('R4: 저장 후 응답을 잃어도 같은 ID로 재시도하고 기록은 한 건이다', () async {
    final storage = MemoryDemoStorage();
    final firstServer = DemoReturnServer(storage)..loseNextResponse = true;
    final first = ReturnQueue(storage, firstServer, () => 'op-1');
    await first.record('drill');

    final waiting = await first.send();
    expect(waiting.status, ReturnStatus.checking);
    expect(await firstServer.recordCount(), 1);
    expect(firstServer.attemptIds, ['op-1']);

    final reopenedServer = DemoReturnServer(storage);
    final reopened = ReturnQueue(storage, reopenedServer, () => 'op-2');
    final completed = await reopened.send();
    expect(completed.status, ReturnStatus.completed);
    expect(completed.operationId, 'op-1');
    expect(await reopenedServer.recordCount(), 1);
    expect(reopenedServer.attemptIds, ['op-1']);

    await reopened.send();
    expect(reopenedServer.attemptIds, ['op-1']);
  });

  test('같은 공구의 새 요청 ID가 와도 가상 서버는 한 번만 저장한다', () async {
    final server = DemoReturnServer(MemoryDemoStorage());
    for (final id in ['op-1', 'op-2']) {
      await server.confirmReturn(
        PendingReturn(
          loanId: 'drill',
          operationId: id,
          status: ReturnStatus.checking,
        ),
      );
    }
    expect(server.attemptIds, ['op-1', 'op-2']);
    expect(await server.recordCount(), 1);
  });

  testWidgets('15장 화면: 전송 대기, 처리 확인 중, 반납 완료를 구분한다', (tester) async {
    final storage = MemoryDemoStorage();
    final server = DemoReturnServer(storage);
    final queue = ReturnQueue(storage, server, () => 'op-1');
    await tester.pumpWidget(
      MaterialApp(
        home: ReturnQueueScreen(queue: queue, server: server),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('연결됨'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('반납'));
    await tester.pumpAndSettle();
    expect(find.text('전송 대기'), findsOneWidget);
    expect(find.text('요청 ID: op-1'), findsOneWidget);
    expect(find.text('가상 서버 반납 기록: 0건'), findsOneWidget);

    await tester.tap(find.text('연결됨'));
    await tester.tap(find.text('저장 후 첫 응답 끊기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('다시 보내기'));
    await tester.pumpAndSettle();
    expect(find.text('처리 확인 중'), findsOneWidget);
    expect(find.text('가상 서버 반납 기록: 1건'), findsOneWidget);

    await tester.tap(find.text('다시 보내기'));
    await tester.pumpAndSettle();
    expect(find.text('반납 완료'), findsOneWidget);
    expect(find.text('전송한 ID: op-1, op-1'), findsOneWidget);
    expect(find.text('가상 서버 반납 기록: 1건'), findsOneWidget);
  });
}
