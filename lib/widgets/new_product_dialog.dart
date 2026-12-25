import 'package:flutter/material.dart';

import '../model/category.dart';
import '../model/product.dart';
import '../service/shopping_service.dart';


class NewProductDialog extends StatefulWidget {
  final ShoppingService shopping;

  const NewProductDialog({super.key, required this.shopping});

  @override
  State<NewProductDialog> createState() => _NewProductDialogState();
}

class _NewProductDialogState extends State<NewProductDialog> {
  final TextEditingController nameController = TextEditingController();
  Category selectedCategory = Category.other;
  String errorText = '';

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  void save() {
    String name = nameController.text.trim();
    if (name == '') {
      setState(() {
        errorText = 'Product name cannot be empty';
      });
      return;
    }
    if (widget.shopping.findProduct(name) != null) {
      setState(() {
        errorText = 'This product already exists';
      });
      return;
    }
    Product product = widget.shopping.addProduct(name, selectedCategory);
    Navigator.pop(context, product);
  }

  @override
  Widget build(BuildContext context) {
    List<DropdownMenuItem<Category>> categoryItems = [];
    for (int i = 0; i < Category.values.length; i++) {
      categoryItems.add(DropdownMenuItem(
        value: Category.values[i],
        child: Text(Category.values[i].name),
      ));
    }

    return AlertDialog(
      title: const Text('New Product'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: nameController,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Product name',
              errorText: errorText == '' ? null : errorText,
            ),
          ),
          const SizedBox(height: 12),
          const Text('Category'),
          DropdownButton<Category>(
            isExpanded: true,
            value: selectedCategory,
            items: categoryItems,
            onChanged: (Category? value) {
              if (value != null) {
                setState(() {
                  selectedCategory = value;
                });
              }
            },
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(onPressed: save, child: const Text('Create')),
      ],
    );
  }
}
