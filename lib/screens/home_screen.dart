import 'package:flutter/material.dart';

import '../model/product.dart';
import '../model/wish_list.dart';
import '../service/insight_service.dart';
import '../service/shopping_service.dart';
import '../widgets/budget_dialog.dart';

const List<String> monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June', 'July',
  'August', 'September', 'October', 'November', 'December',
];

class HomeScreen extends StatefulWidget {
  final ShoppingService shopping;
  final InsightService insight;

  const HomeScreen({super.key, required this.shopping, required this.insight});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  void openBudgetDialog() async {
    double? amount = await showDialog<double>(
      context: context,
      builder: (context) => const BudgetDialog(),
    );
    if (amount != null) {
      setState(() {
        widget.shopping.setBudget(amount, DateTime.now());
      });
    }
  }

  void addReminderToList(Product product) {
    WishList? target;
    for (int i = 0; i < widget.shopping.wishLists.length; i++) {
      if (widget.shopping.wishLists[i].status == WishListStatus.planning) {
        target = widget.shopping.wishLists[i];
        break;
      }
    }

    if (target == null) {
      DateTime now = DateTime.now();
      String name = 'Restock ${now.day}/${now.month} ${now.hour}:${now.minute}';
      target = widget.shopping.createWishList(name);
    }

    setState(() {
      target!.addItem(product, 1);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${product.name} added to "${target.name}"')),
    );
  }

  @override
  Widget build(BuildContext context) {
    DateTime today = DateTime.now();
    List<Product> reminders = widget.insight.restockList(today);

    return Scaffold(
      appBar: AppBar(title: const Text('Smart Shopping')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          buildBudgetCard(today),
          const SizedBox(height: 24),
          const Text(
            'RESTOCK REMINDER',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          if (reminders.isEmpty)
            const Card(
              child: ListTile(
                title: Text('No reminders right now'),
                subtitle: Text('Items you buy regularly will appear here'),
              ),
            ),
          for (int i = 0; i < reminders.length; i++)
            Card(
              child: ListTile(
                leading: const Icon(Icons.notifications_active, color: Colors.orange),
                title: Text(reminders[i].name),
                subtitle: Text('Time to buy again (${reminders[i].category.name})'),
                trailing: ElevatedButton(
                  onPressed: () => addReminderToList(reminders[i]),
                  child: const Text('+ Add'),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // The budget card has 4 states: noBudget, normal, warning, overBudget.
  Widget buildBudgetCard(DateTime today) {
    String title = '${monthNames[today.month - 1]} ${today.year} Budget';
    double spent = widget.insight.totalSpending(today.year, today.month);
    double budget = widget.shopping.budgetAmount(today.year, today.month);
    BudgetStatus status = widget.insight.budgetStatus(today.year, today.month);

    if (status == BudgetStatus.noBudget) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Set Monthly Budget',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text('No budget set yet  •  Spent: \$${spent.toStringAsFixed(2)}'),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: openBudgetDialog,
                  child: const Text('Set Monthly Budget'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    double percent = spent / budget;
    double left = budget - spent;
    Color color = Colors.green;
    String message = '';

    if (status == BudgetStatus.warning) {
      color = Colors.orange;
      message = 'WARNING: you used 80% of your budget';
    } else if (status == BudgetStatus.overBudget) {
      color = Colors.red;
      message = 'OVER BUDGET!';
    }

    double barValue = percent;
    if (barValue > 1) {
      barValue = 1;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(
              'Spent \$${spent.toStringAsFixed(2)} of \$${budget.toStringAsFixed(2)}'
              '  (Left: \$${left.toStringAsFixed(2)})',
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: barValue, color: color, minHeight: 10),
            Text('${(percent * 100).toStringAsFixed(0)}% used'),
            if (message != '')
              Text(message, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: openBudgetDialog,
                child: const Text('Edit Budget'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
