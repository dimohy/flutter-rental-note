import 'package:flutter/material.dart';

import 'features/loans/demo_loan_repository.dart';
import 'features/loans/demo_storage.dart';
import 'features/loans/loan_list_model.dart';
import 'features/loans/loan_list_screen.dart';

void main() {
  runApp(RentalNoteApp(repository: DemoLoanRepository(createDemoStorage())));
}

class RentalNoteApp extends StatefulWidget {
  const RentalNoteApp({required this.repository, super.key});

  final DemoLoanRepository repository;

  @override
  State<RentalNoteApp> createState() => _RentalNoteAppState();
}

class _RentalNoteAppState extends State<RentalNoteApp> {
  late final LoanListModel _model;

  @override
  void initState() {
    super.initState();
    _model = LoanListModel(widget.repository)..load();
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '대여 노트',
      theme: ThemeData(colorSchemeSeed: const Color(0xFF175E51)),
      home: LoanListScreen(model: _model, demo: widget.repository),
    );
  }
}
