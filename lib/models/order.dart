enum OrderStatus {
  pending,
  confirmed,
  preparing,
  ready,
  served,
  unknown;

  static OrderStatus fromString(String value) {
    return OrderStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => OrderStatus.unknown,
    );
  }

  String get displayLabel {
    switch (this) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.confirmed:
        return 'Confirmed';
      case OrderStatus.preparing:
        return 'Preparing';
      case OrderStatus.ready:
        return 'Ready';
      case OrderStatus.served:
        return 'Served';
      case OrderStatus.unknown:
        return 'Unknown';
    }
  }
}

class OrderItemRequest {
  final int menuItemId;
  final int quantity;
  final List<Map<String, dynamic>> customizations;

  const OrderItemRequest({
    required this.menuItemId,
    required this.quantity,
    required this.customizations,
  });

  Map<String, dynamic> toJson() => {
        'menu_item_id': menuItemId,
        'quantity': quantity,
        'customizations': customizations,
      };
}

class OrderRequest {
  final String tableId;
  final List<OrderItemRequest> items;
  final String? customerNote;

  const OrderRequest({
    required this.tableId,
    required this.items,
    this.customerNote,
  });

  Map<String, dynamic> toJson() => {
        'table_id': tableId,
        'items': items.map((i) => i.toJson()).toList(),
        if (customerNote != null && customerNote!.isNotEmpty)
          'customer_note': customerNote,
      };
}

class Order {
  final String id;
  final String tableId;
  final OrderStatus status;
  final int? estimatedPrepTimeMinutes;
  final DateTime? createdAt;

  const Order({
    required this.id,
    required this.tableId,
    required this.status,
    this.estimatedPrepTimeMinutes,
    this.createdAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'].toString(),
      tableId: json['table_id']?.toString() ?? '',
      status: OrderStatus.fromString(json['status'] as String? ?? ''),
      estimatedPrepTimeMinutes: json['estimated_prep_time_minutes'] as int?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }
}
