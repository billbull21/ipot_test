# IPOT — Customer QR Ordering App

A Flutter mobile app for customer QR-code table ordering: scan → browse menu → cart → submit order → track status.

---

# Disclaimer

> This app runs fully offline by design. The technical requirements did not include an API base URL, so all features are demonstrated using bundled mock data.
>
> To connect a live API, set `API_BASE_URL` in `.env` (see [API Base URL](#api-base-url) below).
>
> Note: this project intentionally uses a feature-based folder structure (`api/`, `models/`, `screens/`, etc.) as suggested by the requirements, rather than a strict Clean Architecture layout (`domain/`, `data/`, `presentation/`).

## Download APK

| Platform | Link |
|---|---|
| Android | [⬇ Download APK (release)](assets/ipot_test.apk) |

> **Note on APK size:** The APK distributed here is a *universal* build that bundles all CPU architectures (arm64-v8a, armeabi-v7a, x86_64) in a single file. When published to Google Play Store as an **AAB (Android App Bundle)**, the store automatically delivers only the slice matching the user's device architecture — resulting in a significantly smaller download size (typically 40–60% smaller).
>
> To build a smaller APK locally per architecture:
> ```bash
> flutter build apk --split-per-abi
> ```
> Output will be in `build/app/outputs/flutter-apk/`.

## Getting Started

### Requirements

- Flutter SDK ≥ 3.11.5
- Dart SDK ≥ 3.11.5

### Setup

```bash
git clone <repo-url>
cd ipot_test
flutter pub get
cp .env.example .env
```

Edit `.env` and set your API base URL:

```
API_BASE_URL=https://your-api.example.com
```

### Run

```bash
flutter run
```

The app starts at the QR scanner screen. For offline/demo use, scan or manually enter table ID **T001** to load the mock Sushi Zen menu.

### API Base URL

Configure the API base URL in `.env` (copied from `.env.example`):

```
API_BASE_URL=https://your-api.example.com
```

If the key is missing, defaults to `https://api.ipot.example.com`. When the live API is unavailable, the app falls back to a 1-hour local cache, and then to bundled mock data for table `T001`.

> `.env` is listed in `.gitignore`. Commit `.env.example` instead.

### Run Tests

```bash
flutter test
```

46 tests across cart logic, model parsing, and provider state management.

---

## Architecture

### Folder Structure

```
lib/
├── api/
│   ├── api_client.dart       # Dio HTTP client, base URL from .env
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
- [x] 46 unit tests (cart logic, model parsing, provider state management)
- [x] English + Chinese (Simplified) localization (i18n)

