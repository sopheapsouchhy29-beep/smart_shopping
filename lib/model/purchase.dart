import 'product.dart';

// What the user REALLY bought at the market (ONLY this counts as spending).
// AGGREGATION: Purchase uses a Product.

class Purchase {
  final Product product;
  final int quantity;
  final double unitPrice; // real price for 1 item
  final DateTime date;

  Purchase(this.product, this.quantity, this.unitPrice, this.date) {
    if (quantity <= 0) {
      throw ArgumentError('Quantity must be more than 0');
    }
    if (unitPrice < 0) {
      throw ArgumentError('Price cannot be negative');
    }
  }

  double totalCost() {
    return quantity * unitPrice;
  }
}
