import 'product.dart';

class Purchase {
  final Product product;
  final int actualQuantity;
  final double unitPrice;
  final DateTime date;

  Purchase(this.product, this.actualQuantity, this.unitPrice, this.date) {
    if (actualQuantity <= 0) {
      throw ArgumentError('Quantity must be more than 0');
    }
    if (unitPrice < 0) {
      throw ArgumentError('Price cannot be negative');
    }
  }

  double totalCost() {
    return actualQuantity * unitPrice;
  }
}
