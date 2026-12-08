import 'package:flutter_test/flutter_test.dart';

import '../examples/flutter/return_status_demo.dart' as example;

void main() {
  testWidgets('0부 버튼 입력으로 화면 상태를 갱신한다', (tester) async {
    example.main();
    await tester.pumpAndSettle();

    expect(find.text('대여 중'), findsOneWidget);
    await tester.tap(find.text('반납 상태 바꾸기'));
    await tester.pumpAndSettle();

    expect(find.text('반납 완료'), findsOneWidget);
  });
}
