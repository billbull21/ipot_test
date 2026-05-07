# IPOT — Customer QR Ordering App

A Flutter mobile app for customer QR-code table ordering: scan → browse menu → cart → submit order → track status.

---

## Getting Started

### Requirements

- Flutter SDK ≥ 3.11.5
- Dart SDK ≥ 3.11.5

### Setup

```bash
git clone <repo-url>
cd ipot_test
flutter pub get
```

### Run

```bash
flutter run
```

The app starts at the QR scanner screen. For offline/demo use, scan or manually enter table ID **T001** to load the mock Sushi Zen menu.

### API Base URL

The API base URL is configured at compile time via a Dart define:

```bash
flutter run --dart-define=API_BASE_URL=https://your-api.example.com
```

If not provided, defaults to `https://api.ipot.example.com`. When the live API is unavailable, the app falls back to a 1-hour local cache, and then to bundled mock data for table `T001`.

### Run Tests

```bash
flutter test
```

21 tests across cart logic and data models.

---

## Architecture

### Folder Structure

```
lib/
├── api/
│   ├── api_client.dart       # Dio HTTP client, configured via --dart-define
│   ├── api_exception.dart    # Typed API error
│   ├── mock_data.dart        # Bundled mock menu for offline use
│   └── services.dart         # MenuService + OrderService
├── models/
│   ├── cart_item.dart        # CartItem, SelectedCustomization
│   ├── menu_category.dart
│   ├── menu_item.dart        # MenuItem, CustomizationGroup, CustomizationOption
│   ├── menu_response.dart
│   ├── order.dart            # Order, OrderRequest, OrderStatus
│   └── restaurant.dart
├── navigation/
│   └── app_router.dart       # go_router: /, /menu/:tableId, /cart, /order/:id
├── state/
│   ├── cart_provider.dart    # CartProvider (ChangeNotifier)
│   ├── menu_provider.dart    # MenuProvider with loading/error/loaded states
│   └── order_provider.dart   # OrderProvider with polling
├── screens/
│   ├── qr_scanner_screen.dart
│   ├── menu_screen.dart
│   ├── cart_screen.dart
│   └── order_tracking_screen.dart
├── components/
│   ├── item_detail_sheet.dart  # Customization bottom sheet
│   ├── price_text.dart
│   └── quantity_selector.dart
├── utils/
│   └── formatters.dart
└── main.dart
```

### State Management

**Provider** (`ChangeNotifier`) — three providers scoped at the app root:

| Provider | Responsibility |
|---|---|
| `CartProvider` | Cart items, quantities, subtotal calculation |
| `MenuProvider` | Menu fetch, category filter, search, loading states |
| `OrderProvider` | Order submission, 10-second polling for status updates |

### Navigation

Declarative routing via **go_router**:

| Route | Screen |
|---|---|
| `/` | QR Scanner |
| `/menu/:tableId` | Menu Browser |
| `/cart` | Cart & Order Note |
| `/order/:orderId` | Order Tracking |

### Offline Support

- Menu responses are cached to `SharedPreferences` for 1 hour.
- On network failure the app tries cache → mock data (T001).
- Orders are not queued offline (requires real API confirmation).

### Order Tracking

`OrderProvider` polls `GET /api/v1/orders/{id}` every 10 seconds automatically after a successful submission. Polling stops when status reaches `served`.

---

## Features Implemented

- [x] QR scanner (`ipot://table/{tableId}` format) with manual entry fallback
- [x] Menu browser with category tabs + search/filter
- [x] Item customizations (required/optional groups, radio + checkbox, price modifiers)
- [x] Cart with quantity controls, item removal, and special requests note
- [x] Order submission (`POST /api/v1/orders`)
- [x] Order confirmation screen with order ID
- [x] Order status polling every 10 seconds
- [x] Status stepper: pending → confirmed → preparing → ready → served
- [x] Offline cache (1-hour TTL via SharedPreferences)
- [x] Graceful error handling at every step (network, invalid QR, empty states)
- [x] 21 unit tests (cart logic + model parsing)

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
