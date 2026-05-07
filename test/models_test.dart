import 'package:flutter_test/flutter_test.dart';
import 'package:ipot_test/models/menu_item.dart';
import 'package:ipot_test/models/menu_response.dart';
import 'package:ipot_test/models/order.dart';
import 'package:ipot_test/api/mock_data.dart';

void main() {
  group('MenuResponse.fromJson', () {
    test('parses mock data correctly', () {
      final response = MenuResponse.fromJson(MockData.menuT001);

      expect(response.restaurant.id, 'R001');
      expect(response.restaurant.name, 'Sushi Zen');
      expect(response.categories.length, 3);
      expect(response.items.length, 4);
    });

    test('categories are sorted by sort_order', () {
      final response = MenuResponse.fromJson(MockData.menuT001);
      final sortOrders =
          response.categories.map((c) => c.sortOrder).toList();
      expect(sortOrders, [1, 2, 3]);
    });

    test('parses customization groups correctly', () {
      final response = MenuResponse.fromJson(MockData.menuT001);
      final ramen =
          response.items.firstWhere((i) => i.name == 'Chicken Ramen');
      expect(ramen.customizationGroups.length, 2);
      final spiceGroup =
          ramen.customizationGroups.firstWhere((g) => g.name == 'Spice Level');
      expect(spiceGroup.required, true);
      expect(spiceGroup.options.length, 4);
    });
  });

  group('MenuItem', () {
    test('parses price as double', () {
      final item = MenuItem.fromJson({
        'id': 1,
        'name': 'Test',
        'description': 'Desc',
        'price': 9,
        'category_id': 1,
        'image_url': null,
        'customization_groups': [],
      });
      expect(item.price, isA<double>());
      expect(item.price, 9.0);
    });
  });

  group('OrderStatus', () {
    test('fromString returns correct status', () {
      expect(OrderStatus.fromString('pending'), OrderStatus.pending);
      expect(OrderStatus.fromString('confirmed'), OrderStatus.confirmed);
      expect(OrderStatus.fromString('preparing'), OrderStatus.preparing);
      expect(OrderStatus.fromString('ready'), OrderStatus.ready);
      expect(OrderStatus.fromString('served'), OrderStatus.served);
    });

    test('fromString returns unknown for invalid value', () {
      expect(OrderStatus.fromString('invalid'), OrderStatus.unknown);
    });

    test('displayLabel returns readable strings', () {
      expect(OrderStatus.pending.displayLabel, 'Pending');
      expect(OrderStatus.served.displayLabel, 'Served');
    });
  });

  group('OrderRequest.toJson', () {
    test('serializes correctly without customer note', () {
      final request = OrderRequest(
        tableId: 'T001',
        items: [
          OrderItemRequest(
            menuItemId: 1,
            quantity: 2,
            customizations: [
              {'option_id': 3, 'quantity': 1},
            ],
          ),
        ],
      );
      final json = request.toJson();
      expect(json['table_id'], 'T001');
      expect((json['items'] as List).length, 1);
      expect(json.containsKey('customer_note'), false);
    });

    test('includes customer_note when present', () {
      final request = OrderRequest(
        tableId: 'T001',
        items: [],
        customerNote: 'No MSG',
      );
      final json = request.toJson();
      expect(json['customer_note'], 'No MSG');
    });

    test('omits customer_note when empty string', () {
      final request = OrderRequest(
        tableId: 'T001',
        items: [],
        customerNote: '',
      );
      final json = request.toJson();
      expect(json.containsKey('customer_note'), false);
    });
  });
}
