import 'menu_item.dart';

class SelectedCustomization {
  final int optionId;
  final String optionName;
  final double priceModifier;
  final int quantity;

  const SelectedCustomization({
    required this.optionId,
    required this.optionName,
    required this.priceModifier,
    required this.quantity,
  });

  Map<String, dynamic> toJson() => {
        'option_id': optionId,
        'quantity': quantity,
      };
}

class CartItem {
  final String cartItemId;
  final MenuItem menuItem;
  int quantity;
  final List<SelectedCustomization> customizations;
  final String? note;

  CartItem({
    required this.cartItemId,
    required this.menuItem,
    required this.quantity,
    required this.customizations,
    this.note,
  });

  double get unitPrice {
    final customizationTotal =
        customizations.fold<double>(0.0, (sum, c) => sum + c.priceModifier * c.quantity);
    return menuItem.price + customizationTotal;
  }

  double get totalPrice => unitPrice * quantity;

  String get customizationSummary {
    if (customizations.isEmpty) return '';
    return customizations.map((c) => c.optionName).join(', ');
  }

  CartItem copyWith({int? quantity}) {
    return CartItem(
      cartItemId: cartItemId,
      menuItem: menuItem,
      quantity: quantity ?? this.quantity,
      customizations: customizations,
      note: note,
    );
  }
}
