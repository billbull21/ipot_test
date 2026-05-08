import 'dart:async';
import 'package:flutter/foundation.dart';
import '../api/services.dart';
import '../models/order.dart';

enum OrderSubmitState { idle, submitting, success, error }

class OrderProvider extends ChangeNotifier {
  final OrderService _orderService;

  OrderProvider(this._orderService);

  OrderSubmitState _submitState = OrderSubmitState.idle;
  Order? _currentOrder;
  String _errorMessage = '';
  Timer? _pollTimer;

  OrderSubmitState get submitState => _submitState;
  Order? get currentOrder => _currentOrder;
  String get errorMessage => _errorMessage;

  Future<void> submitOrder(OrderRequest request) async {
    _submitState = OrderSubmitState.submitting;
    _errorMessage = '';
    notifyListeners();

    try {
      _currentOrder = await _orderService.createOrder(request);
      _submitState = OrderSubmitState.success;
      notifyListeners();
      _startPolling(_currentOrder!.id);
    } catch (e) {
      _submitState = OrderSubmitState.error;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  void _startPolling(String orderId) {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 10), (_) async {
      if (_currentOrder?.status == OrderStatus.served) {
        _pollTimer?.cancel();
        return;
      }
      await pollOnce();
    });
  }

  void reset() {
    _pollTimer?.cancel();
    _submitState = OrderSubmitState.idle;
    _currentOrder = null;
    _errorMessage = '';
    notifyListeners();
  }

  /// Fetches the latest order status once. Used internally by the timer and
  /// exposed for testing without relying on [Timer] timing.
  Future<Order?> pollOnce() async {
    final orderId = _currentOrder?.id;
    if (orderId == null) return null;
    try {
      final updated = await _orderService.getOrderStatus(orderId);
      _currentOrder = updated;
      notifyListeners();
      if (updated.status == OrderStatus.served) {
        _pollTimer?.cancel();
      }
      return updated;
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }
}
