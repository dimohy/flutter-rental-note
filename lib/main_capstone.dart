import 'package:flutter/material.dart';

import 'features/loans/demo_return_server.dart';
import 'features/loans/demo_storage.dart';
import 'features/loans/return_queue.dart';
import 'features/loans/return_queue_screen.dart';

void main() {
  final storage = createDemoStorage();
  final server = DemoReturnServer(storage);
  final queue = ReturnQueue(
    storage,
    server,
    () => 'return-${DateTime.now().microsecondsSinceEpoch}',
  );
  runApp(
    MaterialApp(
      title: '대여 노트 · 종합 실습',
      theme: ThemeData(colorSchemeSeed: const Color(0xFF175E51)),
      home: ReturnQueueScreen(queue: queue, server: server),
    ),
  );
}
