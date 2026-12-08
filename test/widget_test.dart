import 'package:flutter_test/flutter_test.dart';
import 'package:rental_note/features/loans/loan.dart';
import 'package:rental_note/features/loans/loan_list_model.dart';
import 'package:rental_note/features/loans/loan_repository.dart';

class MemoryLoanRepository implements LoanRepository {
  static const drill = Loan(id: 'drill', name: '드릴');
  bool failBeforeSave = false;
  bool returned = false;

  @override
  Future<List<Loan>> readActiveLoans() async => returned ? [] : [drill];

  @override
  Future<void> saveReturn(String loanId) async {
    if (failBeforeSave) throw const LoanSaveException();
    returned = true;
  }
}

void main() {
  const requireFixedBehavior = bool.fromEnvironment('VERIFY_CHAPTER_01');

  test('1장 인수 조건: 실패 안내와 목록을 확인한 뒤 재시도가 된다', () async {
    final repository = MemoryLoanRepository()..failBeforeSave = true;
    final model = LoanListModel(repository);
    addTearDown(model.dispose);
    await model.load();

    await model.returnLoan(MemoryLoanRepository.drill);
    expect(repository.returned, isFalse);
    expect(model.errorMessage, '반납을 저장하지 못했습니다. 다시 시도해 주세요.');
    expect(
      model.loans.map((loan) => loan.name),
      requireFixedBehavior ? ['드릴'] : isEmpty,
      reason: requireFixedBehavior
          ? '저장에 실패하면 드릴이 목록에 남아야 합니다.'
          : '시작 버전은 목록에서 먼저 빼는 동작을 재현합니다.',
    );

    repository.failBeforeSave = false;
    await model.returnLoan(MemoryLoanRepository.drill);
    expect(model.loans, isEmpty);
    expect(repository.returned, isTrue);

    final reopened = LoanListModel(repository);
    addTearDown(reopened.dispose);
    await reopened.load();
    expect(reopened.loans, isEmpty);
  });
}
