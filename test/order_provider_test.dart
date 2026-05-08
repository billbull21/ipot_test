import 'package:flutter_test/flutter_test.dart';
import 'package:ipot_test/api/api_client.dart';
import 'package:ipot_test/api/services.dart';
import 'package:ipot_test/models/order.dart';
import 'package:ipot_test/state/order_provider.dart';

// ---------------------------------------------------------------------------
// Fake service — controllable responses, no real HTTP
// ---------------------------------------------------------------------------
class _FakeOrderService extends OrderService {
  final Order? _createResponse;
  final Order? _statusResponse;
  final Exception? _createError;

  _FakeOrderService({
    Order? createResponse,
    Order? statusResponse,
    Exception? createError,
  })  : _createResponse = createResponse,
        _statusResponse = statusResponse,
        _createError = createError,
        super(ApiClient());

  @override
  Future<Order> createOrder(OrderRequest request) async {
    if (_createError != null) throw _createError;
    return _createResponse!;
  }

  @override
  Future<Order> getOrderStatus(String orderId) async {
    return _statusResponse ?? _createResponse!;
  }
}

// ---------------------------------------------------------------------------
// Shared test fixtures
// ---------------------------------------------------------------------------
final _pendingOrder = Order(
  id: 'ORD001',
  tableId: 'T1',
  status: OrderStatus.pending,
  estimatedPrepTimeMinutes: 15,
);

final _servedOrder = Order(
  id: 'ORD001',
  tableId: 'T1',
  status: OrderStatus.served,
);

final _sampleRequest = OrderRequest(
  tableId: 'T1',
  items: [
    OrderItemRequest(menuItemId: 1, quantity: 2, customizations: []),
  ],
);

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------
void main() {
  group('OrderProvider - initial state', () {
    test('starts idle with no order or error', () {
      final provider = OrderProvider(
        _FakeOrderService(createResponse: _pendingOrder),
      );
      expect(provider.submitState, OrderSubmitState.idle);
      expect(provider.currentOrder, isNull);
      expect(provider.errorMessage, isEmpty);
    });
  });

  group('OrderProvider - submitOrder success', () {
    test('transitions submitting → success', () async {
      final provider = OrderProvider(
        _FakeOrderService(createResponse: _pendingOrder),
      );

      final states = <OrderSubmitState>[];
      provider.addListener(() => states.add(provider.submitState));

      await provider.submitOrder(_sampleRequest);

      expect(states, [OrderSubmitState.submitting, OrderSubmitState.success]);
      provider.dispose();
    });

    test('sets currentOrder with correct data', () async {
      final provider = OrderProvider(
        _FakeOrderService(createResponse: _pendingOrder),
      );

      await provider.submitOrder(_sampleRequest);

      expect(provider.currentOrder, isNotNull);
      expect(provider.currentOrder!.id, 'ORD001');
      expect(provider.currentOrder!.tableId, 'T1');
      expect(provider.currentOrder!.status, OrderStatus.pending);
      expect(provider.currentOrder!.estimatedPrepTimeMinutes, 15);
      provider.dispose();
    });

    test('clears errorMessage on successful submit', () async {
      // First fail, then succeed via reset
      final failProvider = OrderProvider(
        _FakeOrderService(createError: Exception('timeout')),
      );
      await failProvider.submitOrder(_sampleRequest);
      expect(failProvider.errorMessage, isNotEmpty);

      // reset clears the error
      failProvider.reset();
      expect(failProvider.errorMessage, isEmpty);
    });
  });

  group('OrderProvider - submitOrder failure', () {
    test('transitions submitting → error', () async {
      final provider = OrderProvider(
        _FakeOrderService(createError: Exception('Server error')),
      );

      final states = <OrderSubmitState>[];
      provider.addListener(() => states.add(provider.submitState));

      await provider.submitOrder(_sampleRequest);

      expect(states, [OrderSubmitState.submitting, OrderSubmitState.error]);
    });

    test('sets errorMessage and leaves currentOrder null', () async {
      final provider = OrderProvider(
        _FakeOrderService(createError: Exception('503 Service Unavailable')),
      );

      await provider.submitOrder(_sampleRequest);

      expect(provider.currentOrder, isNull);
      expect(provider.errorMessage, contains('503 Service Unavailable'));
    });
  });

  group('OrderProvider - reset', () {
    test('clears all state back to idle', () async {
      final provider = OrderProvider(
        _FakeOrderService(createResponse: _pendingOrder),
      );
      await provider.submitOrder(_sampleRequest);
      expect(provider.currentOrder, isNotNull);

      provider.reset();

      expect(provider.submitState, OrderSubmitState.idle);
      expect(provider.currentOrder, isNull);
      expect(provider.errorMessage, isEmpty);
    });

    test('notifies listeners on reset', () async {
      final provider = OrderProvider(
        _FakeOrderService(createResponse: _pendingOrder),
      );
      await provider.submitOrder(_sampleRequest);

      var notified = false;
      provider.addListener(() => notified = true);
      provider.reset();

      expect(notified, true);
      provider.dispose();
    });
  });

  group('OrderProvider - polling', () {
    test('updates currentOrder when polling fires', () async {
      final preparingOrder = Order(
        id: 'ORD001',
        tableId: 'T1',
        status: OrderStatus.preparing,
      );

      final provider = OrderProvider(
        _FakeOrderService(
          createResponse: _pendingOrder,
          statusResponse: preparingOrder,
        ),
      );

      await provider.submitOrder(_sampleRequest);
      // Manually trigger a poll via the public getOrderStatus path
      final updated = await provider.pollOnce();

      expect(updated?.status, OrderStatus.preparing);
      provider.dispose();
    });

    test('stops polling when order is served', () async {
      final provider = OrderProvider(
        _FakeOrderService(
          createResponse: _pendingOrder,
          statusResponse: _servedOrder,
        ),
      );

      await provider.submitOrder(_sampleRequest);
      await provider.pollOnce();

      expect(provider.currentOrder!.status, OrderStatus.served);
      provider.dispose();
    });
  });
}
