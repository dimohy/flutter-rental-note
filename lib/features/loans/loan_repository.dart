import 'loan.dart';

abstract interface class LoanRepository {
  Future<List<Loan>> readActiveLoans();
  Future<void> saveReturn(String loanId);
}

/// 반납 기록을 저장하기 전에 요청이 거절됐음을 나타낸다.
class LoanSaveException implements Exception {
  const LoanSaveException();
}
