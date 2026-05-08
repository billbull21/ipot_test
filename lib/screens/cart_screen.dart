import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../l10n/app_localizations.dart';
import '../state/cart_provider.dart';
import '../state/order_provider.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../components/quantity_selector.dart';
import '../components/price_text.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _submitOrder(BuildContext context) async {
    final cart = context.read<CartProvider>();
    final orderProvider = context.read<OrderProvider>();

    final items = cart.items.map((cartItem) {
      return OrderItemRequest(
        menuItemId: cartItem.menuItem.id,
        quantity: cartItem.quantity,
        customizations: cartItem.customizations
            .map((c) => c.toJson())
            .toList(),
      );
    }).toList();

    final request = OrderRequest(
      tableId: cart.tableId,
      items: items,
      customerNote: _noteController.text.trim(),
    );

    await orderProvider.submitOrder(request);

    if (!mounted) return;

    if (orderProvider.submitState == OrderSubmitState.success) {
      cart.clear();
      context.go('/order/${orderProvider.currentOrder!.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.yourCart),
      ),
      body: Consumer<CartProvider>(
        builder: (context, cart, _) {
          if (cart.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 80,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(AppLocalizations.of(context)!.cartEmpty),
                  const SizedBox(height: 24),
                  OutlinedButton(
                    onPressed: () => context.pop(),
                    child: Text(AppLocalizations.of(context)!.browseMenu),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    ...cart.items.map(
                      (item) => _CartItemCard(cartItem: item),
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 8),
                    _NoteField(controller: _noteController),
                    const SizedBox(height: 16),
                    _OrderSummary(cart: cart),
                  ],
                ),
              ),
              _SubmitOrderButton(onPressed: () => _submitOrder(context)),
            ],
          );
        },
      ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  final CartItem cartItem;

  const _CartItemCard({required this.cartItem});

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cartItem.menuItem.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      if (cartItem.customizationSummary.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          cartItem.customizationSummary,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  iconSize: 20,
                  color: Colors.red,
                  onPressed: () =>
                      cart.removeItem(cartItem.cartItemId),
                  tooltip: 'Remove item',
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                QuantitySelector(
                  quantity: cartItem.quantity,
                  min: 1,
                  onChanged: (q) =>
                      cart.updateQuantity(cartItem.cartItemId, q),
                ),
                PriceText(
                  cartItem.totalPrice,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NoteField extends StatelessWidget {
  final TextEditingController controller;

  const _NoteField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: 2,
      maxLength: 200,
      decoration: InputDecoration(
        labelText: AppLocalizations.of(context)!.specialRequests,
        hintText: AppLocalizations.of(context)!.specialRequestsHint,
        border: const OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(
          vertical: 8,
          horizontal: 16
        ),
        prefixIcon: const Icon(Icons.note_alt_outlined),
      ),
    );
  }
}

class _OrderSummary extends StatelessWidget {
  final CartProvider cart;

  const _OrderSummary({required this.cart});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppLocalizations.of(context)!.itemCount(cart.itemCount),
              style: const TextStyle(fontSize: 15),
            ),
            PriceText(
              cart.subtotal,
              style: const TextStyle(fontSize: 15),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Divider(),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppLocalizations.of(context)!.total,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            PriceText(
              cart.subtotal,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SubmitOrderButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _SubmitOrderButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, _) {
        final isLoading =
            orderProvider.submitState == OrderSubmitState.submitting;

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (orderProvider.submitState == OrderSubmitState.error)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    orderProvider.errorMessage,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(double.infinity, 52),
                  ),
                  onPressed: isLoading ? null : onPressed,
                  child: isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          AppLocalizations.of(context)!.placeOrder,
                          style: const TextStyle(fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
