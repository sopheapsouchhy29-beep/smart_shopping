import '../model/purchase.dart';
import '../model/wish_list.dart';
import 'shopping_service.dart';



enum BudgetStatus { noBudget, normal, warning, overBudget }

class InsightService {
  final ShoppingService shopping;

  InsightService(this.shopping);

 
  double totalSpending(int year, int month) {
    double total = 0;
    List<Purchase> monthList = shopping.purchasesInMonth(year, month);
    for (int i = 0; i < monthList.length; i++) {
      total = total + monthList[i].totalCost();
    }
    return total;
  }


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
      return BudgetStatus.overBudget; 
    }
    if (percent >= 0.8) {
      return BudgetStatus.warning; 
    }
    return BudgetStatus.normal; 
  }


  bool shouldRestock(String productName, DateTime today, WishList activeList) {
    if (activeList.findIndex(productName) != -1) {
      return false;
    }

 
    List<DateTime> dates = [];
    for (int i = 0; i < shopping.purchases.length; i++) {
      if (shopping.purchases[i].product.name == productName) {
        dates.add(shopping.purchases[i].date);
      }
    }

    if (dates.length < 2) {
      return false;
    }

    dates.sort();

    int sumOfGaps = 0;
    for (int i = 1; i < dates.length; i++) {
      int gap = dates[i].difference(dates[i - 1]).inDays;
      sumOfGaps = sumOfGaps + gap;
    }
    double averageGap = sumOfGaps / (dates.length - 1);
    DateTime lastDate = dates[dates.length - 1];
    int daysSinceLast = today.difference(lastDate).inDays;

    if (daysSinceLast >= averageGap) {
      return true;
    }
    return false;
  }


  double forecastMonthEnd(int year, int month, int daysPassed, int daysInMonth) {
    double spentSoFar = totalSpending(year, month);
    double perDay = spentSoFar / daysPassed;
    return perDay * daysInMonth;
  }
}
