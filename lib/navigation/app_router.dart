import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/qr_scanner_screen.dart';
import '../screens/menu_screen.dart';
import '../screens/cart_screen.dart';
import '../screens/order_tracking_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  // Handle deep links: ipot://table/{tableId}
  // go_router receives the full URI; we redirect the custom scheme to our route.
  redirect: (context, state) {
    final uri = state.uri;
    if (uri.scheme == 'ipot' && uri.host == 'table') {
      final tableId = uri.pathSegments.firstOrNull;
      if (tableId != null && tableId.isNotEmpty) {
        return '/menu/$tableId';
      }
    }
    return null; // no redirect needed
  },
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const QrScannerScreen(),
    ),
    GoRoute(
      path: '/menu/:tableId',
      builder: (context, state) {
        final tableId = state.pathParameters['tableId']!;
        return MenuScreen(tableId: tableId);
      },
    ),
    GoRoute(
      path: '/cart',
      builder: (context, state) => const CartScreen(),
    ),
    GoRoute(
      path: '/order/:orderId',
      builder: (context, state) {
        final orderId = state.pathParameters['orderId']!;
        return OrderTrackingScreen(orderId: orderId);
      },
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    body: Center(
      child: Text('Page not found: ${state.uri}'),
    ),
  ),
);
