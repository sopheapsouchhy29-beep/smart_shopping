import 'product.dart';

// A Purchase is what I REALLY bought at the market.
// actualQuantity can be different from plannedQuantity
// (example: I planned 2 fish but I bought 3).
// Only purchases are counted in the monthly budget.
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
