class Product {
  final String name;
  final String category;
  final double price;
  Product(this.name, this.category, this.price) {
    if (name.trim().isEmpty) {
      throw ArgumentError('Product name cannot be empty');
    }
    if (price < 0) {
      throw ArgumentError('Price cannot be negative');
    }
  }
}
