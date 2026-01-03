import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../utils/logger.dart';

class NotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static Future<void> initialize() async {
    // Skip FCM on web for now to avoid service worker issues
    // Configure firebase-messaging-sw.js properly before enabling
    if (kIsWeb) {
      AppLogger.info(
          'Skipping FCM initialization on web (requires service worker setup)');
      return;
    }

    try {
      // Request permissions
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        AppLogger.info('Notification permissions granted');
      }

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Handle background messages
      FirebaseMessaging.onBackgroundMessage(_handleBackgroundMessage);

      // Get FCM token
      final token = await _messaging.getToken();
      AppLogger.info('FCM Token: $token');
    } catch (e) {
      AppLogger.error('Failed to initialize notifications', e);
      // Don't throw - allow app to continue without notifications
    }
  }

  static Future<void> _handleForegroundMessage(RemoteMessage message) async {
    AppLogger.info(
        'Foreground message received: ${message.notification?.title}');
  }

  static Future<void> _handleBackgroundMessage(RemoteMessage message) async {
    AppLogger.info(
        'Background message received: ${message.notification?.title}');
  }

  static Future<String?> getToken() async {
    return await _messaging.getToken();
  }
}
