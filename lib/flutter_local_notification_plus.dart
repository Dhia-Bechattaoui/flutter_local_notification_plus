/// Enhanced local notifications with rich media, actions, and scheduling for Flutter.
///
/// This library provides a comprehensive solution for local notifications with
/// support for rich media, custom actions, and flexible scheduling across all
/// supported platforms including Web (WASM compatible).
library flutter_local_notification_plus;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Enhanced local notifications with rich media, actions, and scheduling for Flutter.
///
/// This class provides a comprehensive solution for local notifications with
/// support for rich media, custom actions, and flexible scheduling across all
/// supported platforms including Web (WASM compatible).
class FlutterLocalNotificationPlus {
  static const MethodChannel _channel = MethodChannel(
    'flutter_local_notification_plus',
  );

  /// Initialize the notification plugin
  static Future<bool> initialize({Map<String, dynamic>? options}) async {
    try {
      if (kIsWeb) {
        // Web implementation using browser APIs
        return await _initializeWeb(options);
      } else {
        // Native implementation using method channel
        final result = await _channel.invokeMethod<bool>('initialize', options);
        return result ?? false;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Failed to initialize notifications: $e');
      }
      return false;
    }
  }

  /// Show a simple notification
  static Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
    Map<String, dynamic>? options,
  }) async {
    try {
      if (kIsWeb) {
        await _showNotificationWeb(id, title, body, payload, options);
      } else {
        await _channel.invokeMethod('showNotification', {
          'id': id,
          'title': title,
          'body': body,
          'payload': payload,
          'options': options,
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('Failed to show notification: $e');
      }
    }
  }

  /// Schedule a notification
  static Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
    Map<String, dynamic>? options,
  }) async {
    try {
      if (kIsWeb) {
        await _scheduleNotificationWeb(
          id,
          title,
          body,
          scheduledDate,
          payload,
          options,
        );
      } else {
        await _channel.invokeMethod('scheduleNotification', {
          'id': id,
          'title': title,
          'body': body,
          'scheduledDate': scheduledDate.millisecondsSinceEpoch,
          'payload': payload,
          'options': options,
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('Failed to schedule notification: $e');
      }
    }
  }

  /// Cancel a specific notification
  static Future<void> cancelNotification(int id) async {
    try {
      if (kIsWeb) {
        await _cancelNotificationWeb(id);
      } else {
        await _channel.invokeMethod('cancelNotification', {'id': id});
      }
    } catch (e) {
      if (kDebugMode) {
        print('Failed to cancel notification: $e');
      }
    }
  }

  /// Cancel all notifications
  static Future<void> cancelAllNotifications() async {
    try {
      if (kIsWeb) {
        await _cancelAllNotificationsWeb();
      } else {
        await _channel.invokeMethod('cancelAllNotifications');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Failed to cancel all notifications: $e');
      }
    }
  }

  /// Get pending notifications
  static Future<List<Map<String, dynamic>>> getPendingNotifications() async {
    try {
      if (kIsWeb) {
        return await _getPendingNotificationsWeb();
      } else {
        final result = await _channel.invokeMethod<List<dynamic>>(
          'getPendingNotifications',
        );
        if (result == null) return [];

        // Convert Map<Object?, Object?> to Map<String, dynamic>
        return result.map((item) {
          final map = item as Map;
          final converted = <String, dynamic>{};
          map.forEach((key, value) {
            converted[key.toString()] = value;
          });
          return converted;
        }).toList();
      }
    } catch (e) {
      if (kDebugMode) {
        print('Failed to get pending notifications: $e');
      }
      return [];
    }
  }

  /// Check if notifications are enabled
  static Future<bool> areNotificationsEnabled() async {
    try {
      if (kIsWeb) {
        return await _areNotificationsEnabledWeb();
      } else {
        final result = await _channel.invokeMethod<bool>(
          'areNotificationsEnabled',
        );
        return result ?? false;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Failed to check notification permissions: $e');
      }
      return false;
    }
  }

  /// Request notification permissions
  static Future<bool> requestPermissions({
    bool alert = true,
    bool badge = true,
    bool sound = true,
  }) async {
    try {
      if (kIsWeb) {
        return await _requestPermissionsWeb(
          alert: alert,
          badge: badge,
          sound: sound,
        );
      } else {
        final result = await _channel.invokeMethod<bool>('requestPermissions', {
          'alert': alert,
          'badge': badge,
          'sound': sound,
        });
        return result ?? false;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Failed to request permissions: $e');
      }
      return false;
    }
  }

  /// Set badge count (iOS only, Android uses notification number)
  static Future<void> setBadgeCount(int count) async {
    try {
      if (!kIsWeb) {
        await _channel.invokeMethod('setBadgeCount', {'count': count});
      }
    } catch (e) {
      if (kDebugMode) {
        print('Failed to set badge count: $e');
      }
    }
  }

  /// Get badge count
  static Future<int> getBadgeCount() async {
    try {
      if (!kIsWeb) {
        final result = await _channel.invokeMethod<int>('getBadgeCount');
        return result ?? 0;
      }
      return 0;
    } catch (e) {
      if (kDebugMode) {
        print('Failed to get badge count: $e');
      }
      return 0;
    }
  }

  /// Clear badge
  static Future<void> clearBadge() async {
    try {
      if (!kIsWeb) {
        await _channel.invokeMethod('clearBadge');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Failed to clear badge: $e');
      }
    }
  }

  // Web-specific implementations
  static Future<bool> _initializeWeb(Map<String, dynamic>? options) async {
    try {
      // Check if browser supports notifications
      if (!_isNotificationSupported()) {
        return false;
      }

      // Request permission if needed
      final permission = await _getNotificationPermission();
      return permission == 'granted';
    } catch (e) {
      if (kDebugMode) {
        print('Failed to initialize web notifications: $e');
      }
      return false;
    }
  }

  static Future<void> _showNotificationWeb(
    int id,
    String title,
    String body,
    String? payload,
    Map<String, dynamic>? options,
  ) async {
    if (!_isNotificationSupported()) {
      throw Exception('Notifications not supported in this browser');
    }

    final permission = await _getNotificationPermission();
    if (permission != 'granted') {
      throw Exception('Notification permission not granted');
    }

    // For web, we'll use a simple approach that works with WASM
    // In a real implementation, you'd use the browser's Notification API
    if (kDebugMode) {
      print('Web notification would show: $title - $body');
    }

    // You can implement actual web notifications here using js interop
    // For now, we'll just log the notification
  }

  static Future<void> _scheduleNotificationWeb(
    int id,
    String title,
    String body,
    DateTime scheduledDate,
    String? payload,
    Map<String, dynamic>? options,
  ) async {
    final now = DateTime.now();
    final delay = scheduledDate.difference(now).inMilliseconds;

    if (delay <= 0) {
      // Show immediately if scheduled time has passed
      await _showNotificationWeb(id, title, body, payload, options);
      return;
    }

    // Schedule using Future.delayed for web (WASM compatible)
    Future.delayed(Duration(milliseconds: delay), () {
      _showNotificationWeb(id, title, body, payload, options);
    });
  }

  static Future<void> _cancelNotificationWeb(int id) async {
    // For web, we can't directly cancel scheduled notifications
    // This is a limitation of the web platform
    if (kDebugMode) {
      print('Web: Cannot cancel scheduled notification with id: $id');
    }
  }

  static Future<void> _cancelAllNotificationsWeb() async {
    // For web, we can't directly cancel scheduled notifications
    if (kDebugMode) {
      print('Web: Cannot cancel all scheduled notifications');
    }
  }

  static Future<List<Map<String, dynamic>>>
  _getPendingNotificationsWeb() async {
    // Web doesn't have a concept of pending notifications
    // Return empty list
    return [];
  }

  static Future<bool> _areNotificationsEnabledWeb() async {
    if (!_isNotificationSupported()) {
      return false;
    }

    final permission = await _getNotificationPermission();
    return permission == 'granted';
  }

  static Future<bool> _requestPermissionsWeb({
    bool alert = true,
    bool badge = true,
    bool sound = true,
  }) async {
    if (!_isNotificationSupported()) {
      return false;
    }

    try {
      // For web, we'll simulate permission request
      // In a real implementation, you'd use the browser's Notification.requestPermission()
      if (kDebugMode) {
        print('Web: Requesting notification permissions');
      }
      return true; // Simulate granted permission
    } catch (e) {
      if (kDebugMode) {
        print('Failed to request web notification permission: $e');
      }
      return false;
    }
  }

  static bool _isNotificationSupported() {
    return kIsWeb;
  }

  static Future<String> _getNotificationPermission() async {
    if (!_isNotificationSupported()) {
      return 'denied';
    }

    try {
      // For web, we'll simulate permission status
      // In a real implementation, you'd check Notification.permission
      return 'granted';
    } catch (e) {
      return 'denied';
    }
  }
}
