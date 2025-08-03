import 'package:firebase_messaging/firebase_messaging.dart';

/// Handles push notification registration and foreground message handling.
///
/// This class provides a simple API for requesting notification permissions,
/// obtaining the FCM token, and listening to foreground messages.  It does
/// not attempt to handle background messages; to support background
/// notifications you must add native code as described in the Firebase
/// Messaging documentation.
class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  /// Requests permission from the user to display notifications.  Returns
  /// `true` if granted, `false` otherwise.
  Future<bool> requestPermission() async {
    final settings = await _messaging.requestPermission();
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  /// Retrieves the FCM token for this device.  Call this after requesting
  /// permission.  You can send this token to your server to target
  /// notifications to the user.
  Future<String?> getToken() async {
    return _messaging.getToken();
  }

  /// Registers a callback for handling messages received while the app is in
  /// the foreground.  Returns a stream that emits [RemoteMessage] objects.
  Stream<RemoteMessage> get foregroundMessages =>
      FirebaseMessaging.onMessage;
}