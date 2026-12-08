String offlineMessage(List<String>? cachedLoans) {
  if (cachedLoans == null) return '지금은 대여 목록을 불러올 수 없습니다.';
  if (cachedLoans.isEmpty) return '마지막으로 확인한 대여 기록이 없습니다.';
  return cachedLoans.join(', ');
}

void main() {
  final states = <List<String>?>[
    ['드릴'],
    [],
    null,
  ];
  for (final state in states) {
    print(offlineMessage(state));
  }
}
