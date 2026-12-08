import 'dart:convert';

import 'demo_storage.dart';
import 'loan.dart';
import 'loan_repository.dart';

class DemoLoanRepository implements LoanRepository {
  DemoLoanRepository(this._storage);

  static const _returnedKey = 'rental-note.returned-loans';
  static const _initiallyReturned = ['saw'];
  static const _loans = [
    Loan(id: 'drill', name: '드릴'),
    Loan(id: 'saw', name: '톱'),
  ];

  final DemoStorage _storage;
  bool failBeforeSave = false;

  Future<List<String>> _returnedLoanIds() async {
    final value = await _storage.read(_returnedKey);
    return value == null
        ? _initiallyReturned
        : (jsonDecode(value) as List<Object?>).cast<String>();
  }

  @override
  Future<List<Loan>> readActiveLoans() async {
    final returnedIds = await _returnedLoanIds();
    return _loans.where((loan) => !returnedIds.contains(loan.id)).toList();
  }

  @override
  Future<void> saveReturn(String loanId) async {
    if (failBeforeSave) throw const LoanSaveException();
    final returnedIds = {...await _returnedLoanIds(), loanId};
    await _storage.write(_returnedKey, jsonEncode(returnedIds.toList()));
  }

  Future<void> resetDemo() async {
    await _storage.remove(_returnedKey);
    failBeforeSave = false;
  }
}
