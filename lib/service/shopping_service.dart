import '../model/budget.dart';
import '../model/product.dart';
import '../model/purchase.dart';
import '../model/wish_list.dart';



class ShoppingService {
  final List<Budget> budgets = [];
  final List<WishList> wishLists = [];
  final List<Purchase> purchases = [];

  void setBudget(int year, int month, double amount) {
    Budget newBudget = Budget(year, month, amount);
    for (int i = 0; i < budgets.length; i++) {
      if (budgets[i].year == year && budgets[i].month == month) {
        budgets[i] = newBudget;
        return;
      }
    }
    budgets.add(newBudget);
  }

  
  WishList createWishList(String name) {
    for (int i = 0; i < wishLists.length; i++) {
      if (wishLists[i].name == name) {
        throw ArgumentError('Wish list name already exists');
      }
    }
    WishList newList = WishList(name);
    wishLists.add(newList);
    return newList;
  }

  void addToWishList(WishList list, Product product, int quantity) {
    list.addItem(product, quantity);
  }

  Purchase markItemAsBought(
    WishList list,
    String productName,
    int actualQuantity,
    double unitPrice,
    DateTime date,
  ) {
    int index = list.findIndex(productName);
    if (index == -1) {
      throw ArgumentError('Item is not in this wish list');
    }
    Product product = list.items[index].product;
    Purchase purchase = recordPurchase(product, actualQuantity, unitPrice, date);
    list.removeItem(productName);
    return purchase;
  }

  
  Purchase recordPurchase(
    Product product,
    int quantity,
    double unitPrice,
    DateTime date,
  ) {
    if (date.isAfter(DateTime.now())) {
      throw ArgumentError('Purchase date cannot be in the future');
    }
    Purchase purchase = Purchase(product, quantity, unitPrice, date);
    purchases.add(purchase);
    return purchase;
  }

 
  List<Purchase> purchasesInMonth(int year, int month) {
    List<Purchase> result = [];
    for (int i = 0; i < purchases.length; i++) {
      if (purchases[i].date.year == year && purchases[i].date.month == month) {
        result.add(purchases[i]);
      }
    }
    return result;
  }
}
