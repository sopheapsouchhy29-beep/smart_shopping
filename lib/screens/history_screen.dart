import 'package:flutter/material.dart';

import '../model/purchase.dart';
import '../service/insight_service.dart';
import '../service/shopping_service.dart';
import 'home_screen.dart';


class HistoryScreen extends StatelessWidget {
  final ShoppingService shopping;
  final InsightService insight;

  const HistoryScreen({super.key, required this.shopping, required this.insight});

  @override
  Widget build(BuildContext context) {
    DateTime today = DateTime.now();
    List<Purchase> monthList = shopping.purchasesInMonth(today.year, today.month);
    double total = insight.totalSpending(today.year, today.month);

    List<Widget> rows = [];
    for (int i = monthList.length - 1; i >= 0; i--) {
      Purchase p = monthList[i];
      rows.add(Card(
        child: ListTile(
          title: Text(p.product.name),
          subtitle: Text('${p.date.day}/${p.date.month}/${p.date.year}  •  '
              '${p.actualQuantity} x \$${p.unitPrice.toStringAsFixed(2)}'),
          trailing: Text('\$${p.totalCost().toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
      ));
    }

    return Scaffold(
      appBar: AppBar(title: Text('History - ${monthNames[today.month - 1]} ${today.year}')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Total spent this month: \$${total.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: rows.isEmpty
                ? const Center(child: Text('No purchases this month yet'))
                : ListView(padding: const EdgeInsets.all(12), children: rows),
          ),
        ],
      ),
    );
  }
}
