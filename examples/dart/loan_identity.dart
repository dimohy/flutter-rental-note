import 'dart:convert';

void main() {
  const inputs = [
    '{"loan_id":"demo-loan-1","returned_at":"2026-12-02T09:00:00+09:00","revision":2}',
    '{"returned_at":"2026-12-02T09:00:00+09:00","revision":2}',
    '{"loan_id":"","returned_at":"2026-12-02T09:00:00+09:00","revision":2}',
  ];
  for (final input in inputs) {
    try {
      final loan = readLoanIdentity(input);
      print('${loan.id} / revision ${loan.revision}');
    } on FormatException catch (error) {
      print(error.message);
    }
  }
}

({String id, int revision}) readLoanIdentity(String input) {
  final json = jsonDecode(input);
  if (json is! Map<String, dynamic>) {
    throw const FormatException('Expected a JSON object');
  }
  final id = json['loan_id'];
  final revision = json['revision'];
  if (id is! String || id.trim().isEmpty) {
    throw const FormatException('Invalid loan_id');
  }
  if (revision is! int) {
    throw const FormatException('Invalid revision');
  }
  return (id: id, revision: revision);
}
