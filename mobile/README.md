# دليل المحامين — Mobile App (Flutter)

Flutter mobile application for the "دليل المحامين" platform. Material 3, RTL Arabic.

## Requirements

- Flutter SDK ≥ 3.16.0 (stable channel)
- Dart ≥ 3.2.0
- Android Studio / VS Code with Flutter extension
- Android emulator or physical device (API 21+)

## Setup

```bash
# 1. Get dependencies
flutter pub get

# 2. Run on Android emulator
flutter run
```

## Configuration

The app points to `http://10.0.2.2:8000/api` by default (Android emulator → localhost).

To change the base URL, edit `lib/core/api/api_client.dart`:

```dart
const String _baseUrl = 'http://YOUR_API_HOST/api';
```

## App Structure

```
lib/
├── main.dart                     # Entry point
├── core/
│   ├── api/api_client.dart       # Dio HTTP client
│   ├── models/                   # Data models
│   │   ├── user_model.dart
│   │   └── service_request_model.dart
│   ├── providers/                # Riverpod state
│   │   ├── auth_provider.dart
│   │   └── requests_provider.dart
│   ├── theme/app_theme.dart      # Colors + Typography
│   ├── router.dart               # go_router routes
│   └── shell_screen.dart         # Bottom nav wrapper
└── features/
    ├── auth/screens/
    │   ├── splash_screen.dart
    │   ├── welcome_screen.dart
    │   ├── login_screen.dart
    │   └── register_screen.dart
    ├── home/screens/
    │   └── home_screen.dart
    ├── requests/
    │   ├── screens/
    │   │   ├── request_detail_screen.dart
    │   │   ├── create_request_screen.dart
    │   │   ├── my_requests_screen.dart
    │   │   └── my_jobs_screen.dart
    │   └── widgets/request_card.dart
    ├── profile/screens/
    │   ├── profile_screen.dart
    │   └── edit_profile_screen.dart
    └── settings/screens/
        └── settings_screen.dart
```

## Features

- ✅ Splash screen with auth check
- ✅ Welcome / onboarding screen
- ✅ Email-based Login & Registration
- ✅ Home with open requests list + search & filters
- ✅ Request detail page with accept/complete/cancel buttons
- ✅ Create new request form
- ✅ My Requests (created by me)
- ✅ My Jobs (accepted by me)
- ✅ Profile view
- ✅ Edit Profile (name, city, bio, contact, privacy)
- ✅ Settings with logout
- ✅ RTL Arabic layout
- ✅ Cairo font
- ✅ Persistent auth token
- ✅ Loading + error states

## Design

| Token      | Value     |
|------------|-----------|
| Primary    | #0B1F3B   |
| Accent     | #C8A24A   |
| Background | #F7F7F9   |
| Surface    | #FFFFFF   |
| Font       | Cairo     |

## State Management

Uses **Riverpod** with `StateNotifier` for auth and requests state.

## Navigation

Uses **go_router** with redirect-based auth guards.
