# animals_sound_application

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## FCM Maghrib Push Setup

This app now supports FCM push for Maghrib alerts.

### 1) Firebase project files (required)

- Android: add `android/app/google-services.json`
- iOS: add `ios/Runner/GoogleService-Info.plist`

Without these files, FCM will not initialize.

### 2) Install dependencies

```bash
flutter pub get
```

### 3) Build/run

```bash
flutter clean
flutter run --release
```

### 4) Topic used by app

The app subscribes to:

`maghrib_swabi`

Server should send Maghrib push to this topic.

### 5) Recommended FCM v1 payload

```json
{
  "message": {
    "topic": "maghrib_swabi",
    "android": {
      "priority": "HIGH",
      "notification": {
        "channel_id": "maghrib_azan_channel_v2"
      }
    },
    "data": {
      "title": "Maghrib Time",
      "body": "It is time for Azan"
    }
  }
}
```

Notes:
- `channel_id` should match `maghrib_azan_channel_v2`.
- `data.title` and `data.body` are used by the app to show local alert with Azan sound.
