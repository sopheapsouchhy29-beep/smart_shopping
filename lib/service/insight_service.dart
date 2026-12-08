import '../model/purchase.dart';
import '../model/wish_list.dart';
import 'shopping_service.dart';

// Smart part: uses real purchase data to make decisions (not just CRUD).

enum BudgetStatus { noBudget, normal, warning, overBudget }

class InsightService {
  final ShoppingService shopping;

  InsightService(this.shopping);

  // STATISTIC: Total money REALLY spent in a month.
  double totalSpending(int year, int month) {
    double total = 0;
    List<Purchase> monthList = shopping.purchasesInMonth(year, month);
    for (int i = 0; i < monthList.length; i++) {
      total = total + monthList[i].totalCost();
    }
    return total;
  }

  // DECISION 1: Budget status (noBudget, normal, warning, overBudget).
  BudgetStatus budgetStatus(int year, int month) {
    double budgetAmount = 0;
    for (int i = 0; i < shopping.budgets.length; i++) {
      if (shopping.budgets[i].year == year && shopping.budgets[i].month == month) {
        budgetAmount = shopping.budgets[i].amount;
      }
    }
    if (budgetAmount == 0) {
      return BudgetStatus.noBudget;
    }

    double spent = totalSpending(year, month);
    double percent = spent / budgetAmount;

    if (percent > 1.0) {
      return BudgetStatus.overBudget; // more than 100%
    }
    if (percent >= 0.8) {
      return BudgetStatus.warning; // 80% to 100%
    }
    return BudgetStatus.normal; // less than 80%
  }

  // DECISION 2: Restock reminder (the Eggs example).
  bool shouldRestock(String productName, DateTime today, WishList activeList) {
    // If product is already on the WishList, do not remind again.
    if (activeList.findIndex(productName) != -1) {
      return false;
    }

    // 1. Collect all dates when we bought this product.
    List<DateTime> dates = [];
    for (int i = 0; i < shopping.purchases.length; i++) {
      if (shopping.purchases[i].product.name == productName) {
        dates.add(shopping.purchases[i].date);
      }
    }

    // 2. Need at least 2 purchases to know the gap.
    if (dates.length < 2) {
      return false;
    }

    // 3. Sort from oldest date to newest date.
    dates.sort();

    // 4. Add up the days between each date.
    int sumOfGaps = 0;
    for (int i = 1; i < dates.length; i++) {
      int gap = dates[i].difference(dates[i - 1]).inDays;
      sumOfGaps = sumOfGaps + gap;
    }

    // 5. Find average days and days since last purchase.
    double averageGap = sumOfGaps / (dates.length - 1);
    DateTime lastDate = dates[dates.length - 1];
    int daysSinceLast = today.difference(lastDate).inDays;

    // 6. Remind if enough days have passed.
    if (daysSinceLast >= averageGap) {
      return true;
    }
    return false;
  }

  // DECISION 3: Month-end spending forecast.
  double forecastMonthEnd(int year, int month, int daysPassed, int daysInMonth) {
    double spentSoFar = totalSpending(year, month);
    double perDay = spentSoFar / daysPassed;
    return perDay * daysInMonth;
  }
}
