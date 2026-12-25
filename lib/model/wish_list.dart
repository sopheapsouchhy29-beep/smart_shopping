import 'product.dart';
import 'wish_item.dart';


enum WishListStatus { planning, shopping, done }

class WishList {
  final String name;
  final List<WishItem> items = [];
  WishListStatus status = WishListStatus.planning;

  WishList(this.name) {
    if (name.trim() == '') {
      throw ArgumentError('Wish list name cannot be empty');
    }
  }

 
  int findIndex(String productName) {
    for (int i = 0; i < items.length; i++) {
      if (items[i].product.name == productName) {
        return i;
      }
    }
    return -1;
  }


  void addItem(Product product, int quantity) {
    if (status != WishListStatus.planning) {
      throw StateError('You can only add items while planning');
    }
    if (quantity <= 0) {
      throw ArgumentError('Quantity must be more than 0');
    }
    int index = findIndex(product.name);
    if (index != -1) {
      items[index].plannedQuantity = items[index].plannedQuantity + quantity;
    } else {
      items.add(WishItem(product, quantity));
    }
  }

  
  void editItem(int index, Product product, int quantity) {
    if (status != WishListStatus.planning) {
      throw StateError('You can only edit items while planning');
    }
    if (quantity <= 0) {
      throw ArgumentError('Quantity must be more than 0');
    }
    int sameIndex = findIndex(product.name);
    if (sameIndex != -1 && sameIndex != index) {
      throw ArgumentError('This product is already in the list');
    }
    items[index].product = product;
    items[index].plannedQuantity = quantity;
  }

  void removeItem(int index) {
    if (status != WishListStatus.planning) {
      throw StateError('You can only remove items while planning');
    }
    items.removeAt(index);
  }


  int boughtCount() {
    int count = 0;
    for (int i = 0; i < items.length; i++) {
      if (items[i].isBought) {
        count = count + 1;
      }
    }
    return count;
  }
}
