/// Web plugin implementation for Flutter Local Notification Plus.
///
/// This library provides web-specific notification functionality using
/// browser Notification APIs, compatible with WASM runtime.
library flutter_local_notification_plus_web;

import 'dart:async';
// ignore_for_file: deprecated_member_use
// TODO: Migrate to dart:js_interop when Flutter 3.32+ stable support is confirmed
import 'dart:js' as js;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_web_plugins/flutter_web_plugins.dart';

/// Web plugin for Flutter Local Notification Plus.
///
/// Handles web-specific notification operations using browser APIs.
class FlutterLocalNotificationPlusWebPlugin {
  static final Map<int, js.JsObject> _activeNotifications = {};
  static final Map<int, int> _scheduledNotifications = {};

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

  /// Handles method calls from the Flutter platform channel.
  ///
  /// Routes incoming method calls to the appropriate handler based on the
  /// method name (e.g., 'initialize', 'showNotification', 'scheduleNotification').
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
      if (!_isNotificationSupported()) {
        return false;
      }

      final permission = await _requestNotificationPermission();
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
    final int id = args['id'] as int;
    final String title = args['title'] as String;
    final String body = args['body'] as String;
    final Map<String, dynamic>? options =
        args['options'] as Map<String, dynamic>?;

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

    final jsOptionsMap = <String, dynamic>{
      'body': body,
      'tag': options?['tag'] ?? id.toString(),
      'requireInteraction': options?['requireInteraction'] ?? false,
      'silent': options?['silent'] ?? false,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };

    if (options != null) {
      if (options['icon'] != null) jsOptionsMap['icon'] = options['icon'];
      if (options['badge'] != null) jsOptionsMap['badge'] = options['badge'];
      if (options['image'] != null) jsOptionsMap['image'] = options['image'];
      if (options['actions'] != null && options['actions'] is List) {
        jsOptionsMap['actions'] = (options['actions'] as List)
            .map((action) {
              if (action is Map) {
                return js.JsObject.jsify({
                  'action': action['id'] ?? action['action'],
                  'title': action['title'],
                  if (action['icon'] != null) 'icon': action['icon'],
                });
              }
              return null;
            })
            .whereType<js.JsObject>()
            .toList();
      }
    }

    final jsOptions = js.JsObject.jsify(jsOptionsMap);

    final notificationConstructor = js.context['Notification'];
    final notification =
        js.context.callMethod('new', [
              notificationConstructor,
              title,
              jsOptions,
            ])
            as js.JsObject;
    _activeNotifications[id] = notification;

    notification['onclick'] = js.allowInterop((js.JsObject event) {
      js.context.callMethod('focus');
    });

    notification['onclose'] = js.allowInterop((js.JsObject event) {
      _activeNotifications.remove(id);
    });

    if (options?['autoClose'] != false) {
      final timeout = options?['timeout'] as int? ?? 5000;
      Future.delayed(Duration(milliseconds: timeout), () {
        notification.callMethod('close');
      });
    }
  }

  Future<void> _handleScheduleNotification(dynamic arguments) async {
    final Map<String, dynamic> args = Map<String, dynamic>.from(arguments);
    final int id = args['id'] as int;
    final int scheduledDateMs = args['scheduledDate'] as int;

    final scheduledDate = DateTime.fromMillisecondsSinceEpoch(scheduledDateMs);
    final now = DateTime.now();
    final delay = scheduledDate.difference(now).inMilliseconds;

    if (delay <= 0) {
      await _handleShowNotification(arguments);
      return;
    }

    // Cancel existing if any
    _cancelScheduledNotification(id);

    // Schedule using Future.delayed for web (WASM compatible)
    final timeoutId =
        js.context.callMethod('setTimeout', [
              js.allowInterop(() {
                _handleShowNotification(arguments);
                _scheduledNotifications.remove(id);
              }),
              delay,
            ])
            as int;

    _scheduledNotifications[id] = timeoutId;
  }

  void _cancelScheduledNotification(int id) {
    final timeoutId = _scheduledNotifications[id];
    if (timeoutId != null) {
      js.context.callMethod('clearTimeout', [timeoutId]);
      _scheduledNotifications.remove(id);
    }
  }

  Future<void> _handleCancelNotification(dynamic arguments) async {
    final Map<String, dynamic> args = Map<String, dynamic>.from(arguments);
    final int id = args['id'] as int;

    // Cancel active notification
    final notification = _activeNotifications[id];
    if (notification != null) {
      notification.callMethod('close');
      _activeNotifications.remove(id);
    }

    // Cancel scheduled notification
    _cancelScheduledNotification(id);
  }

  Future<void> _handleCancelAllNotifications(dynamic arguments) async {
    // Close all active notifications
    _activeNotifications.values.forEach((notification) {
      notification.callMethod('close');
    });
    _activeNotifications.clear();

    // Cancel all scheduled notifications
    _scheduledNotifications.values.forEach((timeoutId) {
      js.context.callMethod('clearTimeout', [timeoutId]);
    });
    _scheduledNotifications.clear();
  }

  Future<List<Map<String, dynamic>>> _handleGetPendingNotifications(
    dynamic arguments,
  ) async {
    return _scheduledNotifications.keys
        .map((id) => {'id': id, 'title': '', 'body': ''})
        .toList();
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
      return await _requestNotificationPermission() == 'granted';
    } catch (e) {
      if (kDebugMode) {
        print('Failed to request web notification permission: $e');
      }
      return false;
    }
  }

  bool _isNotificationSupported() {
    return js.context.hasProperty('Notification');
  }

  Future<String> _getNotificationPermission() async {
    if (!_isNotificationSupported()) {
      return 'denied';
    }

    try {
      final notificationConstructor = js.context['Notification'] as js.JsObject;
      return notificationConstructor['permission'] as String? ?? 'default';
    } catch (e) {
      return 'denied';
    }
  }

  Future<String> _requestNotificationPermission() async {
    if (!_isNotificationSupported()) {
      return 'denied';
    }

    try {
      final notificationConstructor = js.context['Notification'] as js.JsObject;
      final currentPermission =
          notificationConstructor['permission'] as String? ?? 'default';

      if (currentPermission == 'granted') {
        return 'granted';
      }

      if (currentPermission == 'denied') {
        return 'denied';
      }

      // Request permission - returns a Promise
      final promise =
          notificationConstructor.callMethod('requestPermission')
              as js.JsObject;
      final result = await _promiseToFuture(promise);
      return result as String? ?? 'default';
    } catch (e) {
      if (kDebugMode) {
        print('Error requesting permission: $e');
      }
      return 'denied';
    }
  }

  Future<dynamic> _promiseToFuture(js.JsObject promise) {
    final completer = Completer<dynamic>();
    promise.callMethod('then', [
      js.allowInterop((result) {
        completer.complete(result);
      }),
      js.allowInterop((error) {
        completer.completeError(error);
      }),
    ]);
    return completer.future;
  }
}
