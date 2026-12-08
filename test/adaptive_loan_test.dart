import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rental_note/main_adaptive.dart';

void main() {
  testWidgets('창을 넓히고 언어·테마를 바꿔도 선택과 전송 대기가 유지된다', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 650);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const AdaptiveRentalApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('드릴'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('반납 요청 저장'));
    await tester.pumpAndSettle();
    expect(find.text('전송 대기'), findsOneWidget);

    tester.view.physicalSize = const Size(900, 650);
    await tester.pumpAndSettle();
    expect(find.text('전송 대기'), findsOneWidget);

    await tester.tap(find.byTooltip('언어 바꾸기'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Switch theme'));
    await tester.pumpAndSettle();
    expect(find.text('Waiting to send'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
