import 'product.dart';

// One line in a wish list: what I PLAN to buy at home.
// plannedQuantity = how many I plan to buy (no price yet).
// isBought becomes true when I buy it at the market.
class WishItem {
  Product product;
  int plannedQuantity;
  bool isBought = false;

  WishItem(this.product, this.plannedQuantity) {
    if (plannedQuantity <= 0) {
      throw ArgumentError('Quantity must be more than 0');
    }
  }
}
