import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/menu_item.dart';
import '../models/cart_item.dart';
import '../state/cart_provider.dart';
import '../components/quantity_selector.dart';
import '../components/price_text.dart';
import '../utils/formatters.dart';

class ItemDetailSheet extends StatefulWidget {
  final MenuItem menuItem;

  const ItemDetailSheet({super.key, required this.menuItem});

  static Future<void> show(BuildContext context, MenuItem item) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => ItemDetailSheet(menuItem: item),
    );
  }

  @override
  State<ItemDetailSheet> createState() => _ItemDetailSheetState();
}

class _ItemDetailSheetState extends State<ItemDetailSheet> {
  int _quantity = 1;
  final Map<int, List<int>> _groupSelections = {}; // groupId -> selected optionIds

  @override
  void initState() {
    super.initState();
    // Pre-select first option for required groups
    for (final group in widget.menuItem.customizationGroups) {
      if (group.required && group.options.isNotEmpty) {
        _groupSelections[group.id] = [group.options.first.id];
      }
    }
  }

  bool get _allRequiredSatisfied {
    for (final group in widget.menuItem.customizationGroups) {
      if (group.required) {
        final selections = _groupSelections[group.id] ?? [];
        if (selections.isEmpty) return false;
      }
    }
    return true;
  }

  void _toggleOption(int groupId, int optionId, int maxSelections) {
    setState(() {
      final current = List<int>.from(_groupSelections[groupId] ?? []);
      if (current.contains(optionId)) {
        current.remove(optionId);
      } else {
        if (current.length >= maxSelections) {
          current.removeAt(0);
        }
        current.add(optionId);
      }
      _groupSelections[groupId] = current;
    });
  }

  List<SelectedCustomization> get _selectedCustomizations {
    final result = <SelectedCustomization>[];
    for (final group in widget.menuItem.customizationGroups) {
      final selected = _groupSelections[group.id] ?? [];
      for (final optionId in selected) {
        final option = group.options.firstWhere((o) => o.id == optionId);
        result.add(SelectedCustomization(
          optionId: option.id,
          optionName: option.name,
          priceModifier: option.priceModifier,
          quantity: 1,
        ));
      }
    }
    return result;
  }

  double get _totalPrice {
    final customizationTotal = _selectedCustomizations.fold<double>(
      0.0,
      (sum, c) => sum + c.priceModifier,
    );
    return (widget.menuItem.price + customizationTotal) * _quantity;
  }

  void _addToCart() {
    context.read<CartProvider>().addItem(
          menuItem: widget.menuItem,
          quantity: _quantity,
          customizations: _selectedCustomizations,
        );
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context)!.addedToCart(widget.menuItem.name),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.menuItem;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, scrollController) {
        return Column(
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  if (item.imageUrl != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        item.imageUrl!,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  Text(
                    item.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                  ),
                  const SizedBox(height: 8),
                  PriceText(
                    item.price,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  ...item.customizationGroups.map((group) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Divider(height: 32),
                        Row(
                          children: [
                            Text(
                              group.name,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(width: 8),
                            if (group.required)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .errorContainer,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  AppLocalizations.of(context)!.required,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onErrorContainer,
                                  ),
                                ),
                              ),
                            if (!group.required && group.maxSelections > 1)
                              Text(
                                ' (${AppLocalizations.of(context)!.pickUpTo(group.maxSelections)})',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: Colors.grey),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ...group.options.map((option) {
                          final selected =
                              (_groupSelections[group.id] ?? []).contains(option.id);
                          return ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: group.maxSelections == 1
                                ? Radio<int>(
                                    value: option.id,
                                    groupValue: (_groupSelections[group.id] ?? [])
                                        .firstOrNull,
                                    onChanged: (_) => _toggleOption(
                                        group.id, option.id, group.maxSelections),
                                  )
                                : Checkbox(
                                    value: selected,
                                    onChanged: (_) => _toggleOption(
                                        group.id, option.id, group.maxSelections),
                                  ),
                            title: Text(option.name),
                            trailing: option.priceModifier != 0
                                ? Text(
                                    Formatters.formatPriceModifier(
                                        option.priceModifier),
                                    style: TextStyle(
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                    ),
                                  )
                                : null,
                            onTap: () => _toggleOption(
                                group.id, option.id, group.maxSelections),
                          );
                        }),
                      ],
                    );
                  }),
                  const SizedBox(height: 24),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                8,
                20,
                MediaQuery.of(context).padding.bottom + 16,
              ),
              child: Row(
                children: [
                  QuantitySelector(
                    quantity: _quantity,
                    onChanged: (q) => setState(() => _quantity = q),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: FilledButton(
                      onPressed: _allRequiredSatisfied ? _addToCart : null,
                      child: Text(
                          AppLocalizations.of(context)!.addToCart(
                            Formatters.formatPrice(_totalPrice),
                          ),
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
