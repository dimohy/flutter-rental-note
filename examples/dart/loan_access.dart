bool canReadLoan(String signedInAccount, String loanOwner) {
  return signedInAccount == loanOwner;
}

void main() {
  const current = 'demo-a';
  if (!canReadLoan(current, 'demo-a')) {
    throw StateError('자기 기록을 읽을 수 있어야 합니다.');
  }
  if (canReadLoan(current, 'demo-b')) {
    throw StateError('다른 계정의 기록을 읽도록 허용했습니다.');
  }
  print('자기 기록: 허용');
  print('다른 계정 기록: 거부');
}
