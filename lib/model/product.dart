// A product the user can buy. No fake price here!

class Product {
  final String name;
  final String category;

  Product(this.name, this.category) {
    if (name == '') {
      throw ArgumentError('Product name cannot be empty');
    }
    if (category == '') {
      throw ArgumentError('Category cannot be empty');
    }
  }
}
