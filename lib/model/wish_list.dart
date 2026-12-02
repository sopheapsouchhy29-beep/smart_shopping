import 'product.dart';
import 'wish_item.dart';

class WishList {
  final String name;
  final List<WishItem> items = [];

  WishList(this.name);

  void addItem(Product product, int quantity) {
    for (final item in items) {
      if (item.product.name == product.name) {
        item.quantity += quantity;
        return;
      }
    }

    items.add(WishItem(product, quantity));
  }

  double estimatedTotal() {
    double total = 0;
    for (final item in items) {
      total += item.estimatedCost();
    }
    return total;
  }
}
