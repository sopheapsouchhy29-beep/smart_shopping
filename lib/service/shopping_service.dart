import '../model/budget.dart';
import '../model/product.dart';
import '../model/purchase.dart';
import '../model/wish_list.dart';

// Basic operations: budgets, wish lists, and real purchases.

class ShoppingService {
  final List<Budget> budgets = [];
  final List<WishList> wishLists = [];
  final List<Purchase> purchases = [];

  // Step 1: Set budget for a month (replaces old budget if same month).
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

  // Step 2: Create a wish list (no duplicate name).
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

  // Multi-entity: uses WishList + Product + WishItem.
  void addToWishList(WishList list, Product product, int quantity) {
    list.addItem(product, quantity);
  }

  // Step 3: Tick item at market, enter real quantity, price, and date.
  // Saves real Purchase to History and removes item from WishList.
  // Multi-entity: uses WishList + WishItem + Product + Purchase.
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

  // Save a real purchase (also used for unplanned items).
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

  // Get all purchases from one month.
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
