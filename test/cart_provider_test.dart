import 'package:flutter_test/flutter_test.dart';
import 'package:ipot_test/models/cart_item.dart';
import 'package:ipot_test/models/menu_item.dart';
import 'package:ipot_test/state/cart_provider.dart';

void main() {
  late CartProvider cart;

  final sampleItem = MenuItem(
    id: 1,
    name: 'Edamame',
    description: 'Steamed soybeans',
    price: 5.99,
    categoryId: 1,
    customizationGroups: [],
  );

  final sampleItemWithCustomization = MenuItem(
    id: 2,
    name: 'Chicken Ramen',
    description: 'Rich broth',
    price: 14.99,
    categoryId: 2,
    customizationGroups: [],
  );

  setUp(() {
    cart = CartProvider();
  });

  group('CartProvider', () {
    test('starts empty', () {
      expect(cart.isEmpty, true);
      expect(cart.itemCount, 0);
      expect(cart.subtotal, 0.0);
    });

    test('addItem increases count and subtotal', () {
      cart.addItem(
        menuItem: sampleItem,
        quantity: 2,
        customizations: [],
      );
      expect(cart.itemCount, 2);
      expect(cart.subtotal, closeTo(11.98, 0.001));
    });

    test('adding same item (same customizations) merges quantities', () {
      cart.addItem(menuItem: sampleItem, quantity: 1, customizations: []);
      cart.addItem(menuItem: sampleItem, quantity: 2, customizations: []);
      expect(cart.items.length, 1);
      expect(cart.itemCount, 3);
    });

    test('adding same item with different customizations creates separate entries', () {
      cart.addItem(menuItem: sampleItem, quantity: 1, customizations: []);
      cart.addItem(
        menuItem: sampleItem,
        quantity: 1,
        customizations: [
          SelectedCustomization(
            optionId: 2,
            optionName: 'Truffle Salt',
            priceModifier: 1.50,
            quantity: 1,
          ),
        ],
      );
      expect(cart.items.length, 2);
    });

    test('updateQuantity changes item quantity', () {
      cart.addItem(menuItem: sampleItem, quantity: 1, customizations: []);
      final itemId = cart.items.first.cartItemId;
      cart.updateQuantity(itemId, 5);
      expect(cart.items.first.quantity, 5);
    });

    test('updateQuantity with 0 removes item', () {
      cart.addItem(menuItem: sampleItem, quantity: 1, customizations: []);
      final itemId = cart.items.first.cartItemId;
      cart.updateQuantity(itemId, 0);
      expect(cart.isEmpty, true);
    });

    test('removeItem removes correct item', () {
      cart.addItem(menuItem: sampleItem, quantity: 1, customizations: []);
      cart.addItem(
          menuItem: sampleItemWithCustomization, quantity: 1, customizations: []);
      final idToRemove = cart.items.first.cartItemId;
      cart.removeItem(idToRemove);
      expect(cart.items.length, 1);
      expect(cart.items.first.menuItem.id, sampleItemWithCustomization.id);
    });

    test('clear empties the cart', () {
      cart.addItem(menuItem: sampleItem, quantity: 3, customizations: []);
      cart.clear();
      expect(cart.isEmpty, true);
    });

    test('subtotal sums customization price modifiers', () {
      cart.addItem(
        menuItem: sampleItem,
        quantity: 1,
        customizations: [
          SelectedCustomization(
            optionId: 2,
            optionName: 'Truffle Salt',
            priceModifier: 1.50,
            quantity: 1,
          ),
        ],
      );
      // 5.99 + 1.50 = 7.49
      expect(cart.subtotal, closeTo(7.49, 0.001));
    });
  });

  group('CartItem', () {
    test('unitPrice includes customization modifiers', () {
      final item = CartItem(
        cartItemId: 'test',
        menuItem: sampleItemWithCustomization,
        quantity: 2,
        customizations: [
          SelectedCustomization(
            optionId: 9,
            optionName: 'Extra Spicy',
            priceModifier: 1.00,
            quantity: 1,
          ),
        ],
      );
      expect(item.unitPrice, closeTo(15.99, 0.001));
      expect(item.totalPrice, closeTo(31.98, 0.001));
    });

    test('customizationSummary returns comma-separated names', () {
      final item = CartItem(
        cartItemId: 'test',
        menuItem: sampleItem,
        quantity: 1,
        customizations: [
          SelectedCustomization(
            optionId: 1,
            optionName: 'Sea Salt',
            priceModifier: 0,
            quantity: 1,
          ),
          SelectedCustomization(
            optionId: 3,
            optionName: 'Chili Flakes',
            priceModifier: 0.50,
            quantity: 1,
          ),
        ],
      );
      expect(item.customizationSummary, 'Sea Salt, Chili Flakes');
    });
  });
}
