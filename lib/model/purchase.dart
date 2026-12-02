import 'product.dart';

class Purchase {
  final Product product;
  final int quantity;
  final double price;
  final DateTime date;

  Purchase(this.product, this.quantity, this.price, this.date) {
    if (quantity <= 0) {
      throw ArgumentError('Quantity must be more than 0');
    }
    if (price < 0) {
      throw ArgumentError('Price cannot be negative');
    }
  }

  double totalCost() {
    return quantity * price;
  }
}
