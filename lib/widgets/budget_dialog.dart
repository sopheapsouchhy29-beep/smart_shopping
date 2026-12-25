import 'package:flutter/material.dart';

class BudgetDialog extends StatefulWidget {
  const BudgetDialog({super.key});

  @override
  State<BudgetDialog> createState() => _BudgetDialogState();
}

class _BudgetDialogState extends State<BudgetDialog> {
  final TextEditingController amountController = TextEditingController();
  String errorText = '';

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  void save() {
    double? amount = double.tryParse(amountController.text);
    if (amount == null || amount <= 0) {
      setState(() {
        errorText = 'Budget must be more than 0';
      });
      return;
    }
    Navigator.pop(context, amount);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Set Monthly Budget'),
      content: TextField(
        controller: amountController,
        keyboardType: TextInputType.number,
        autofocus: true,
        decoration: InputDecoration(
          labelText: 'Budget amount (\$) for this month',
          errorText: errorText == '' ? null : errorText,
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(onPressed: save, child: const Text('Save Budget')),
      ],
    );
  }
}
