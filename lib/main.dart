import 'package:flutter/material.dart';

import 'model/product.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/wish_lists_screen.dart';
import 'service/insight_service.dart';
import 'service/shopping_service.dart';

void main() {
  runApp(const SmartShoppingApp());
}

class SmartShoppingApp extends StatelessWidget {
  const SmartShoppingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Shopping',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.green, useMaterial3: true),
      home: const MainScreen(),
    );
  }
}

// MainScreen holds the data (services) and the bottom navigation bar.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final ShoppingService shopping = ShoppingService();
  late InsightService insight;
  int currentTab = 0; // 0 = Home, 1 = Wish Lists, 2 = History

  @override
  void initState() {
    super.initState();
    insight = InsightService(shopping);
    addDemoHistory();
  }

  // Sample history so the restock reminder shows in the demo:
  // Eggs bought 3 times, every 6 days, last time 7 days ago.
  void addDemoHistory() {
    DateTime today = DateTime.now();
    Product eggs = shopping.products[0];
    shopping.recordPurchase(eggs, 10, 0.2, today.subtract(const Duration(days: 19)));
    shopping.recordPurchase(eggs, 10, 0.2, today.subtract(const Duration(days: 13)));
    shopping.recordPurchase(eggs, 10, 0.2, today.subtract(const Duration(days: 7)));
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (currentTab == 0) {
      body = HomeScreen(shopping: shopping, insight: insight);
    } else if (currentTab == 1) {
      body = WishListsScreen(shopping: shopping);
    } else {
      body = HistoryScreen(shopping: shopping, insight: insight);
    }

    return Scaffold(
      body: body,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentTab,
        onTap: (int index) {
          setState(() {
            currentTab = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'Wish Lists'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
        ],
      ),
    );
  }
}
