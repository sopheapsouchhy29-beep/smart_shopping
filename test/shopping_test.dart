import 'package:flutter_test/flutter_test.dart';
import 'package:smart_shopping_simple/model/budget.dart';
import 'package:smart_shopping_simple/model/product.dart';
import 'package:smart_shopping_simple/service/insight_service.dart';
import 'package:smart_shopping_simple/service/shopping_service.dart';

// Pattern for every test:
//   1. Prepare (create service, products, purchases)
//   2. Do the action
//   3. expect(result, expectedValue)

void main() {
  late ShoppingService shopping;
  late InsightService insight;
  final eggs = Product('Eggs', 'Dairy', 1.8);
  final fish = Product('Fish', 'Meat', 4.0);

  setUp(() {
    shopping = ShoppingService();
    insight = InsightService(shopping);
  });

  group('Normal cases', () {
    test('record a purchase -> it is saved', () {
      shopping.recordPurchase(fish, 2, 4.5, DateTime(2025, 11, 3));
      expect(shopping.purchases.length, 1);
      expect(shopping.purchases.first.totalCost(), 9.0);
    });

    test('total spending of a month is correct', () {
      shopping.recordPurchase(fish, 2, 5, DateTime(2025, 11, 3));
      shopping.recordPurchase(eggs, 1, 2, DateTime(2025, 11, 20));
      shopping.recordPurchase(eggs, 1, 2, DateTime(2025, 10, 31));
      expect(insight.totalSpending(2025, 11), 12);
    });

    test(
      'eggs every 6 days, last bought 7 days ago -> shouldRestock is true',
      () {
        shopping.recordPurchase(eggs, 1, 2, DateTime(2025, 11, 1));
        shopping.recordPurchase(eggs, 1, 2, DateTime(2025, 11, 7));
        shopping.recordPurchase(eggs, 1, 2, DateTime(2025, 11, 12));
        shopping.recordPurchase(eggs, 1, 2, DateTime(2025, 11, 19));
        expect(insight.shouldRestock('Eggs', DateTime(2025, 11, 26)), true);
      },
    );

    test('wish list estimated total, same product is merged', () {
      final list = shopping.createWishList('December');
      shopping.addToWishList(list, fish, 1);
      shopping.addToWishList(list, eggs, 1);
      shopping.addToWishList(list, eggs, 1);
      expect(list.items.length, 2);
      expect(list.estimatedTotal(), closeTo(7.6, 0.001));
    });

    test('forecast: 30 spent in 10 days of a 30-day month -> 90', () {
      shopping.recordPurchase(fish, 1, 30, DateTime(2025, 11, 5));
      expect(insight.forecastMonthEnd(2025, 11, DateTime(2025, 11, 10)), 90);
    });
  });

  group('Invalid cases', () {
    test('quantity 0 -> error', () {
      expect(
        () => shopping.recordPurchase(fish, 0, 4, DateTime(2025, 11, 3)),
        throwsArgumentError,
      );
    });

    test('negative price -> error', () {
      expect(
        () => shopping.recordPurchase(fish, 1, -4, DateTime(2025, 11, 3)),
        throwsArgumentError,
      );
    });

    test('purchase date in the future -> error', () {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      expect(
        () => shopping.recordPurchase(fish, 1, 4, tomorrow),
        throwsArgumentError,
      );
    });

    test('two wish lists with the same name -> error', () {
      shopping.createWishList('December');
      expect(() => shopping.createWishList('December'), throwsArgumentError);
    });
  });

  group('Boundary cases', () {
    test('spending exactly 80% -> warning', () {
      shopping.recordPurchase(fish, 1, 80, DateTime(2025, 11, 3));
      expect(insight.budgetStatus(Budget(2025, 11, 100)), BudgetStatus.warning);
    });

    test('spending 79% -> normal', () {
      shopping.recordPurchase(fish, 1, 79, DateTime(2025, 11, 3));
      expect(insight.budgetStatus(Budget(2025, 11, 100)), BudgetStatus.normal);
    });

    test('spending 101% -> overBudget', () {
      shopping.recordPurchase(fish, 1, 101, DateTime(2025, 11, 3));
      expect(
        insight.budgetStatus(Budget(2025, 11, 100)),
        BudgetStatus.overBudget,
      );
    });

    test('product bought only 1 time -> shouldRestock is false', () {
      shopping.recordPurchase(eggs, 1, 2, DateTime(2025, 11, 1));
      expect(insight.shouldRestock('Eggs', DateTime(2025, 12, 1)), false);
    });
  });
}
