import 'package:flutter/material.dart';

import '../model/product.dart';
import '../model/wish_item.dart';
import '../service/shopping_service.dart';
import 'new_product_dialog.dart';


class ItemFormDialog extends StatefulWidget {
  final ShoppingService shopping;
  final WishItem? editItem;

  const ItemFormDialog({super.key, required this.shopping, this.editItem});

  @override
  State<ItemFormDialog> createState() => _ItemFormDialogState();
}

class _ItemFormDialogState extends State<ItemFormDialog> {
  final TextEditingController quantityController = TextEditingController(text: '1');
  Product? selectedProduct;
  String errorText = '';

  @override
  void initState() {
    super.initState();
    WishItem? item = widget.editItem;
    if (item != null) {
      selectedProduct = item.product;
      quantityController.text = item.plannedQuantity.toString();
    }
  }

  @override
  void dispose() {
    quantityController.dispose();
    super.dispose();
  }

  // Create a new product (like creating a new Gmail label).
  void createNewProduct() async {
    Product? product = await showDialog<Product>(
      context: context,
      builder: (context) => NewProductDialog(shopping: widget.shopping),
    );
    if (product != null) {
      setState(() {
        selectedProduct = product;
      });
    }
  }

  void save() {
    Product? product = selectedProduct;
    if (product == null) {
      setState(() {
        errorText = 'Please select a product';
      });
      return;
    }
    int? quantity = int.tryParse(quantityController.text);
    if (quantity == null || quantity <= 0) {
      setState(() {
        errorText = 'Quantity must be more than 0';
      });
      return;
    }
    Navigator.pop(context, WishItem(product, quantity));
  }

  @override
  Widget build(BuildContext context) {
    bool isEdit = widget.editItem != null;

    List<DropdownMenuItem<Product>> productItems = [];
    for (int i = 0; i < widget.shopping.products.length; i++) {
      Product p = widget.shopping.products[i];
      productItems.add(DropdownMenuItem(
        value: p,
        child: Text('${p.name} (${p.category.name})'),
      ));
    }

    return AlertDialog(
      title: Text(isEdit ? 'Edit Item' : 'Add Item'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Product'),
          DropdownButton<Product>(
            isExpanded: true,
            hint: const Text('Select a product'),
            value: selectedProduct,
            items: productItems,
            onChanged: (Product? value) {
              setState(() {
                selectedProduct = value;
              });
            },
          ),
          TextButton.icon(
            onPressed: createNewProduct,
            icon: const Icon(Icons.add),
            label: const Text('New product'),
          ),
          TextField(
            controller: quantityController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Planned quantity'),
          ),
          const SizedBox(height: 8),
          const Text(
            'The real price is entered later, at the market.',
            style: TextStyle(color: Colors.grey),
          ),
          if (errorText != '')
            Text(errorText, style: const TextStyle(color: Colors.red)),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(onPressed: save, child: Text(isEdit ? 'Save' : 'Add to List')),
      ],
    );
  }
}
