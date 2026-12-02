import '../model/budget.dart';
import 'shopping_service.dart';

enum BudgetStatus { normal, warning, overBudget }

class InsightService {
  final ShoppingService shopping;

  InsightService(this.shopping);

  double totalSpending(int year, int month) {
    double total = 0;
    for (final p in shopping.purchasesInMonth(year, month)) {
      total += p.totalCost();
    }
    return total;
  }

  BudgetStatus budgetStatus(Budget budget) {
    final spent = totalSpending(budget.year, budget.month);
    final percent = spent / budget.amount;

    if (percent > 1.0) {
      return BudgetStatus.overBudget;
    }
    if (percent >= 0.8) {
      return BudgetStatus.warning; // 80% to 100%
    }
    return BudgetStatus.normal; // less than 80%
  }

  bool shouldRestock(String productName, DateTime today) {
    // 1. Get all dates when I bought this product
    final dates = <DateTime>[];
    for (final p in shopping.purchases) {
      if (p.product.name == productName) {
        dates.add(p.date);
      }
    }

    // 2. Not enough data -> no decision
    if (dates.length < 2) {
      return false;
    }

    // Sort from oldest to newest
    dates.sort();

    // 3. Days between each date
    int sumOfGaps = 0;
    for (int i = 1; i < dates.length; i++) {
      sumOfGaps += dates[i].difference(dates[i - 1]).inDays;
    }

    // 4. Average gap
    final averageGap = sumOfGaps / (dates.length - 1);

    // 5. Days since the last purchase
    final daysSinceLast = today.difference(dates.last).inDays;

    // 6. Decision
    return daysSinceLast >= averageGap;
  }

  // DECISION 3: month-end forecast
  double forecastMonthEnd(int year, int month, DateTime today) {
    final spentSoFar = totalSpending(year, month);
    final daysPassed = today.day;
    final daysInMonth = DateTime(
      year,
      month + 1,
      0,
    ).day; // day 0 of next month = last day
    return spentSoFar / daysPassed * daysInMonth;
  }
}
