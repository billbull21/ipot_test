class Formatters {
  static String formatPrice(double price) {
    return '\$${price.toStringAsFixed(2)}';
  }

  static String formatPriceModifier(double modifier) {
    if (modifier == 0) return '';
    final sign = modifier > 0 ? '+' : '';
    return ' ($sign${formatPrice(modifier)})';
  }
}
