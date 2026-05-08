import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../l10n/app_localizations.dart';
import '../state/menu_provider.dart';
import '../state/cart_provider.dart';
import '../models/menu_item.dart';
import '../components/item_detail_sheet.dart';
import '../components/price_text.dart';

class MenuScreen extends StatefulWidget {
  final String tableId;

  const MenuScreen({super.key, required this.tableId});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final menuProvider = context.read<MenuProvider>();
      final cartProvider = context.read<CartProvider>();
      cartProvider.setTableId(widget.tableId);
      menuProvider.loadMenu(widget.tableId);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MenuProvider>(
      builder: (context, menu, _) {
        final restaurantName =
            menu.menuResponse?.restaurant.name ?? 'Menu';
        final l10n = AppLocalizations.of(context)!;
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(restaurantName),
                Text(
                  l10n.table(widget.tableId),
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Colors.white70),
                ),
              ],
            ),
            actions: [
              Consumer<CartProvider>(
                builder: (_, cart, __) => Stack(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.shopping_cart_outlined),
                      tooltip: l10n.viewCart,
                      onPressed: cart.isEmpty
                          ? null
                          : () => context.push('/cart'),
                    ),
                    if (cart.itemCount > 0)
                      Positioned(
                        right: 6,
                        top: 6,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.error,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${cart.itemCount}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          body: _buildBody(context, menu),
          bottomNavigationBar: _CartSummaryBar(),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, MenuProvider menu) {
    switch (menu.state) {
      case MenuLoadState.loading:
        return const Center(child: CircularProgressIndicator());
      case MenuLoadState.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  menu.errorMessage,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  icon: const Icon(Icons.refresh),
                  label: Text(AppLocalizations.of(context)!.retry),
                  onPressed: () => menu.loadMenu(widget.tableId),
                ),
              ],
            ),
          ),
        );
      case MenuLoadState.loaded:
        return _MenuContent(
          menu: menu,
          searchController: _searchController,
        );
      case MenuLoadState.idle:
        return const SizedBox.shrink();
    }
  }
}

class _MenuContent extends StatelessWidget {
  final MenuProvider menu;
  final TextEditingController searchController;

  const _MenuContent({required this.menu, required this.searchController});

  @override
  Widget build(BuildContext context) {
    final categories = menu.menuResponse!.categories;
    final items = menu.filteredItems.cast<dynamic>();

    return Column(
      children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: SearchBar(
            controller: searchController,
            hintText: AppLocalizations.of(context)!.searchMenu,
            leading: const Icon(Icons.search),
            trailing: searchController.text.isNotEmpty
                ? [
                    IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        searchController.clear();
                        menu.clearSearch();
                      },
                    )
                  ]
                : null,
            onChanged: menu.setSearchQuery,
          ),
        ),
        // Category tabs
        if (menu.searchQuery.isEmpty)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: categories.map((cat) {
                final selected = menu.selectedCategoryId == cat.id;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    label: Text(cat.name),
                    selected: selected,
                    onSelected: (_) => menu.setCategory(cat.id),
                  ),
                );
              }).toList(),
            ),
          ),
        // Items list
        Expanded(
          child: items.isEmpty
              ? Center(child: Text(AppLocalizations.of(context)!.noItemsFound))
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  itemCount: items.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, indent: 80),
                  itemBuilder: (ctx, i) {
                    final item = items[i] as MenuItem;
                    return _MenuItemTile(menuItem: item);
                  },
                ),
        ),
      ],
    );
  }
}

class _MenuItemTile extends StatelessWidget {
  final MenuItem menuItem;

  const _MenuItemTile({required this.menuItem});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      title: Text(
        menuItem.name,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Text(
            menuItem.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.grey.shade600),
          ),
          const SizedBox(height: 6),
          PriceText(
            menuItem.price,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
      leading: menuItem.imageUrl != null
          ? ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                menuItem.imageUrl!,
                width: 64,
                height: 64,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _PlaceholderImage(),
              ),
            )
          : _PlaceholderImage(),
      trailing: IconButton(
        icon: const Icon(Icons.add_circle_outline),
        color: Theme.of(context).colorScheme.primary,
        onPressed: () => ItemDetailSheet.show(context, menuItem),
        tooltip: AppLocalizations.of(context)!.addItem(menuItem.name),
      ),
      onTap: () => ItemDetailSheet.show(context, menuItem),
    );
  }
}

class _PlaceholderImage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(Icons.restaurant, color: Colors.grey.shade400),
    );
  }
}

class _CartSummaryBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cart, _) {
        final l10n = AppLocalizations.of(context)!;
        if (cart.isEmpty) return const SizedBox.shrink();
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 52),
              ),
              onPressed: () => context.push('/cart'),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${cart.itemCount}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Text(
                    l10n.viewCart,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '\$${cart.subtotal.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
