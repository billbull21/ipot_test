import 'package:flutter/material.dart';
import '../utils/formatters.dart';

class PriceText extends StatelessWidget {
  final double price;
  final TextStyle? style;

  const PriceText(this.price, {super.key, this.style});

  @override
  Widget build(BuildContext context) {
    return Text(
      Formatters.formatPrice(price),
      style: style ?? Theme.of(context).textTheme.bodyMedium,
    );
  }
}
