# 대여 노트 · 응용편 시작 버전

공유 공구 작업실에서 대여 중인 물품을 확인하고 반납하는 Flutter 앱입니다.
응용편의 첫 실습에 쓰는 가상 자료가 들어 있습니다. 기초편을 읽거나 다른 앱을 먼저 만들 필요가 없습니다.

## 실행

Flutter 3.44.7과 Dart 3.12.2를 기준으로 준비했습니다. Flutter SDK에 Dart가 들어 있습니다.
터미널에서 `pubspec.yaml`이 있는 폴더를 열고 아래 순서로 실행합니다.

```sh
flutter --version
flutter pub get
flutter devices
flutter run -d chrome
```

## 1장 실패 재현

1. 앱에서 **실습 데이터 초기화**를 누릅니다. 대여 중인 **드릴** 한 건을 확인합니다. 톱은 이미 반납한 예제입니다.
2. **상세 보기 → 저장 실패 재현 → 반납** 순서로 누릅니다. 안내 문구를 기록하고 뒤로 가서 드릴이 목록에 남는지 확인합니다.
3. 시작 버전에서는 저장 전에 목록을 바꾸기 때문에 목록에서 드릴이 사라집니다. 앱을 새로 열면 저장 상태에서 목록을 다시 만들므로 드릴이 돌아옵니다.
4. `lib/features/loans/loan_list_model.dart`의 `LoanListModel.returnLoan`에서 목록을 바꾸는 줄과 실제 저장을 요청하는 줄을 찾습니다. 파일을 고친 뒤 같은 초기 조건으로 다시 확인합니다.

아래 검사는 시작 버전에서 실패하는 것이 정상입니다. 1장의 인수 조건을 적용하면 통과합니다.

```sh
flutter test --dart-define=VERIFY_CHAPTER_01=true
```

저장에 성공하면 드릴이 목록에서 빠지고 앱을 새로 열어도 돌아오지 않아야 합니다.
브라우저에서 다시 실행할 때는 같은 주소로 접속해야 같은 저장 데이터를 읽습니다. Flutter 실행 명령에 `--web-port=7357`을 붙이면 주소의 포트를 고정할 수 있습니다.

## 앱 없이 실습

`examples/dart` 폴더에서 `dart run return_trial.dart`와
`dart run return_trial.dart --fixed`를 실행하면 1장의 실패와 수정을 비교할 수 있습니다.
6장의 짝 예제는 `offline_list.dart`와 `pending_return.dart`입니다.
`pending_return.dart`는 기본 실행이 의도한 실패이고, `--fixed`를 붙이면 같은 요청 ID로
전송한 뒤 완료로 바뀝니다.
