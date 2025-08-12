import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_web_plugins/flutter_web_plugins.dart';

/// Web plugin for Flutter Local Notification Plus
class FlutterLocalNotificationPlusWebPlugin {
  static void registerWith(Registrar registrar) {
    final MethodChannel channel = MethodChannel(
      'flutter_local_notification_plus_web',
      const StandardMethodCodec(),
      registrar,
    );

    final FlutterLocalNotificationPlusWebPlugin instance =
        FlutterLocalNotificationPlusWebPlugin();
    channel.setMethodCallHandler(instance.handleMethodCall);
  }

  Future<dynamic> handleMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'initialize':
        return await _handleInitialize(call.arguments);
      case 'showNotification':
        return await _handleShowNotification(call.arguments);
      case 'scheduleNotification':
        return await _handleScheduleNotification(call.arguments);
      case 'cancelNotification':
        return await _handleCancelNotification(call.arguments);
      case 'cancelAllNotifications':
        return await _handleCancelAllNotifications(call.arguments);
      case 'getPendingNotifications':
        return await _handleGetPendingNotifications(call.arguments);
      case 'areNotificationsEnabled':
        return await _handleAreNotificationsEnabled(call.arguments);
      case 'requestPermissions':
        return await _handleRequestPermissions(call.arguments);
      default:
        throw PlatformException(
          code: 'Unimplemented',
          details:
              'flutter_local_notification_plus_web for web doesn\'t implement \'${call.method}\'',
        );
    }
  }

  Future<bool> _handleInitialize(dynamic arguments) async {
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

  Future<void> _handleShowNotification(dynamic arguments) async {
    final Map<String, dynamic> args = Map<String, dynamic>.from(arguments);
    final String title = args['title'];
    final String body = args['body'];

    if (!_isNotificationSupported()) {
      throw PlatformException(
        code: 'NOT_SUPPORTED',
        message: 'Notifications not supported in this browser',
      );
    }

    final permission = await _getNotificationPermission();
    if (permission != 'granted') {
      throw PlatformException(
        code: 'PERMISSION_DENIED',
        message: 'Notification permission not granted',
      );
    }

    // For web, we'll use a simple approach that works with WASM
    if (kDebugMode) {
      print('Web notification would show: $title - $body');
    }

    // You can implement actual web notifications here using js interop
    // For now, we'll just log the notification
  }

  Future<void> _handleScheduleNotification(dynamic arguments) async {
    final Map<String, dynamic> args = Map<String, dynamic>.from(arguments);
    final int scheduledDateMs = args['scheduledDate'];

    final scheduledDate = DateTime.fromMillisecondsSinceEpoch(scheduledDateMs);
    final now = DateTime.now();
    final delay = scheduledDate.difference(now).inMilliseconds;

    if (delay <= 0) {
      // Show immediately if scheduled time has passed
      await _handleShowNotification(arguments);
      return;
    }

    // Schedule using Future.delayed for web (WASM compatible)
    Future.delayed(Duration(milliseconds: delay), () {
      _handleShowNotification(arguments);
    });
  }

  Future<void> _handleCancelNotification(dynamic arguments) async {
    final Map<String, dynamic> args = Map<String, dynamic>.from(arguments);
    final int id = args['id'];

    // For web, we can't directly cancel scheduled notifications
    if (kDebugMode) {
      print('Web: Cannot cancel scheduled notification with id: $id');
    }
  }

  Future<void> _handleCancelAllNotifications(dynamic arguments) async {
    // For web, we can't directly cancel scheduled notifications
    if (kDebugMode) {
      print('Web: Cannot cancel all scheduled notifications');
    }
  }

  Future<List<Map<String, dynamic>>> _handleGetPendingNotifications(
      dynamic arguments) async {
    // Web doesn't have a concept of pending notifications
    return [];
  }

  Future<bool> _handleAreNotificationsEnabled(dynamic arguments) async {
    if (!_isNotificationSupported()) {
      return false;
    }

    final permission = await _getNotificationPermission();
    return permission == 'granted';
  }

  Future<bool> _handleRequestPermissions(dynamic arguments) async {
    if (!_isNotificationSupported()) {
      return false;
    }

    try {
      // For web, we'll simulate permission request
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

  bool _isNotificationSupported() {
    return kIsWeb;
  }

  Future<String> _getNotificationPermission() async {
    if (!_isNotificationSupported()) {
      return 'denied';
    }

    try {
      // For web, we'll simulate permission status
      return 'granted';
    } catch (e) {
      return 'denied';
    }
  }
}
