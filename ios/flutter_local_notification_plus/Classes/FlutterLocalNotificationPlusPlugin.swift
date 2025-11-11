import Flutter
import Foundation
import UserNotifications
import UIKit

/// Flutter Local Notification Plus Plugin for iOS
public class FlutterLocalNotificationPlusPlugin: NSObject, FlutterPlugin, UNUserNotificationCenterDelegate {
    
    /// Register the plugin with Flutter
    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(
            name: "flutter_local_notification_plus",
            binaryMessenger: registrar.messenger()
        )
        let instance = FlutterLocalNotificationPlusPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
        UNUserNotificationCenter.current().delegate = instance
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
        case "setBadgeCount":
            handleSetBadgeCount(call: call, result: result)
        case "getBadgeCount":
            handleGetBadgeCount(call: call, result: result)
        case "clearBadge":
            handleClearBadge(call: call, result: result)
        default:
            result(FlutterMethodNotImplemented)
        }
    }
    
    /// Initialize the notification plugin
    private func handleInitialize(call: FlutterMethodCall, result: @escaping FlutterResult) {
        let options = UNAuthorizationOptions([.alert, .badge, .sound])
        UNUserNotificationCenter.current().requestAuthorization(options: options) { granted, error in
            DispatchQueue.main.async {
                if let error = error {
                    result(FlutterError(code: "INIT_ERROR", message: error.localizedDescription, details: nil))
                } else {
                    result(granted)
                }
            }
        }
    }
    
    /// Show a notification immediately with rich media and actions support
    private func handleShowNotification(call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let id = args["id"] as? Int,
              let title = args["title"] as? String,
              let body = args["body"] as? String else {
            result(FlutterError(code: "INVALID_ARGUMENTS", message: "Invalid arguments", details: nil))
            return
        }
        
        let content = createNotificationContent(from: args)
        let categoryIdentifier = createNotificationCategory(from: args, id: id)
        
        if let categoryIdentifier = categoryIdentifier {
            registerNotificationCategory(identifier: categoryIdentifier, from: args)
            content.categoryIdentifier = categoryIdentifier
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
    
    /// Schedule a notification with flexible scheduling options
    private func handleScheduleNotification(call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let id = args["id"] as? Int,
              let title = args["title"] as? String,
              let body = args["body"] as? String else {
            result(FlutterError(code: "INVALID_ARGUMENTS", message: "Invalid arguments", details: nil))
            return
        }
        
        let content = createNotificationContent(from: args)
        let categoryIdentifier = createNotificationCategory(from: args, id: id)
        
        if let categoryIdentifier = categoryIdentifier {
            registerNotificationCategory(identifier: categoryIdentifier, from: args)
            content.categoryIdentifier = categoryIdentifier
        }
        
        let trigger = createNotificationTrigger(from: args)
        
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
    
    /// Create notification content with rich media support
    private func createNotificationContent(from args: [String: Any]) -> UNMutableNotificationContent {
        let content = UNMutableNotificationContent()
        
        if let title = args["title"] as? String {
            content.title = title
        }
        
        if let body = args["body"] as? String {
            content.body = body
        }
        
        if let subtitle = args["subtitle"] as? String {
            content.subtitle = subtitle
        }
        
        // Badge
        if let badge = args["badge"] as? Int {
            content.badge = NSNumber(value: badge)
        }
        
        // Sound
        if let sound = args["sound"] as? String {
            if sound == "default" {
                content.sound = .default
            } else {
                content.sound = UNNotificationSound(named: UNNotificationSoundName(sound))
            }
        } else {
            content.sound = .default
        }
        
        // Payload
        if let payload = args["payload"] as? String {
            content.userInfo = ["payload": payload, "id": args["id"] ?? 0]
        } else {
            content.userInfo = ["id": args["id"] ?? 0]
        }
        
        // Rich media - Image attachment
        if let imagePath = args["image"] as? String {
            if let attachment = createAttachment(from: imagePath, type: "image") {
                content.attachments = [attachment]
            }
        }
        
        // Rich media - Video attachment
        if let videoPath = args["video"] as? String {
            if let attachment = createAttachment(from: videoPath, type: "video") {
                content.attachments = [attachment]
            }
        }
        
        // Rich media - Audio attachment
        if let audioPath = args["audio"] as? String {
            if let attachment = createAttachment(from: audioPath, type: "audio") {
                content.attachments = [attachment]
            }
        }
        
        // Thread identifier for grouping
        if let threadId = args["threadId"] as? String {
            content.threadIdentifier = threadId
        }
        
        // Summary argument for grouped notifications
        if let summary = args["summary"] as? String {
            content.summaryArgument = summary
        }
        
        return content
    }
    
    /// Create notification attachment for rich media
    private func createAttachment(from path: String, type: String) -> UNNotificationAttachment? {
        let fileManager = FileManager.default
        var attachment: UNNotificationAttachment?
        
        if fileManager.fileExists(atPath: path) {
            let fileURL = URL(fileURLWithPath: path)
            do {
                attachment = try UNNotificationAttachment(
                    identifier: UUID().uuidString,
                    url: fileURL,
                    options: nil
                )
            } catch {
                print("Failed to create attachment: \(error)")
            }
        } else if let url = URL(string: path) {
            // Handle remote URLs by downloading (simplified - in production, download first)
            // For now, we'll just log it
            print("Remote attachment URL: \(url)")
        }
        
        return attachment
    }
    
    /// Create notification category with actions
    private func createNotificationCategory(from args: [String: Any], id: Int) -> String? {
        guard let options = args["options"] as? [String: Any],
              let actions = options["actions"] as? [[String: Any]],
              !actions.isEmpty else {
            return nil
        }
        
        let categoryIdentifier = "category_\(id)"
        return categoryIdentifier
    }
    
    /// Register notification category with actions
    private func registerNotificationCategory(identifier: String, from args: [String: Any]) {
        guard let options = args["options"] as? [String: Any],
              let actionsData = options["actions"] as? [[String: Any]] else {
            return
        }
        
        var notificationActions: [UNNotificationAction] = []
        
        for actionData in actionsData {
            guard let actionId = actionData["id"] as? String ?? actionData["action"] as? String,
                  let title = actionData["title"] as? String else {
                continue
            }
            
            let options: UNNotificationActionOptions = []
            let action = UNNotificationAction(
                identifier: actionId,
                title: title,
                options: options
            )
            notificationActions.append(action)
        }
        
        let category = UNNotificationCategory(
            identifier: identifier,
            actions: notificationActions,
            intentIdentifiers: [],
            options: []
        )
        
        UNUserNotificationCenter.current().setNotificationCategories([category])
    }
    
    /// Create notification trigger with flexible scheduling
    private func createNotificationTrigger(from args: [String: Any]) -> UNNotificationTrigger? {
        guard let options = args["options"] as? [String: Any] else {
            // Default: schedule for specific date
            if let scheduledDateMs = args["scheduledDate"] as? Int64 {
                let scheduledDate = Date(timeIntervalSince1970: TimeInterval(scheduledDateMs) / 1000.0)
                let dateComponents = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: scheduledDate)
                return UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
            }
            return nil
        }
        
        // Recurring notification
        if let repeatInterval = options["repeatInterval"] as? String {
            let repeats = true
            var dateComponents = DateComponents()
            
            switch repeatInterval {
            case "minute":
                dateComponents.second = 0
            case "hour":
                dateComponents.minute = 0
                dateComponents.second = 0
            case "day":
                dateComponents.hour = 0
                dateComponents.minute = 0
                dateComponents.second = 0
            case "week":
                dateComponents.weekday = Calendar.current.component(.weekday, from: Date())
                dateComponents.hour = 0
                dateComponents.minute = 0
                dateComponents.second = 0
            case "month":
                dateComponents.day = Calendar.current.component(.day, from: Date())
                dateComponents.hour = 0
                dateComponents.minute = 0
                dateComponents.second = 0
            default:
                break
            }
            
            if let scheduledDateMs = args["scheduledDate"] as? Int64 {
                let scheduledDate = Date(timeIntervalSince1970: TimeInterval(scheduledDateMs) / 1000.0)
                let baseComponents = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: scheduledDate)
                dateComponents.year = baseComponents.year
                dateComponents.month = baseComponents.month
                dateComponents.day = baseComponents.day ?? dateComponents.day
                dateComponents.hour = baseComponents.hour ?? dateComponents.hour
                dateComponents.minute = baseComponents.minute ?? dateComponents.minute
            }
            
            return UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: repeats)
        }
        
        // Time interval trigger
        if let intervalSeconds = options["interval"] as? Double {
            return UNTimeIntervalNotificationTrigger(timeInterval: intervalSeconds, repeats: options["repeats"] as? Bool ?? false)
        }
        
        // Default: specific date
        if let scheduledDateMs = args["scheduledDate"] as? Int64 {
            let scheduledDate = Date(timeIntervalSince1970: TimeInterval(scheduledDateMs) / 1000.0)
            let dateComponents = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: scheduledDate)
            return UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
        }
        
        return nil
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
                    
                    if let badge = request.content.badge {
                        notification["badge"] = badge.intValue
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
        var options: UNAuthorizationOptions = []
        
        if let args = call.arguments as? [String: Any] {
            if args["alert"] as? Bool ?? true {
                options.insert(.alert)
            }
            if args["badge"] as? Bool ?? true {
                options.insert(.badge)
            }
            if args["sound"] as? Bool ?? true {
                options.insert(.sound)
            }
        } else {
            options = [.alert, .badge, .sound]
        }
        
        UNUserNotificationCenter.current().requestAuthorization(options: options) { granted, error in
            DispatchQueue.main.async {
                if let error = error {
                    result(FlutterError(code: "PERMISSION_ERROR", message: error.localizedDescription, details: nil))
                } else {
                    result(granted)
                }
            }
        }
    }
    
    /// Set badge count
    private func handleSetBadgeCount(call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let count = args["count"] as? Int else {
            result(FlutterError(code: "INVALID_ARGUMENTS", message: "Invalid arguments", details: nil))
            return
        }
        
        DispatchQueue.main.async {
            UIApplication.shared.applicationIconBadgeNumber = count
            result(nil)
        }
    }
    
    /// Get badge count
    private func handleGetBadgeCount(call: FlutterMethodCall, result: @escaping FlutterResult) {
        DispatchQueue.main.async {
            let count = UIApplication.shared.applicationIconBadgeNumber
            result(count)
        }
    }
    
    /// Clear badge
    private func handleClearBadge(call: FlutterMethodCall, result: @escaping FlutterResult) {
        DispatchQueue.main.async {
            UIApplication.shared.applicationIconBadgeNumber = 0
            result(nil)
        }
    }
    
    // MARK: - UNUserNotificationCenterDelegate
    
    public func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        if #available(iOS 14.0, *) {
            completionHandler([.banner, .badge, .sound])
        } else {
            // For iOS 13 and earlier, use .alert instead of .banner
            completionHandler([.alert, .badge, .sound])
        }
    }
    
    public func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        completionHandler()
    }
}
