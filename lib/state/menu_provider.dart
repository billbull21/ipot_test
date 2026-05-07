import 'package:flutter/foundation.dart';
import '../api/services.dart';
import '../models/menu_response.dart';

enum MenuLoadState { idle, loading, loaded, error }

class MenuProvider extends ChangeNotifier {
  final MenuService _menuService;

  MenuProvider(this._menuService);

  MenuLoadState _state = MenuLoadState.idle;
  MenuResponse? _menuResponse;
  String _errorMessage = '';
  String _searchQuery = '';
  int _selectedCategoryId = -1;

  MenuLoadState get state => _state;
  MenuResponse? get menuResponse => _menuResponse;
  String get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  int get selectedCategoryId => _selectedCategoryId;

  List<dynamic> get filteredItems {
    if (_menuResponse == null) return [];
    var items = _menuResponse!.items;
    if (_selectedCategoryId >= 0) {
      items = items.where((i) => i.categoryId == _selectedCategoryId).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      items = items
          .where((i) =>
              i.name.toLowerCase().contains(q) ||
              i.description.toLowerCase().contains(q))
          .toList();
    }
    return items;
  }

  Future<void> loadMenu(String tableId) async {
    _state = MenuLoadState.loading;
    _errorMessage = '';
    notifyListeners();

    try {
      _menuResponse = await _menuService.getMenu(tableId);
      if (_menuResponse!.categories.isNotEmpty) {
        _selectedCategoryId = _menuResponse!.categories.first.id;
      }
      _state = MenuLoadState.loaded;
    } catch (e) {
      _state = MenuLoadState.error;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    }
    notifyListeners();
  }

  void setCategory(int categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    if (query.isNotEmpty) {
      _selectedCategoryId = -1; // show all categories on search
    }
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    if (_menuResponse != null && _menuResponse!.categories.isNotEmpty) {
      _selectedCategoryId = _menuResponse!.categories.first.id;
    }
    notifyListeners();
  }
}
