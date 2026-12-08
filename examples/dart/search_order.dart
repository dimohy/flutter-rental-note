import 'dart:async';

Future<void> exercise({
  required bool oldRequestFails,
  required bool allowOldResponse,
}) async {
  var latest = 0;
  var result = '';
  var message = '';
  final first = Completer<String>();
  final second = Completer<String>();

  Future<void> search(Future<String> response) async {
    final request = ++latest;
    try {
      final value = await response;
      if (allowOldResponse || request == latest) result = value;
    } on StateError {
      if (allowOldResponse || request == latest) message = '검색 실패';
    }
  }

  final oldSearch = search(first.future);
  final newSearch = search(second.future);
  second.complete('드릴');
  await newSearch;
  if (oldRequestFails) {
    first.completeError(StateError('드 검색 실패'));
  } else {
    first.complete('드라이버');
  }
  await oldSearch;
  if (result != '드릴' || message.isNotEmpty) {
    print('최신 검색 결과여야 할 화면: $result');
    throw StateError('이전 응답이 최신 검색 결과를 바꿨습니다.');
  }
  print(oldRequestFails ? '늦은 실패: 드릴 유지' : '늦은 성공: 드릴 유지');
}

Future<void> main(List<String> arguments) async {
  final allowOldResponse = arguments.contains('--baseline');
  await exercise(oldRequestFails: false, allowOldResponse: allowOldResponse);
  await exercise(oldRequestFails: true, allowOldResponse: allowOldResponse);
}
