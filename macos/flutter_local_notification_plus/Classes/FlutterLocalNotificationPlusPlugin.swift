import Flutter
import Foundation
import UserNotifications

/// Flutter Local Notification Plus Plugin for macOS
public class FlutterLocalNotificationPlusPlugin: NSObject, FlutterPlugin {
    
    /// Register the plugin with Flutter
    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(
            name: "flutter_local_notification_plus",
            binaryMessenger: registrar.messenger()
        )
        let instance = FlutterLocalNotificationPlusPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
    }
    
    /// Handle method calls from Flutter
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "initialize":
            handleInitialize(call: call, result: result)
        case "showNotification":
            handleShowNotification(call: call, result: result)
        case "scheduleNotification":
            handleScheduleNotification(call: call, result: result)
        case "cancelNotification":
            handleCancelNotification(call: call, result: result)
        case "cancelAllNotifications":
            handleCancelAllNotifications(call: call, result: result)
        case "getPendingNotifications":
            handleGetPendingNotifications(call: call, result: result)
        case "areNotificationsEnabled":
            handleAreNotificationsEnabled(call: call, result: result)
        case "requestPermissions":
            handleRequestPermissions(call: call, result: result)
        default:
            result(FlutterMethodNotImplemented)
        }
    }
    
    /// Initialize the notification plugin
    private func handleInitialize(call: FlutterMethodCall, result: @escaping FlutterResult) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            DispatchQueue.main.async {
                if let error = error {
                    result(FlutterError(code: "INIT_ERROR", message: error.localizedDescription, details: nil))
                } else {
                    result(granted)
                }
            }
        }
    }
    
    /// Show a notification immediately
    private func handleShowNotification(call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let id = args["id"] as? Int,
              let title = args["title"] as? String,
              let body = args["body"] as? String else {
            result(FlutterError(code: "INVALID_ARGUMENTS", message: "Invalid arguments", details: nil))
            return
        }
        
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        
        if let payload = args["payload"] as? String {
            content.userInfo = ["payload": payload]
        }
        
        let request = UNNotificationRequest(
            identifier: String(id),
            content: content,
            trigger: nil
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            DispatchQueue.main.async {
                if let error = error {
                    result(FlutterError(code: "NOTIFICATION_ERROR", message: error.localizedDescription, details: nil))
                } else {
                    result(nil)
                }
            }
        }
    }
    
    /// Schedule a notification
    private func handleScheduleNotification(call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let id = args["id"] as? Int,
              let title = args["title"] as? String,
              let body = args["body"] as? String,
              let scheduledDateMs = args["scheduledDate"] as? Int64 else {
            result(FlutterError(code: "INVALID_ARGUMENTS", message: "Invalid arguments", details: nil))
            return
        }
        
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        
        if let payload = args["payload"] as? String {
            content.userInfo = ["payload": payload]
        }
        
        let scheduledDate = Date(timeIntervalSince1970: TimeInterval(scheduledDateMs) / 1000.0)
        let trigger = UNCalendarNotificationTrigger(
            dateMatching: Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: scheduledDate),
            repeats: false
        )
        
        let request = UNNotificationRequest(
            identifier: String(id),
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            DispatchQueue.main.async {
                if let error = error {
                    result(FlutterError(code: "SCHEDULE_ERROR", message: error.localizedDescription, details: nil))
                } else {
                    result(nil)
                }
            }
        }
    }
    
    /// Cancel a specific notification
    private func handleCancelNotification(call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let id = args["id"] as? Int else {
            result(FlutterError(code: "INVALID_ARGUMENTS", message: "Invalid arguments", details: nil))
            return
        }
        
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [String(id)])
        result(nil)
    }
    
    /// Cancel all notifications
    private func handleCancelAllNotifications(call: FlutterMethodCall, result: @escaping FlutterResult) {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        result(nil)
    }
    
    /// Get pending notifications
    private func handleGetPendingNotifications(call: FlutterMethodCall, result: @escaping FlutterResult) {
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            DispatchQueue.main.async {
                let notifications = requests.map { request -> [String: Any] in
                    var notification: [String: Any] = [
                        "id": Int(request.identifier) ?? 0,
                        "title": request.content.title,
                        "body": request.content.body
                    ]
                    
                    if let payload = request.content.userInfo["payload"] as? String {
                        notification["payload"] = payload
                    }
                    
                    return notification
                }
                result(notifications)
            }
        }
    }
    
    /// Check if notifications are enabled
    private func handleAreNotificationsEnabled(call: FlutterMethodCall, result: @escaping FlutterResult) {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                let enabled = settings.authorizationStatus == .authorized
                result(enabled)
            }
        }
    }
    
    /// Request notification permissions
    private func handleRequestPermissions(call: FlutterMethodCall, result: @escaping FlutterResult) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            DispatchQueue.main.async {
                if let error = error {
                    result(FlutterError(code: "PERMISSION_ERROR", message: error.localizedDescription, details: nil))
                } else {
                    result(granted)
                }
            }
        }
    }
}
