import 'package:flutter/foundation.dart';

import 'loan.dart';
import 'loan_repository.dart';

class LoanListModel extends ChangeNotifier {
  LoanListModel(this._repository);

  final LoanRepository _repository;
  final List<Loan> _loans = [];
  bool _isLoading = true;
  bool _isReturning = false;
  String? _errorMessage;

  List<Loan> get loans => List.unmodifiable(_loans);
  bool get isLoading => _isLoading;
  bool get isReturning => _isReturning;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final loans = await _repository.readActiveLoans();
      _loans
        ..clear()
        ..addAll(loans);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> returnLoan(Loan loan) async {
    if (_isReturning) return;
    _isReturning = true;
    _errorMessage = null;
    // 1장 시작 코드에는 저장 전에 목록이 바뀌는 문제가 있다.
    _loans.remove(loan);
    notifyListeners();

    try {
      await _repository.saveReturn(loan.id);
    } on LoanSaveException {
      _errorMessage = '반납을 저장하지 못했습니다. 다시 시도해 주세요.';
    } finally {
      _isReturning = false;
      notifyListeners();
    }
  }
}
