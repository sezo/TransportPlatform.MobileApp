# TransportPlatform Mobile App

MVP Flutter app (Android & iOS) for the TransportPlatform demo.

## Features

| Screen | Description |
|---|---|
| **Login** | Email + password → `POST /api/accounting/auth/login` via public gateway |
| **Routes** | Lists available routes from `GET /api/ticketing/routes` |
| **Buy Ticket** | Seat picker → confirmation dialog → `POST /api/ticketing/tickets` |
| **Confirmation** | Shows ticket ID, seat, price and status after successful purchase |
| **My Tickets** | Lists user's tickets from `GET /api/ticketing/tickets/my` |

## API

All requests go through the **public YARP gateway** (port `8080`).

| Service | Gateway path prefix | Downstream |
|---|---|---|
| Accounting (auth) | `/api/accounting/**` | `http://accounting-svc:5004` |
| Ticketing | `/api/ticketing/**` | `http://ticketing-svc:5001` |

The gateway validates the JWT, swaps it for an M2M token, and forwards user
context as trusted internal headers (`X-User-Id`, `X-User-Permissions`, …).

## Prerequisites

- Flutter SDK ≥ 3.3 (`flutter doctor`)
- Android Studio / Xcode for emulator/simulator
- TransportPlatform backend stack running (see `_transport-platform-meta/infra/docker-compose.yml`)

## Run

```bash
cd TransportPlatform.MobileApp
flutter pub get
flutter run
```

### Target URL configuration

Edit `lib/config/app_config.dart` before running on a device:

```dart
// Android emulator (default)
const String kBaseUrl = 'http://10.0.2.2:8080';

// iOS simulator
// const String kBaseUrl = 'http://localhost:8080';

// Physical device (same WiFi as dev machine)
// const String kBaseUrl = 'http://192.168.1.x:8080';
```

## Architecture

```
lib/
├── config/
│   └── app_config.dart        ← base URL constant
├── models/
│   ├── token_response.dart
│   ├── route_model.dart
│   └── ticket_model.dart
├── services/
│   ├── auth_service.dart      ← login / logout / token storage
│   └── ticket_service.dart   ← routes + ticket CRUD
├── screens/
│   ├── login_screen.dart
│   ├── routes_screen.dart
│   ├── buy_ticket_screen.dart
│   ├── confirmation_screen.dart
│   └── my_tickets_screen.dart
└── main.dart                  ← routing + theme + auth gate
```

## Notes

- Plain HTTP (`cleartext`) is enabled for Android and iOS in the MVP manifests.
  **Disable this and use HTTPS before going to production.**
- Token is stored in `SharedPreferences` (device keystore not used in MVP).
- The app follows the same auth pattern as the BackOffice Angular app:
  `POST /api/accounting/auth/login → { access_token, refresh_token, expires_in }`.
