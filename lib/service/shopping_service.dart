import '../model/product.dart';
import '../model/purchase.dart';
import '../model/wish_list.dart';

// The BASIC operations (save and read data).

class ShoppingService {
  final List<WishList> wishLists = [];
  final List<Purchase> purchases = [];

  WishList createWishList(String name) {
    if (name.trim().isEmpty) {
      throw ArgumentError('Wish list name cannot be empty');
    }
    for (final list in wishLists) {
      if (list.name == name) {
        throw ArgumentError('A wish list with this name already exists');
      }
    }
    final newList = WishList(name);
    wishLists.add(newList);
    return newList;
  }

  // Uses MANY entities: WishList + Product + WishItem
  void addToWishList(WishList list, Product product, int quantity) {
    if (quantity <= 0) {
      throw ArgumentError('Quantity must be more than 0');
    }
    list.addItem(product, quantity);
  }

  Purchase recordPurchase(
      Product product, int quantity, double price, DateTime date) {
    if (date.isAfter(DateTime.now())) {
      throw ArgumentError('Purchase date cannot be in the future');
    }
    final purchase = Purchase(product, quantity, price, date);
    purchases.add(purchase);
    return purchase;
  }

  List<Purchase> purchasesInMonth(int year, int month) {
    final result = <Purchase>[];
    for (final p in purchases) {
      if (p.date.year == year && p.date.month == month) {
        result.add(p);
      }
    }
    return result;
  }
}
