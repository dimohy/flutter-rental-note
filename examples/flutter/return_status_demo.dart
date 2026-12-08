import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(home: ReturnStatusDemo()));
}

class ReturnStatusDemo extends StatefulWidget {
  const ReturnStatusDemo({super.key});

  @override
  State<ReturnStatusDemo> createState() => _ReturnStatusDemoState();
}

class _ReturnStatusDemoState extends State<ReturnStatusDemo> {
  bool _returned = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flutter 상태 예제')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_returned ? '반납 완료' : '대여 중'),
            FilledButton(
              onPressed: () => setState(() => _returned = true),
              child: const Text('반납 상태 바꾸기'),
            ),
          ],
        ),
      ),
    );
  }
}
