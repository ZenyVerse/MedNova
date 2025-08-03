# MedNova

MedNova is a proof‑of‑concept tele‑medicine application built with
[Flutter](https://flutter.dev/).  It demonstrates how to combine user
authentication, AI‑assisted chat, video calling, health data, and basic
profile management in a single cross‑platform app.

## Features

- **Firebase authentication** – users can sign up and sign in with an
  e‑mail address and password.  Authentication state determines
  whether they land on the login screen or the home screen.
- **AI‑assisted chat** – a real‑time chat powered by
  [openrouter.ai](https://openrouter.ai).  Messages are persisted to
  Cloud Firestore and the assistant’s replies are generated via an
  AI service.  You must supply your own API key via a Dart define
  (see below).
- **Video calls with Jitsi** – join or create ad‑hoc video meetings
  using the Jitsi Meet SDK.  Room identifiers are generated on
  the fly for privacy.
- **Health metrics** – fetch step count and heart rate data for the
  previous 24 hours using the `health` plugin.  Users grant
  permission when the page loads.
- **Profile management** – users can store a display name and phone
  number in a `users` collection in Firestore.
- **Push notification scaffolding** – a simple notification service
  demonstrates how to request notification permissions and obtain an
  FCM token; however, background handling and server‑side messaging
  must still be implemented.

## Getting started

Clone the repository and install dependencies:

```sh
flutter pub get
```

### Firebase setup

1. Create a Firebase project and enable **Email/Password** sign‑in.
2. Download the `google-services.json` file for Android and
   `GoogleService-Info.plist` for iOS, placing them under
   `android/app` and `ios/Runner` respectively.
3. Ensure your Firestore security rules restrict chat and user data
   to authenticated users only.

### AI service configuration

This project uses [openrouter.ai](https://openrouter.ai) for the AI
assistant.  **Never commit API keys to source control.**  Supply the
key and model as compile‑time variables when running or building the
app:

```sh
flutter run \
  --dart-define=OPEN_ROUTER_API_KEY=sk-your-key \
  --dart-define=OPEN_ROUTER_MODEL=mistralai/mistral-7b-instruct:free
```

If you omit the `OPEN_ROUTER_API_KEY`, the chat feature will return a
message indicating that the key has not been configured.

### Building for Android

Update `android/app/build.gradle` (or `.kts`) with your own
`applicationId` and configure a release keystore.  Then build an app
bundle:

```sh
flutter build appbundle --release \
  --dart-define=OPEN_ROUTER_API_KEY=sk-your-key
```

### Health data usage

The health feature requests permission at runtime.  On Android, ensure
that `android/app/src/main/AndroidManifest.xml` includes the necessary
permissions for physical activity recognition and sensors.  On iOS,
update your `Info.plist` with the appropriate HealthKit usage
descriptions.

### Push notifications

The included `NotificationService` shows how to request permission and
retrieve an FCM token.  To receive and display notifications while
the app is in the background, follow the instructions in the
[`firebase_messaging` documentation](https://firebase.flutter.dev/).

## Contributing

This project is currently a learning exercise and is not production
ready.  Contributions are welcome, especially around improving the
architecture, adding tests, and completing missing features such as
appointment scheduling and secure messaging.