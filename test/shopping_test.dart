import 'package:flutter_test/flutter_test.dart';
import 'package:smart_shopping_simple/model/category.dart';
import 'package:smart_shopping_simple/model/product.dart';
import 'package:smart_shopping_simple/model/wish_list.dart';
import 'package:smart_shopping_simple/service/insight_service.dart';
import 'package:smart_shopping_simple/service/shopping_service.dart';

void main() {
  // ---------------- NORMAL CASES ----------------

  test('Normal 1: plan -> start shopping -> buy -> finish', () {
    ShoppingService shopping = ShoppingService();
    Product fish = Product('Fish', Category.fish);

    WishList list = shopping.createWishList('Saturday market');
    list.addItem(fish, 2); // planned 2
    expect(list.status, WishListStatus.planning);

    shopping.startShopping(list);
    expect(list.status, WishListStatus.shopping);

    // planned 2 but really bought 3
    var p = shopping.buyItem(list, 0, 3, 4.5, DateTime(2025, 11, 3));
    expect(p.totalCost(), 13.5);
    expect(list.items[0].isBought, true);

    shopping.finishShopping(list);
    expect(list.status, WishListStatus.done);
  });

  test('Normal 2: eggs bought every 6 days, 7 days passed -> remind true', () {
    ShoppingService shopping = ShoppingService();
    InsightService insight = InsightService(shopping);
    Product eggs = shopping.products[0];

    shopping.recordPurchase(eggs, 1, 2.0, DateTime(2025, 11, 1));
    shopping.recordPurchase(eggs, 1, 2.0, DateTime(2025, 11, 7));
    shopping.recordPurchase(eggs, 1, 2.0, DateTime(2025, 11, 13));

    expect(insight.shouldRestock('Eggs', DateTime(2025, 11, 20)), true);
  });

  test('Normal 3: duplicate a wish list copies the items', () {
    ShoppingService shopping = ShoppingService();
    WishList list = shopping.createWishList('Monday');
    list.addItem(shopping.products[0], 10);
    list.addItem(shopping.products[2], 2);

    WishList copy = shopping.duplicateWishList(list, 'Tuesday');
    expect(copy.items.length, 2);
    expect(copy.status, WishListStatus.planning);
    expect(shopping.wishLists.length, 2);
  });

  test('Normal 4: create a new product like a Gmail label', () {
    ShoppingService shopping = ShoppingService();
    Product p = shopping.addProduct('Soap', Category.household);
    expect(p.category, Category.household);
    expect(shopping.findProduct('soap'), p);
  });

  // ---------------- INVALID CASES ----------------

  test('Invalid 1: quantity 0 throws error', () {
    ShoppingService shopping = ShoppingService();
    WishList list = shopping.createWishList('A');
    expect(() => list.addItem(shopping.products[0], 0), throwsArgumentError);
  });

  test('Invalid 2: negative price throws error', () {
    ShoppingService shopping = ShoppingService();
    expect(
      () => shopping.recordPurchase(shopping.products[0], 1, -4.0, DateTime(2025, 11, 3)),
      throwsArgumentError,
    );
  });

  test('Invalid 3: cannot buy before tapping Start Shopping', () {
    ShoppingService shopping = ShoppingService();
    WishList list = shopping.createWishList('A');
    list.addItem(shopping.products[0], 1);
    expect(() => shopping.buyItem(list, 0, 1, 2.0, DateTime(2025, 11, 3)),
        throwsStateError);
  });

  test('Invalid 4: cannot start shopping with an empty list', () {
    ShoppingService shopping = ShoppingService();
    WishList list = shopping.createWishList('A');
    expect(() => shopping.startShopping(list), throwsStateError);
  });

  test('Invalid 5: same product created twice throws error', () {
    ShoppingService shopping = ShoppingService();
    expect(() => shopping.addProduct('eggs', Category.dairy), throwsArgumentError);
  });

  // ---------------- BOUNDARY CASES ----------------

  test('Boundary 1: 79% normal, 80% warning, 101% overBudget', () {
    ShoppingService shopping = ShoppingService();
    InsightService insight = InsightService(shopping);
    Product fish = shopping.products[2];

    shopping.setBudget(100, DateTime(2025, 11, 1)); // only the amount

    shopping.recordPurchase(fish, 1, 79, DateTime(2025, 11, 3));
    expect(insight.budgetStatus(2025, 11), BudgetStatus.normal);

    shopping.recordPurchase(fish, 1, 1, DateTime(2025, 11, 4)); // total 80
    expect(insight.budgetStatus(2025, 11), BudgetStatus.warning);

    shopping.recordPurchase(fish, 1, 21, DateTime(2025, 11, 5)); // total 101
    expect(insight.budgetStatus(2025, 11), BudgetStatus.overBudget);
  });

  test('Boundary 2: no budget -> noBudget (app still works)', () {
    ShoppingService shopping = ShoppingService();
    InsightService insight = InsightService(shopping);
    expect(insight.budgetStatus(2025, 11), BudgetStatus.noBudget);
  });

  test('Boundary 3: bought only 1 time -> no reminder', () {
    ShoppingService shopping = ShoppingService();
    InsightService insight = InsightService(shopping);
    shopping.recordPurchase(shopping.products[0], 1, 2.0, DateTime(2025, 11, 1));
    expect(insight.shouldRestock('Eggs', DateTime(2025, 12, 1)), false);
  });

  test('Boundary 4: product already on an open list -> no reminder', () {
    ShoppingService shopping = ShoppingService();
    InsightService insight = InsightService(shopping);
    Product eggs = shopping.products[0];
    shopping.recordPurchase(eggs, 1, 2.0, DateTime(2025, 11, 1));
    shopping.recordPurchase(eggs, 1, 2.0, DateTime(2025, 11, 7));
    WishList list = shopping.createWishList('Next trip');
    list.addItem(eggs, 1);

    expect(insight.shouldRestock('Eggs', DateTime(2025, 11, 15)), false);
  });
}
