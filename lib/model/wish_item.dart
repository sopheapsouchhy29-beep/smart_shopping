import 'product.dart';

// One item in a WishList (example: Fish x 2, no price yet).
// AGGREGATION: WishItem uses a Product, and Product lives on its own.

class WishItem {
  final Product product;
  int quantity;

  WishItem(this.product, this.quantity) {
    if (quantity <= 0) {
      throw ArgumentError('Quantity must be more than 0');
    }
  }
}
