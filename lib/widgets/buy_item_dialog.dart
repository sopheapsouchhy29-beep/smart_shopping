import 'package:flutter/material.dart';

import '../model/wish_item.dart';
import '../model/wish_list.dart';
import '../service/shopping_service.dart';


class BuyItemDialog extends StatefulWidget {
  final ShoppingService shopping;
  final WishList list;
  final int index;

  const BuyItemDialog({
    super.key,
    required this.shopping,
    required this.list,
    required this.index,
  });

  @override
  State<BuyItemDialog> createState() => _BuyItemDialogState();
}

class _BuyItemDialogState extends State<BuyItemDialog> {
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  String errorText = '';

  @override
  void initState() {
    super.initState();
    WishItem item = widget.list.items[widget.index];
    quantityController.text = item.plannedQuantity.toString();
  }

  @override
  void dispose() {
    quantityController.dispose();
    priceController.dispose();
    super.dispose();
  }

  void save() {
    int? quantity = int.tryParse(quantityController.text);
    double? price = double.tryParse(priceController.text);
    if (quantity == null || quantity <= 0) {
      setState(() {
        errorText = 'Quantity must be more than 0';
      });
      return;
    }
    if (price == null || price < 0) {
      setState(() {
        errorText = 'Please enter a correct price';
      });
      return;
    }
    widget.shopping.buyItem(widget.list, widget.index, quantity, price, DateTime.now());
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    WishItem item = widget.list.items[widget.index];

    return AlertDialog(
      title: Text('Bought ${item.product.name}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Planned: ${item.plannedQuantity}'),
          TextField(
            controller: quantityController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Actual quantity'),
          ),
          TextField(
            controller: priceController,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Price for 1 (\$)'),
          ),
          if (errorText != '')
            Text(errorText, style: const TextStyle(color: Colors.red)),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        ElevatedButton(onPressed: save, child: const Text('Save Purchase')),
      ],
    );
  }
}
