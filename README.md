# 대여 노트

『AI Agent와 함께하는 Flutter 앱프로그래밍』 독자용 실습 앱입니다.
가상의 공구 작업실에서 대여 중인 드릴을 확인하고, 연결이 끊기거나 응답을 받지 못해도 반납을 끝낼 수 있게 앱을 다듬습니다.

| 시작할 때 | 받는 곳 | 확인할 내용 |
| --- | --- | --- |
| 응용편을 처음 읽을 때 | [start](https://github.com/dimohy/flutter-rental-note/tree/start) · [시작 ZIP](https://github.com/dimohy/flutter-rental-note/archive/refs/tags/start.zip) | 대여 목록을 열고, 1장 문제가 재현되는 조건을 확인합니다. |
| 1장 수정과 비교할 때 | [ch01-fixed](https://github.com/dimohy/flutter-rental-note/tree/ch01-fixed) · [수정 전후 비교](https://github.com/dimohy/flutter-rental-note/compare/start...ch01-fixed) | 저장 성공 뒤에만 목록이 바뀌는지 같은 테스트로 확인합니다. |
| 전체 워크플로우를 확인할 때 | [workflow](https://github.com/dimohy/flutter-rental-note/tree/workflow) | 오프라인 반납, 재실행, 응답 유실, 같은 요청 ID 재시도를 시험합니다. |

기초편은 읽지 않아도 됩니다. 시작 버전에서 앱을 실행하고 PRD를 작성한 뒤, 독자가 정한 인수 조건을 Agent와 함께 코드와 테스트에 반영합니다. 비교본에는 [PRD](PRD.md), [AGENTS.md](AGENTS.md), [Effective Dart 스킬](.agents/skills/effective-dart/SKILL.md), [설계 원칙 스킬](.agents/skills/design-principles/SKILL.md), [변경 검증 워크플로우](docs/workflows/verify-change.md)가 있습니다.

## 처음 실행하기

Flutter 3.44.7과 Dart 3.12.2를 기준으로 Chrome에서 확인했습니다. Dart는 Flutter SDK에 포함됩니다. Git을 쓰지 않으면 시작 ZIP을 풀고 pubspec.yaml이 있는 폴더에서 `flutter pub get`부터 실행합니다.

```sh
git clone --branch start https://github.com/dimohy/flutter-rental-note.git
cd flutter-rental-note
git switch -c my-rental-note
flutter pub get
flutter devices
flutter run -d chrome --web-port=7357
```

1. **실습 데이터 초기화**를 눌러 드릴 한 건을 준비합니다.
2. 드릴의 **상세 보기**에서 **저장 실패 재현**을 켜고 **반납**을 누릅니다.
3. 실패 안내를 본 뒤 대여 목록으로 돌아옵니다. 시작 버전에서는 저장에 실패했어도 드릴이 사라집니다. 앱을 새로 열면 저장 데이터를 읽어 드릴이 돌아옵니다.
4. 표에 있는 1장 수정본과 코드 및 테스트 결과를 비교합니다. 같은 주소에서 브라우저를 다시 열면 같은 실습 데이터를 읽습니다.

```sh
flutter test --dart-define=VERIFY_CHAPTER_01=true
```

## 종합 실습

`workflow` 태그를 선택합니다. 변경을 진행하는 브랜치가 있다면 작업을 저장한 뒤 비교본을 확인합니다.

```sh
git fetch origin --tags
git switch -c my-workflow workflow
flutter pub get
dart run tool/verify_change.dart capstone
flutter run -d chrome --web-port=7357 -t lib/main_capstone.dart
```

1. 실습 데이터를 초기화하고 **연결됨**을 끈 뒤 **반납**을 누릅니다. 전송 대기와 요청 ID를 확인합니다.
2. 같은 주소에서 앱을 다시 엽니다. 전송 대기와 처음의 요청 ID가 남아 있는지 봅니다.
3. **저장 후 첫 응답 끊기**를 켜고 **다시 보내기**를 누릅니다. 처리 확인 중을 표시하고 가상 서버 반납 기록은 한 건입니다.
4. 다시 누릅니다. 앞과 같은 ID가 두 번 보이고, 반납 완료와 서버 기록 한 건을 확인합니다.

가상 서버는 앱의 대기 상태와 구분된 저장소에서 동작하는 테스트 대역입니다. 이 실습을 위해 별도의 HTTP 서버를 설치할 필요가 없습니다.

## 짧은 예제

- [Dart 실습](examples/dart) · 1장의 `return_trial.dart`와 6장의 `pending_return.dart`는 기본 실행에서 의도한 오류가 나며 `--fixed`를 붙이면 통과합니다. 5장의 JSON 자료도 이 폴더에 있습니다.
- [Flutter 상태 예제](examples/flutter/return_status_demo.dart) · `flutter run -d chrome -t examples/flutter/return_status_demo.dart`를 실행하면 버튼 입력으로 화면 문구가 바뀌는 것을 확인할 수 있습니다.

## 4장과 12·13장의 예제

[ui-labs](https://github.com/dimohy/flutter-rental-note/tree/ui-labs)에는 너비를 바꾸는 실습과 언어·테마 바꾸기 실습을 위한 같은 화면이 들어 있습니다.

```sh
flutter pub get
flutter gen-l10n
flutter run -d chrome -t lib/main_adaptive.dart
```

드릴을 선택하고 **반납 요청 저장**을 누릅니다. 창 너비를 650 논리 픽셀 전후로 바꿔 선택과 전송 대기 문구가 남는지 봅니다. 상단의 지구본과 테마 버튼을 눌러 두 언어와 두 테마에서 같은 상태가 표시되는지 확인합니다.

4장은 `examples/dart`에서 `dart search_order.dart --baseline`을 실행하면 늦은 응답이 화면을 바꾸는 문제가 재현됩니다. 인자 없이 실행하면 늦은 성공과 실패 모두에서 드릴이 유지됩니다.
