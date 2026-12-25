import 'product.dart';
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
