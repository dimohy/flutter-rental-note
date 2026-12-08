void main(List<String> args) {
  final saveTogether = args.contains('--fixed');
  var screen = '대여 중';
  final outbox = <String>[];
  const operationId = 'op-1';

  void tapReturnOffline() {
    screen = '전송 대기';
    if (!saveTogether) return;
    outbox.add(operationId);
  }

  tapReturnOffline();
  print('앱을 다시 연 뒤 화면: $screen, 대기 항목: ${outbox.length}개');
  if (screen == '전송 대기' && outbox.isEmpty) {
    throw StateError('화면은 전송 대기인데 다시 보낼 항목이 없습니다.');
  }
  print('연결 복구 뒤 보낸 요청 ID: ${outbox.join(', ')}');
  outbox.clear();
  screen = '반납 완료';
  print('서버 확인 뒤 화면: $screen');
}
