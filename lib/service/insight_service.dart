import '../model/product.dart';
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
    double budgetAmount = shopping.budgetAmount(year, month);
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


  bool isOnOpenList(String productName) {
    for (int i = 0; i < shopping.wishLists.length; i++) {
      WishList list = shopping.wishLists[i];
      if (list.status != WishListStatus.done) {
        int index = list.findIndex(productName);
        if (index != -1 && list.items[index].isBought == false) {
          return true;
        }
      }
    }
    return false;
  }

  
  bool shouldRestock(String productName, DateTime today) {
    if (isOnOpenList(productName)) {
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

  
  List<Product> restockList(DateTime today) {
    List<Product> result = [];
    for (int i = 0; i < shopping.products.length; i++) {
      if (shouldRestock(shopping.products[i].name, today)) {
        result.add(shopping.products[i]);
      }
    }
    return result;
  }
}
