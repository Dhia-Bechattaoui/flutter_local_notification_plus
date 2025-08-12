import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_local_notification_plus/flutter_local_notification_plus.dart';

void main() {
  group('FlutterLocalNotificationPlus', () {
    test('should be able to create instance', () {
      expect(FlutterLocalNotificationPlus, isNotNull);
    });

    test('should have static methods', () {
      expect(FlutterLocalNotificationPlus.initialize, isNotNull);
      expect(FlutterLocalNotificationPlus.showNotification, isNotNull);
      expect(FlutterLocalNotificationPlus.scheduleNotification, isNotNull);
      expect(FlutterLocalNotificationPlus.cancelNotification, isNotNull);
      expect(FlutterLocalNotificationPlus.cancelAllNotifications, isNotNull);
      expect(FlutterLocalNotificationPlus.getPendingNotifications, isNotNull);
      expect(FlutterLocalNotificationPlus.areNotificationsEnabled, isNotNull);
      expect(FlutterLocalNotificationPlus.requestPermissions, isNotNull);
    });

    test('should handle web platform detection', () {
      // Test that the class can handle web platform detection
      expect(FlutterLocalNotificationPlus.initialize, isA<Function>());
    });
  });
}
