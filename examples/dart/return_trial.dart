void main(List<String> args) {
  var savedAsReturned = false;
  var visibleInList = true;
  final waitForSave = args.contains('--fixed');

  bool saveReturn(bool fail) {
    if (fail) return false;
    savedAsReturned = true;
    return true;
  }

  void tapReturn({required bool fail}) {
    if (!waitForSave) visibleInList = false;
    if (saveReturn(fail)) {
      visibleInList = false;
    } else {
      print('저장 실패. 다시 시도할 수 있습니다.');
    }
  }

  tapReturn(fail: true);
  print('저장 실패 뒤 목록에 드릴: ${visibleInList ? "있음" : "없음"}');
  if (!visibleInList || savedAsReturned) {
    throw StateError('실패한 반납은 목록에 남겨야 합니다.');
  }

  tapReturn(fail: false);
  print('재시도 뒤 저장된 반납: ${savedAsReturned ? "있음" : "없음"}');
  if (!savedAsReturned || visibleInList) {
    throw StateError('반납이 저장된 뒤 목록에서 빼야 합니다.');
  }

  final visibleAfterReload = !savedAsReturned;
  print('저장 상태로 목록을 다시 만들면 드릴: ${visibleAfterReload ? "있음" : "없음"}');
}
