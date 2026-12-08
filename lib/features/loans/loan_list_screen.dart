import 'package:flutter/material.dart';

import 'demo_loan_repository.dart';
import 'loan_detail_screen.dart';
import 'loan_list_model.dart';

class LoanListScreen extends StatelessWidget {
  const LoanListScreen({required this.model, required this.demo, super.key});

  final LoanListModel model;
  final DemoLoanRepository demo;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: model,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: const Text('대여 노트')),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    '대여 중',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 12),
                  if (model.isLoading)
                    const LinearProgressIndicator()
                  else if (model.loans.isEmpty)
                    const Text('대여 중인 물품이 없습니다.')
                  else
                    for (final loan in model.loans)
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.handyman_outlined),
                          title: Text(loan.name),
                          trailing: TextButton(
                            onPressed: () => Navigator.of(context).push<void>(
                              MaterialPageRoute(
                                builder: (context) => LoanDetailScreen(
                                  loan: loan,
                                  model: model,
                                  demo: demo,
                                ),
                              ),
                            ),
                            child: const Text('상세 보기'),
                          ),
                        ),
                      ),
                  const SizedBox(height: 20),
                  OutlinedButton(
                    onPressed: model.isLoading
                        ? null
                        : () async {
                            await demo.resetDemo();
                            await model.load();
                          },
                    child: const Text('실습 데이터 초기화'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
