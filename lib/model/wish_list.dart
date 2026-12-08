import 'product.dart';
import 'wish_item.dart';

// Shopping plan before going to the market (NOT counted as spending).
// COMPOSITION: WishList creates and owns its WishItems.

class WishList {
  final String name;
  final List<WishItem> items = [];

  WishList(this.name) {
    if (name == '') {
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
    if (quantity <= 0) {
      throw ArgumentError('Quantity must be more than 0');
    }
    int index = findIndex(product.name);
    if (index != -1) {
      items[index].quantity = items[index].quantity + quantity;
    } else {
      items.add(WishItem(product, quantity));
    }
  }

  void removeItem(String productName) {
    int index = findIndex(productName);
    if (index != -1) {
      items.removeAt(index);
    }
  }
}
