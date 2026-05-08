import 'package:flutter_test/flutter_test.dart';
import 'package:ipot_test/api/api_client.dart';
import 'package:ipot_test/api/services.dart';
import 'package:ipot_test/models/menu_category.dart';
import 'package:ipot_test/models/menu_item.dart';
import 'package:ipot_test/models/menu_response.dart';
import 'package:ipot_test/models/restaurant.dart';
import 'package:ipot_test/state/menu_provider.dart';

// ---------------------------------------------------------------------------
// Fake service — overrides only the network call, no real HTTP
// ---------------------------------------------------------------------------
class _FakeMenuService extends MenuService {
  final MenuResponse? _response;
  final Exception? _error;

  _FakeMenuService({MenuResponse? response, Exception? error})
      : _response = response,
        _error = error,
        super(ApiClient());

  @override
  Future<MenuResponse> getMenu(String tableId) async {
    if (_error != null) throw _error;
    return _response!;
  }
}

// ---------------------------------------------------------------------------
// Shared test fixtures
// ---------------------------------------------------------------------------
final _restaurant = Restaurant(id: 'R1', name: 'Test Restaurant', tableId: 'T1');

final _categories = [
  MenuCategory(id: 1, name: 'Starters', sortOrder: 1),
  MenuCategory(id: 2, name: 'Mains', sortOrder: 2),
];

final _items = [
  MenuItem(id: 1, name: 'Edamame', description: 'Salted soybeans',
      price: 5.99, categoryId: 1, customizationGroups: []),
  MenuItem(id: 2, name: 'Ramen', description: 'Rich noodle soup',
      price: 14.99, categoryId: 2, customizationGroups: []),
  MenuItem(id: 3, name: 'Gyoza', description: 'Pan-fried dumplings',
      price: 8.99, categoryId: 1, customizationGroups: []),
];

final _menuResponse = MenuResponse(
  restaurant: _restaurant,
  categories: _categories,
  items: _items,
);

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------
void main() {
  group('MenuProvider - initial state', () {
    test('starts idle with no data', () {
      final provider = MenuProvider(_FakeMenuService(response: _menuResponse));
      expect(provider.state, MenuLoadState.idle);
      expect(provider.menuResponse, isNull);
      expect(provider.errorMessage, isEmpty);
      expect(provider.filteredItems, isEmpty);
    });
  });

  group('MenuProvider - loadMenu', () {
    test('transitions loading → loaded on success', () async {
      final provider = MenuProvider(_FakeMenuService(response: _menuResponse));

      final states = <MenuLoadState>[];
      provider.addListener(() => states.add(provider.state));

      await provider.loadMenu('T1');

      expect(states, [MenuLoadState.loading, MenuLoadState.loaded]);
      expect(provider.menuResponse, isNotNull);
      expect(provider.menuResponse!.restaurant.name, 'Test Restaurant');
    });

    test('transitions loading → error on failure', () async {
      final provider = MenuProvider(
        _FakeMenuService(error: Exception('Network error')),
      );

      final states = <MenuLoadState>[];
      provider.addListener(() => states.add(provider.state));

      await provider.loadMenu('T1');

      expect(states, [MenuLoadState.loading, MenuLoadState.error]);
      expect(provider.errorMessage, contains('Network error'));
    });

    test('auto-selects first category after loading', () async {
      final provider = MenuProvider(_FakeMenuService(response: _menuResponse));
      await provider.loadMenu('T1');
      expect(provider.selectedCategoryId, _categories.first.id);
    });

    test('loads all categories and items', () async {
      final provider = MenuProvider(_FakeMenuService(response: _menuResponse));
      await provider.loadMenu('T1');
      expect(provider.menuResponse!.categories.length, 2);
      expect(provider.menuResponse!.items.length, 3);
    });
  });

  group('MenuProvider - filteredItems', () {
    late MenuProvider provider;

    setUp(() async {
      provider = MenuProvider(_FakeMenuService(response: _menuResponse));
      await provider.loadMenu('T1');
    });

    test('returns items for selected category', () {
      provider.setCategory(1);
      final results = provider.filteredItems;
      expect(results.length, 2);
      expect(results.every((i) => (i as MenuItem).categoryId == 1), true);
    });

    test('returns all items when categoryId is -1', () {
      provider.setCategory(-1);
      expect(provider.filteredItems.length, 3);
    });

    test('filters by item name (case-insensitive)', () {
      provider.setSearchQuery('ramen');
      expect(provider.filteredItems.length, 1);
      expect((provider.filteredItems.first as MenuItem).name, 'Ramen');
    });

    test('filters by item description', () {
      provider.setSearchQuery('noodle');
      expect(provider.filteredItems.length, 1);
      expect((provider.filteredItems.first as MenuItem).name, 'Ramen');
    });

    test('search is case-insensitive', () {
      provider.setSearchQuery('EDAMAME');
      expect(provider.filteredItems.length, 1);
    });

    test('returns empty list when nothing matches search', () {
      provider.setSearchQuery('pizza');
      expect(provider.filteredItems, isEmpty);
    });

    test('setSearchQuery resets selectedCategoryId to -1', () {
      provider.setCategory(1);
      provider.setSearchQuery('gyoza');
      expect(provider.selectedCategoryId, -1);
    });

    test('clearSearch resets query and restores first category', () {
      provider.setSearchQuery('ramen');
      provider.clearSearch();
      expect(provider.searchQuery, isEmpty);
      expect(provider.selectedCategoryId, _categories.first.id);
    });
  });

  group('MenuProvider - setCategory', () {
    test('changes selectedCategoryId and notifies listeners', () async {
      final provider = MenuProvider(_FakeMenuService(response: _menuResponse));
      await provider.loadMenu('T1');

      var notified = false;
      provider.addListener(() => notified = true);

      provider.setCategory(2);

      expect(provider.selectedCategoryId, 2);
      expect(notified, true);
    });
  });
}
