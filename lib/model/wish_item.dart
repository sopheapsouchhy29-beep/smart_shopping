import 'product.dart';

class WishItem {
  final Product product;
  int quantity;

  WishItem(this.product, this.quantity) {
    if (quantity <= 0) {
      throw ArgumentError('Quantity must be more than 0');
    }
  }

  double estimatedCost() {
    return quantity * product.price;
  }
}
