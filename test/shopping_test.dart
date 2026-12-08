import 'package:flutter_test/flutter_test.dart';
import 'package:smart_shopping_simple/model/product.dart';
import 'package:smart_shopping_simple/service/insight_service.dart';
import 'package:smart_shopping_simple/service/shopping_service.dart';

void main() {
  // ---------------- NORMAL CASES ----------------

  test('Normal 1: buy item from WishList moves it to History', () {
    ShoppingService shopping = ShoppingService();
    Product fish = Product('Fish', 'Meat');
    Product eggs = Product('Eggs', 'Dairy');

    var list = shopping.createWishList('November');
    shopping.addToWishList(list, fish, 2);
    shopping.addToWishList(list, eggs, 1);

    var p = shopping.markItemAsBought(list, 'Fish', 2, 4.5, DateTime(2025, 11, 3));

    expect(p.totalCost(), 9.0);
    expect(shopping.purchases.length, 1);
    expect(list.items.length, 1); // only Eggs left on WishList
  });

  test('Normal 2: eggs bought every 6 days, 7 days passed -> remind true', () {
    ShoppingService shopping = ShoppingService();
    InsightService insight = InsightService(shopping);
    Product eggs = Product('Eggs', 'Dairy');
    var list = shopping.createWishList('November');

    shopping.recordPurchase(eggs, 1, 2.0, DateTime(2025, 11, 1));
    shopping.recordPurchase(eggs, 1, 2.0, DateTime(2025, 11, 7));
    shopping.recordPurchase(eggs, 1, 2.0, DateTime(2025, 11, 12));
    shopping.recordPurchase(eggs, 1, 2.0, DateTime(2025, 11, 19));

    bool remind = insight.shouldRestock('Eggs', DateTime(2025, 11, 26), list);
    expect(remind, true);
  });

  test('Normal 3: forecast 30 spent in 10 days of 30-day month -> 90', () {
    ShoppingService shopping = ShoppingService();
    InsightService insight = InsightService(shopping);
    Product fish = Product('Fish', 'Meat');

    shopping.recordPurchase(fish, 1, 30.0, DateTime(2025, 11, 5));

    double forecast = insight.forecastMonthEnd(2025, 11, 10, 30);
    expect(forecast, 90.0);
  });

  // ---------------- INVALID CASES ----------------

  test('Invalid 1: quantity 0 throws error', () {
    ShoppingService shopping = ShoppingService();
    Product fish = Product('Fish', 'Meat');

    expect(
      () => shopping.recordPurchase(fish, 0, 4.0, DateTime(2025, 11, 3)),
      throwsArgumentError,
    );
  });

  test('Invalid 2: negative price throws error', () {
    ShoppingService shopping = ShoppingService();
    Product fish = Product('Fish', 'Meat');

    expect(
      () => shopping.recordPurchase(fish, 1, -4.0, DateTime(2025, 11, 3)),
      throwsArgumentError,
    );
  });

  test('Invalid 3: future date throws error', () {
    ShoppingService shopping = ShoppingService();
    Product fish = Product('Fish', 'Meat');
    DateTime tomorrow = DateTime.now().add(Duration(days: 1));

    expect(
      () => shopping.recordPurchase(fish, 1, 4.0, tomorrow),
      throwsArgumentError,
    );
  });

  // ---------------- BOUNDARY CASES ----------------

  test('Boundary 1: spending 79% normal, 80% warning, 101% overBudget', () {
    ShoppingService shopping = ShoppingService();
    InsightService insight = InsightService(shopping);
    Product fish = Product('Fish', 'Meat');

    shopping.setBudget(2025, 11, 100);

    shopping.recordPurchase(fish, 1, 79, DateTime(2025, 11, 3));
    expect(insight.budgetStatus(2025, 11), BudgetStatus.normal);

    shopping.recordPurchase(fish, 1, 1, DateTime(2025, 11, 4)); // total 80
    expect(insight.budgetStatus(2025, 11), BudgetStatus.warning);

    shopping.recordPurchase(fish, 1, 21, DateTime(2025, 11, 5)); // total 101
    expect(insight.budgetStatus(2025, 11), BudgetStatus.overBudget);
  });

  test('Boundary 2: bought only 1 time -> shouldRestock is false', () {
    ShoppingService shopping = ShoppingService();
    InsightService insight = InsightService(shopping);
    Product eggs = Product('Eggs', 'Dairy');
    var list = shopping.createWishList('November');

    shopping.recordPurchase(eggs, 1, 2.0, DateTime(2025, 11, 1));

    bool remind = insight.shouldRestock('Eggs', DateTime(2025, 12, 1), list);
    expect(remind, false);
  });

  test('Boundary 3: product already on WishList -> shouldRestock is false', () {
    ShoppingService shopping = ShoppingService();
    InsightService insight = InsightService(shopping);
    Product eggs = Product('Eggs', 'Dairy');
    var list = shopping.createWishList('November');

    shopping.recordPurchase(eggs, 1, 2.0, DateTime(2025, 11, 1));
    shopping.recordPurchase(eggs, 1, 2.0, DateTime(2025, 11, 7));
    shopping.addToWishList(list, eggs, 1);

    bool remind = insight.shouldRestock('Eggs', DateTime(2025, 11, 15), list);
    expect(remind, false);
  });
}
