import 'package:flutter/material.dart';

import '../model/wish_item.dart';
import '../model/wish_list.dart';
import '../service/shopping_service.dart';
import '../widgets/buy_item_dialog.dart';
import '../widgets/item_form_dialog.dart';


class WishListDetailScreen extends StatefulWidget {
  final ShoppingService shopping;
  final WishList list;

  const WishListDetailScreen({super.key, required this.shopping, required this.list});

  @override
  State<WishListDetailScreen> createState() => _WishListDetailScreenState();
}

class _WishListDetailScreenState extends State<WishListDetailScreen> {
  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }


  void addItem() async {
    WishItem? result = await showDialog<WishItem>(
      context: context,
      builder: (context) => ItemFormDialog(shopping: widget.shopping),
    );
    if (result != null) {
      setState(() {
        widget.list.addItem(result.product, result.plannedQuantity);
      });
    }
  }


  void editItem(int index) async {
    WishItem? result = await showDialog<WishItem>(
      context: context,
      builder: (context) =>
          ItemFormDialog(shopping: widget.shopping, editItem: widget.list.items[index]),
    );
    if (result != null) {
      try {
        setState(() {
          widget.list.editItem(index, result.product, result.plannedQuantity);
        });
      } catch (e) {
        showMessage('This product is already in the list');
      }
    }
  }

  void removeItem(int index) {
    setState(() {
      widget.list.removeItem(index);
    });
  }

  void startShopping() {
    if (widget.list.items.isEmpty) {
      showMessage('Add at least 1 item before shopping');
      return;
    }
    setState(() {
      widget.shopping.startShopping(widget.list);
    });
  }

 

  void buyItem(int index) async {
    bool? bought = await showDialog<bool>(
      context: context,
      builder: (context) =>
          BuyItemDialog(shopping: widget.shopping, list: widget.list, index: index),
    );
    if (bought == true) {
      setState(() {});
    }
  }

  void backToPlanning() {
    setState(() {
      widget.shopping.backToPlanning(widget.list);
    });
  }

  void finishShopping() {
    setState(() {
      widget.shopping.finishShopping(widget.list);
    });
  }



  Widget buildItem(int index) {
    WishItem item = widget.list.items[index];
    String info = 'Qty: ${item.plannedQuantity}  •  ${item.product.category.name}';
    WishListStatus status = widget.list.status;

    if (status == WishListStatus.planning) {
      return Card(
        child: ListTile(
          title: Text(item.product.name),
          subtitle: Text('$info  •  no price yet'),
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => removeItem(index),
          ),
          onTap: () => editItem(index),
        ),
      );
    }

    if (status == WishListStatus.shopping) {
      return Card(
        child: ListTile(
          leading: Checkbox(
            value: item.isBought,
            onChanged: (value) {
              if (item.isBought == false) {
                buyItem(index);
              }
            },
          ),
          title: Text(
            item.product.name,
            style: TextStyle(
              decoration: item.isBought ? TextDecoration.lineThrough : TextDecoration.none,
            ),
          ),
          subtitle: Text(item.isBought ? 'Bought' : info),
          onTap: () {
            if (item.isBought == false) {
              buyItem(index);
            }
          },
        ),
      );
    }

    // Done
    return Card(
      child: ListTile(
        leading: Icon(
          item.isBought ? Icons.check_circle : Icons.cancel,
          color: item.isBought ? Colors.green : Colors.grey,
        ),
        title: Text(item.product.name),
        subtitle: Text(item.isBought ? 'Bought' : 'Not bought'),
      ),
    );
  }

  Widget buildBottomButtons() {
    WishListStatus status = widget.list.status;
    if (status == WishListStatus.planning) {
      return Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: addItem,
              icon: const Icon(Icons.add),
              label: const Text('Add Item'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: startShopping,
              icon: const Icon(Icons.shopping_cart),
              label: const Text('Start Shopping'),
            ),
          ),
        ],
      );
    }
    if (status == WishListStatus.shopping) {
      return Row(
        children: [
          Expanded(
            child: TextButton(
              onPressed: backToPlanning,
              child: const Text('Back to Planning'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: finishShopping,
              child: const Text('Finish Shopping'),
            ),
          ),
        ],
      );
    }
    return const Text('Shopping finished', textAlign: TextAlign.center);
  }

  @override
  Widget build(BuildContext context) {
    WishListStatus status = widget.list.status;
    String hint;
    if (status == WishListStatus.planning) {
      hint = 'PLANNING: add what you want to buy. Tap an item to edit it.';
    } else if (status == WishListStatus.shopping) {
      hint = 'SHOPPING: tick an item when you buy it and enter the real price.';
    } else {
      hint = 'DONE: ${widget.list.boughtCount()} of ${widget.list.items.length} items bought.';
    }

    Widget listBody;
    if (widget.list.items.isEmpty) {
      listBody = const Center(child: Text('No items yet. Tap "Add Item".'));
    } else {
      listBody = ListView.builder(
        itemCount: widget.list.items.length,
        itemBuilder: (context, index) => buildItem(index),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget.list.name)),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: Colors.green.shade50,
              child: Text(hint),
            ),
            const SizedBox(height: 8),
            Expanded(child: listBody),
            buildBottomButtons(),
          ],
        ),
      ),
    );
  }
}
