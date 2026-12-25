import 'package:flutter/material.dart';

import '../model/wish_list.dart';
import '../service/shopping_service.dart';
import '../widgets/name_dialog.dart';
import 'wish_list_detail_screen.dart';

// Shows MANY wish lists (one per shopping trip).
class WishListsScreen extends StatefulWidget {
  final ShoppingService shopping;

  const WishListsScreen({super.key, required this.shopping});

  @override
  State<WishListsScreen> createState() => _WishListsScreenState();
}

class _WishListsScreenState extends State<WishListsScreen> {
  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void createList() async {
    String? name = await showDialog<String>(
      context: context,
      builder: (context) => const NameDialog(title: 'New Wish List'),
    );
    if (name == null) {
      return;
    }
    try {
      setState(() {
        widget.shopping.createWishList(name);
      });
    } catch (e) {
      showMessage('This wish list name already exists');
    }
  }

  void duplicateList(WishList oldList) async {
    String? name = await showDialog<String>(
      context: context,
      builder: (context) => NameDialog(
        title: 'Duplicate "${oldList.name}"',
        startText: '${oldList.name} (copy)',
      ),
    );
    if (name == null) {
      return;
    }
    try {
      setState(() {
        widget.shopping.duplicateWishList(oldList, name);
      });
    } catch (e) {
      showMessage('This wish list name already exists');
    }
  }

  void deleteList(WishList list) {
    setState(() {
      widget.shopping.deleteWishList(list);
    });
  }

  void openList(WishList list) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WishListDetailScreen(shopping: widget.shopping, list: list),
      ),
    );
    setState(() {}); // refresh when we come back
  }

  String statusText(WishListStatus status) {
    if (status == WishListStatus.planning) {
      return 'Planning';
    } else if (status == WishListStatus.shopping) {
      return 'Shopping';
    }
    return 'Done';
  }

  Color statusColor(WishListStatus status) {
    if (status == WishListStatus.planning) {
      return Colors.blue.shade100;
    } else if (status == WishListStatus.shopping) {
      return Colors.orange.shade100;
    }
    return Colors.green.shade100;
  }

  @override
  Widget build(BuildContext context) {
    List<WishList> lists = widget.shopping.wishLists;

    Widget body;
    if (lists.isEmpty) {
      body = const Center(
        child: Text(
          'No wish lists yet.\nTap "+ New Wish List" to plan your shopping.',
          textAlign: TextAlign.center,
        ),
      );
    } else {
      body = ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: lists.length,
        itemBuilder: (context, index) {
          WishList list = lists[index];
          return Card(
            child: ListTile(
              title: Text(list.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${list.items.length} items  •  ${list.boughtCount()} bought'),
              leading: Chip(
                label: Text(statusText(list.status)),
                backgroundColor: statusColor(list.status),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Duplicate',
                    icon: const Icon(Icons.copy),
                    onPressed: () => duplicateList(list),
                  ),
                  IconButton(
                    tooltip: 'Delete',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => deleteList(list),
                  ),
                ],
              ),
              onTap: () => openList(list),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('My Wish Lists')),
      body: body,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: createList,
        icon: const Icon(Icons.add),
        label: const Text('New Wish List'),
      ),
    );
  }
}
