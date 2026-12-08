abstract interface class LoanRepository {
  Future<List<String>> loadActiveLoanIds();
}

final class LoanListModel {
  LoanListModel(this.repository);

  final LoanRepository repository;

  Future<int> countActiveLoans() async {
    final ids = await repository.loadActiveLoanIds();
    return ids.length;
  }
}

final class MemoryLoanRepository implements LoanRepository {
  MemoryLoanRepository(Iterable<String> ids)
    : _ids = List<String>.unmodifiable(ids);

  final List<String> _ids;

  @override
  Future<List<String>> loadActiveLoanIds() async => _ids;
}

Future<void> main() async {
  final oneLoan = LoanListModel(MemoryLoanRepository(['drill']));
  final twoLoans = LoanListModel(MemoryLoanRepository(['drill', 'saw']));

  print(await oneLoan.countActiveLoans());
  print(await twoLoans.countActiveLoans());
}
