import 'category.dart';

class Product {
  final String name;
  final Category category;

  Product(this.name, this.category) {
    if (name.trim() == '') {
      throw ArgumentError('Product name cannot be empty');
    }
  }
}
