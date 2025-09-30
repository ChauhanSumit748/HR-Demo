import 'package:flutter/material.dart';

class ClaimExpenseScreen extends StatelessWidget {
  const ClaimExpenseScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Claim Expense'),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Add your expense claim form here
          ],
        ),
      ),
    );
  }
} 