import '../model/budget.dart';
import '../model/category.dart';
import '../model/product.dart';
import '../model/purchase.dart';
import '../model/wish_item.dart';
import '../model/wish_list.dart';


class ShoppingService {
  final List<Product> products = [];
  final List<Budget> budgets = [];
  final List<WishList> wishLists = [];
  final List<Purchase> purchases = [];

  ShoppingService() {
  
    products.add(Product('Eggs', Category.dairy));
    products.add(Product('Milk', Category.dairy));
    products.add(Product('Fish', Category.fish));
    products.add(Product('Pork', Category.meat));
    products.add(Product('Rice', Category.other));
    products.add(Product('Banana', Category.fruits));
    products.add(Product('Morning glory', Category.vegetables));
    products.add(Product('Water', Category.drinks));
  }



  Product? findProduct(String name) {
    for (int i = 0; i < products.length; i++) {
      if (products[i].name.toLowerCase() == name.trim().toLowerCase()) {
        return products[i];
      }
    }
    return null;
  }

  Product addProduct(String name, Category category) {
    if (findProduct(name) != null) {
      throw ArgumentError('This product already exists');
    }
    Product product = Product(name.trim(), category);
    products.add(product);
    return product;
  }

  void setBudget(double amount, DateTime today) {
    Budget newBudget = Budget(today.year, today.month, amount);
    for (int i = 0; i < budgets.length; i++) {
      if (budgets[i].year == today.year && budgets[i].month == today.month) {
        budgets[i] = newBudget; 
        return;
      }
    }
    budgets.add(newBudget);
  }

 
  double budgetAmount(int year, int month) {
    for (int i = 0; i < budgets.length; i++) {
      if (budgets[i].year == year && budgets[i].month == month) {
        return budgets[i].amount;
      }
    }
    return 0;
  }



  WishList createWishList(String name) {
    for (int i = 0; i < wishLists.length; i++) {
      if (wishLists[i].name.toLowerCase() == name.trim().toLowerCase()) {
        throw ArgumentError('Wish list name already exists');
      }
    }
    WishList newList = WishList(name.trim());
    wishLists.add(newList);
    return newList;
  }


  WishList duplicateWishList(WishList oldList, String newName) {
    WishList newList = createWishList(newName);
    for (int i = 0; i < oldList.items.length; i++) {
      WishItem item = oldList.items[i];
      newList.addItem(item.product, item.plannedQuantity);
    }
    return newList;
  }

  void deleteWishList(WishList list) {
    wishLists.remove(list);
  }


  void startShopping(WishList list) {
    if (list.status != WishListStatus.planning) {
      throw StateError('This list is not in planning');
    }
    if (list.items.isEmpty) {
      throw StateError('Add at least 1 item before shopping');
    }
    list.status = WishListStatus.shopping;
  }


  void backToPlanning(WishList list) {
    if (list.status != WishListStatus.shopping) {
      throw StateError('This list is not in shopping');
    }
    list.status = WishListStatus.planning;
  }

  Purchase buyItem(WishList list, int index, int actualQuantity,
      double unitPrice, DateTime date) {
    if (list.status != WishListStatus.shopping) {
      throw StateError('Tap "Start Shopping" first');
    }
    WishItem item = list.items[index];
    if (item.isBought) {
      throw StateError('This item is already bought');
    }
    Purchase purchase = recordPurchase(item.product, actualQuantity, unitPrice, date);
    item.isBought = true;
    return purchase;
  }


  void finishShopping(WishList list) {
    if (list.status != WishListStatus.shopping) {
      throw StateError('This list is not in shopping');
    }
    list.status = WishListStatus.done;
  }


  Purchase recordPurchase(
      Product product, int actualQuantity, double unitPrice, DateTime date) {
    if (date.isAfter(DateTime.now())) {
      throw ArgumentError('Purchase date cannot be in the future');
    }
    Purchase purchase = Purchase(product, actualQuantity, unitPrice, date);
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
