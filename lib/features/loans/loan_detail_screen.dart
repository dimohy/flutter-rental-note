import 'package:flutter/material.dart';

import 'demo_loan_repository.dart';
import 'loan.dart';
import 'loan_list_model.dart';

class LoanDetailScreen extends StatefulWidget {
  const LoanDetailScreen({
    required this.loan,
    required this.model,
    required this.demo,
    super.key,
  });

  final Loan loan;
  final LoanListModel model;
  final DemoLoanRepository demo;

  @override
  State<LoanDetailScreen> createState() => _LoanDetailScreenState();
}

class _LoanDetailScreenState extends State<LoanDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.model,
      builder: (context, _) {
        final model = widget.model;
        final message = model.errorMessage;
        return Scaffold(
          appBar: AppBar(title: Text(widget.loan.name)),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const Text('대여 중'),
                    SwitchListTile(
                      title: const Text('저장 실패 재현'),
                      subtitle: const Text('저장하기 전에 실습용 오류를 냅니다.'),
                      value: widget.demo.failBeforeSave,
                      onChanged: model.isReturning
                          ? null
                          : (value) => setState(
                              () => widget.demo.failBeforeSave = value,
                            ),
                    ),
                    if (message != null)
                      Semantics(liveRegion: true, child: Text(message)),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: model.isReturning ? null : _returnLoan,
                      child: const Text('반납'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _returnLoan() async {
    final model = widget.model;
    await model.returnLoan(widget.loan);
    if (!mounted || model.errorMessage != null) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(const SnackBar(content: Text('반납 완료')));
  }
}
