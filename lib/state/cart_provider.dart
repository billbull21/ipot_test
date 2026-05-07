import 'package:flutter/foundation.dart';
import '../models/cart_item.dart';
import '../models/menu_item.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];
  String _tableId = '';

  List<CartItem> get items => List.unmodifiable(_items);
  String get tableId => _tableId;

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      _items.fold(0.0, (sum, item) => sum + item.totalPrice);

  bool get isEmpty => _items.isEmpty;

  void setTableId(String id) {
    _tableId = id;
    notifyListeners();
  }

  void addItem({
    required MenuItem menuItem,
    required int quantity,
    required List<SelectedCustomization> customizations,
    String? note,
  }) {
    final cartItemId = _generateCartItemId(menuItem.id, customizations);
    final existingIndex =
        _items.indexWhere((item) => item.cartItemId == cartItemId);

    if (existingIndex >= 0) {
      _items[existingIndex].quantity += quantity;
    } else {
      _items.add(CartItem(
        cartItemId: cartItemId,
        menuItem: menuItem,
        quantity: quantity,
        customizations: customizations,
        note: note,
      ));
    }
    notifyListeners();
  }

  void updateQuantity(String cartItemId, int quantity) {
    if (quantity <= 0) {
      removeItem(cartItemId);
      return;
    }
    final index = _items.indexWhere((item) => item.cartItemId == cartItemId);
    if (index >= 0) {
      _items[index] = _items[index].copyWith(quantity: quantity);
      notifyListeners();
    }
  }

  void removeItem(String cartItemId) {
    _items.removeWhere((item) => item.cartItemId == cartItemId);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  String _generateCartItemId(
    int menuItemId,
    List<SelectedCustomization> customizations,
  ) {
    final optionIds = customizations.map((c) => c.optionId).toList()..sort();
    return '${menuItemId}_${optionIds.join('_')}';
  }
}
