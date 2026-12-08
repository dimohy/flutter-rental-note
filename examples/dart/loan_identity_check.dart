import 'loan_identity.dart' show readLoanIdentity;

void main() {
  final loan = readLoanIdentity('{"loan_id":"demo-loan-1","revision":2}');
  if (loan.id != 'demo-loan-1' || loan.revision != 2) {
    throw StateError('Expected the original loan ID and revision');
  }
  print('PASS: valid response');

  try {
    readLoanIdentity('{"loan_id":"","revision":2}');
  } on FormatException catch (error) {
    if (error.message != 'Invalid loan_id') rethrow;
    print('PASS: empty loan ID rejected');
    return;
  }
  throw StateError('Expected an empty loan ID to be rejected');
}
