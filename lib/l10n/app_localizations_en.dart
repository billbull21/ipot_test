// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'IPOT — Table Ordering';

  @override
  String get scanTableQr => 'Scan Table QR';

  @override
  String get toggleFlashlight => 'Toggle flashlight';

  @override
  String get enterTableIdManually => 'Enter table ID manually';

  @override
  String get enterTableId => 'Enter Table ID';

  @override
  String get tableIdHint => 'e.g. T001';

  @override
  String get cancel => 'Cancel';

  @override
  String get go => 'Go';

  @override
  String get invalidQrCode => 'Invalid QR code. Please scan a valid table QR.';

  @override
  String table(String tableId) {
    return 'Table $tableId';
  }

  @override
  String get viewCart => 'View Cart';

  @override
  String get retry => 'Retry';

  @override
  String get noItemsFound => 'No items found.';

  @override
  String get searchMenu => 'Search menu…';

  @override
  String addItem(String itemName) {
    return 'Add $itemName';
  }

  @override
  String addedToCart(String itemName) {
    return '$itemName added to cart';
  }

  @override
  String get required => 'Required';

  @override
  String pickUpTo(int count) {
    return 'Pick up to $count';
  }

  @override
  String addToCart(String price) {
    return 'Add to Cart • $price';
  }

  @override
  String get yourCart => 'Your Cart';

  @override
  String get cartEmpty => 'Your cart is empty';

  @override
  String get browseMenu => 'Browse Menu';

  @override
  String get specialRequests => 'Special requests (optional)';

  @override
  String get specialRequestsHint => 'e.g. No MSG please, extra napkins…';

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get total => 'Total';

  @override
  String get placeOrder => 'Place Order';

  @override
  String get orderStatus => 'Order Status';

  @override
  String get backToHome => 'Back to Home';

  @override
  String get orderPlaced => 'Order Placed!';

  @override
  String orderNumber(String orderId) {
    return 'Order #$orderId';
  }

  @override
  String estimatedTime(int minutes) {
    return 'Estimated time: ~$minutes min';
  }

  @override
  String get orderProgress => 'Order Progress';

  @override
  String get currentStatus => 'Current status';

  @override
  String get autoRefreshing => 'Auto-refreshing…';

  @override
  String get orderAgain => 'Order Again';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusConfirmed => 'Confirmed';

  @override
  String get statusPreparing => 'Preparing';

  @override
  String get statusReady => 'Ready';

  @override
  String get statusServed => 'Served';

  @override
  String get statusUnknown => 'Unknown';

  @override
  String pageNotFound(String path) {
    return 'Page not found: $path';
  }
}
