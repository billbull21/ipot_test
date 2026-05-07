import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/menu_response.dart';
import '../models/order.dart';
import 'api_client.dart';
import 'api_exception.dart';
import 'mock_data.dart';

class MenuService {
  final ApiClient _client;
  static const _cacheKeyPrefix = 'menu_cache_';
  static const _cacheTtlSeconds = 3600; // 1 hour

  MenuService(this._client);

  Future<MenuResponse> getMenu(String tableId) async {
    // Try network first, fall back to cache, then mock data
    try {
      final response = await _client.get<Map<String, dynamic>>(
        '/api/v1/menu',
        queryParameters: {'table_id': tableId},
      );
      final data = response.data;
      if (data == null) throw const ApiException('Empty response');

      final menuResponse = MenuResponse.fromJson(data);
      await _cacheMenu(tableId, data);
      return menuResponse;
    } on DioException catch (e) {
      final cached = await _getCachedMenu(tableId);
      if (cached != null) return cached;
      // Fall back to mock data for offline development
      if (tableId == 'T001') return MenuResponse.fromJson(MockData.menuT001);
      throw ApiException(
        _mapDioError(e),
        statusCode: e.response?.statusCode,
      );
    }
  }

  Future<void> _cacheMenu(String tableId, Map<String, dynamic> data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        '$_cacheKeyPrefix$tableId',
        jsonEncode({
          'timestamp': DateTime.now().millisecondsSinceEpoch,
          'data': data,
        }),
      );
    } catch (_) {
      // Cache failure is non-critical
    }
  }

  Future<MenuResponse?> _getCachedMenu(String tableId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('$_cacheKeyPrefix$tableId');
      if (raw == null) return null;

      final json = jsonDecode(raw) as Map<String, dynamic>;
      final timestamp = json['timestamp'] as int;
      final age = DateTime.now().millisecondsSinceEpoch - timestamp;
      if (age > _cacheTtlSeconds * 1000) return null;

      return MenuResponse.fromJson(json['data'] as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  String _mapDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Request timed out. Please check your connection.';
      case DioExceptionType.connectionError:
        return 'No internet connection.';
      default:
        return e.response?.statusMessage ?? 'Something went wrong.';
    }
  }
}

class OrderService {
  final ApiClient _client;

  OrderService(this._client);

  Future<Order> createOrder(OrderRequest request) async {
    try {
      final response = await _client.post<Map<String, dynamic>>(
        '/api/v1/orders',
        data: request.toJson(),
      );
      final data = response.data;
      if (data == null) throw const ApiException('Empty response');
      return Order.fromJson(data);
    } on DioException catch (e) {
      throw ApiException(
        _mapDioError(e),
        statusCode: e.response?.statusCode,
      );
    }
  }

  Future<Order> getOrderStatus(String orderId) async {
    try {
      final response =
          await _client.get<Map<String, dynamic>>('/api/v1/orders/$orderId');
      final data = response.data;
      if (data == null) throw const ApiException('Empty response');
      return Order.fromJson(data);
    } on DioException catch (e) {
      throw ApiException(
        _mapDioError(e),
        statusCode: e.response?.statusCode,
      );
    }
  }

  String _mapDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Request timed out. Please check your connection.';
      case DioExceptionType.connectionError:
        return 'No internet connection.';
      default:
        if (e.response?.statusCode == 400) return 'Invalid order data.';
        if (e.response?.statusCode == 404) return 'Order not found.';
        return e.response?.statusMessage ?? 'Something went wrong.';
    }
  }
}
