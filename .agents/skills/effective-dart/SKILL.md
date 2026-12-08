---
name: effective-dart
description: 대여 노트에서 Dart 소스를 작성·수정·리뷰할 때 Effective Dart의 이름, API, 예외 처리와 포맷 기준을 적용한다. 문서나 이미지 파일만 바꾸는 작업에는 적용하지 않는다.
---

# Effective Dart

1. Dart 작업에 실제로 적용하기 시작할 때 **스킬 발동 · effective-dart**와 읽은 파일을 알립니다.
2. [Style](https://dart.dev/effective-dart/style), [Documentation](https://dart.dev/effective-dart/documentation), [Usage](https://dart.dev/effective-dart/usage), [Design](https://dart.dev/effective-dart/design)을 작업에 필요한 부분부터 확인합니다. `LoanRepository`는 타입, `returnLoan`은 함수, `loan_id.dart`는 파일 이름에 해당합니다. 이름은 값 또는 동작의 뜻이 먼저 드러나게 씁니다.
3. 실패를 구분할 수 있는 예외 타입을 사용합니다. 저장 전에 거절된 요청과 서버가 이미 저장했을 수 있는 응답 유실을 같은 분기로 처리하지 않습니다. `await` 이후에 화면을 바꾸는 코드에서는 위젯이 여전히 화면에 있는지 확인합니다.
4. 바꾼 Dart 파일을 `dart format`으로 정리하고 `flutter analyze`와 관련 `flutter test`를 실행합니다. 적용한 규칙 하나를 파일·코드와 연결해 설명합니다. 명령이나 실제 변경 근거가 없으면 해당 결과를 미실행 또는 미확인으로 적습니다.
