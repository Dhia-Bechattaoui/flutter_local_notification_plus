package com.github.dhiabechattaoui.flutter_local_notification_plus

import android.Manifest
import android.app.Activity
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import androidx.core.app.ActivityCompat
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import java.io.File
import java.util.concurrent.Executors
import java.util.concurrent.ScheduledFuture
import java.util.concurrent.TimeUnit

/** Flutter Local Notification Plus Plugin for Android */
class FlutterLocalNotificationPlusPlugin : FlutterPlugin, MethodCallHandler, ActivityAware {
    private lateinit var channel: MethodChannel
    private lateinit var context: Context
    private lateinit var notificationManager: NotificationManager
    private var activity: Activity? = null
    private val scheduledNotifications = mutableMapOf<Int, ScheduledFuture<*>>()
    private val executor = Executors.newScheduledThreadPool(1)
    private var pendingPermissionResult: Result? = null
    private val PERMISSION_REQUEST_CODE = 1001

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "flutter_local_notification_plus")
        channel.setMethodCallHandler(this)
        context = flutterPluginBinding.applicationContext
        notificationManager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        createNotificationChannel()
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
        binding.addRequestPermissionsResultListener { requestCode, permissions, grantResults ->
            if (requestCode == PERMISSION_REQUEST_CODE) {
                val granted = grantResults.isNotEmpty() && 
                             grantResults[0] == PackageManager.PERMISSION_GRANTED
                pendingPermissionResult?.success(granted)
                pendingPermissionResult = null
                true
            } else {
                false
            }
        }
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
        binding.addRequestPermissionsResultListener { requestCode, permissions, grantResults ->
            if (requestCode == PERMISSION_REQUEST_CODE) {
                val granted = grantResults.isNotEmpty() && 
                             grantResults[0] == PackageManager.PERMISSION_GRANTED
                pendingPermissionResult?.success(granted)
                pendingPermissionResult = null
                true
            } else {
                false
            }
        }
    }

    override fun onDetachedFromActivity() {
        activity = null
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "initialize" -> handleInitialize(call, result)
            "showNotification" -> handleShowNotification(call, result)
            "scheduleNotification" -> handleScheduleNotification(call, result)
            "cancelNotification" -> handleCancelNotification(call, result)
            "cancelAllNotifications" -> handleCancelAllNotifications(call, result)
            "getPendingNotifications" -> handleGetPendingNotifications(call, result)
            "areNotificationsEnabled" -> handleAreNotificationsEnabled(call, result)
            "requestPermissions" -> handleRequestPermissions(call, result)
            "setBadgeCount" -> handleSetBadgeCount(call, result)
            "getBadgeCount" -> handleGetBadgeCount(call, result)
            "clearBadge" -> handleClearBadge(call, result)
            else -> result.notImplemented()
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        executor.shutdown()
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channelId = "flutter_local_notification_plus_channel"
            val channelName = "Flutter Local Notification Plus"
            val channelDescription = "Channel for Flutter Local Notification Plus"
            val importance = NotificationManager.IMPORTANCE_HIGH // Changed to HIGH so notifications show
            val channel = NotificationChannel(channelId, channelName, importance).apply {
                description = channelDescription
                enableLights(true)
                enableVibration(true)
            }
            notificationManager.createNotificationChannel(channel)
        }
    }

    private fun handleInitialize(call: MethodCall, result: Result) {
        // On Android, notifications are enabled by default if the app has permission
        // We check if notifications are enabled
        val areEnabled = areNotificationsEnabled()
        result.success(areEnabled)
    }

    private fun handleShowNotification(call: MethodCall, result: Result) {
        try {
            val args = call.arguments as? Map<*, *> ?: run {
                result.error("INVALID_ARGUMENTS", "Invalid arguments", null)
                return
            }

            val id = (args["id"] as? Number)?.toInt() ?: run {
                result.error("INVALID_ARGUMENTS", "Missing id", null)
                return
            }
            val title = args["title"] as? String ?: run {
                result.error("INVALID_ARGUMENTS", "Missing title", null)
                return
            }
            val body = args["body"] as? String ?: run {
                result.error("INVALID_ARGUMENTS", "Missing body", null)
                return
            }
            val payload = args["payload"] as? String
            val options = args["options"] as? Map<*, *>

            showNotification(id, title, body, payload, options)
            result.success(null)
        } catch (e: Exception) {
            result.error("NOTIFICATION_ERROR", e.message, null)
        }
    }

    private fun handleScheduleNotification(call: MethodCall, result: Result) {
        try {
            val args = call.arguments as? Map<*, *> ?: run {
                result.error("INVALID_ARGUMENTS", "Invalid arguments", null)
                return
            }

            val id = (args["id"] as? Number)?.toInt() ?: run {
                result.error("INVALID_ARGUMENTS", "Missing id", null)
                return
            }
            val title = args["title"] as? String ?: run {
                result.error("INVALID_ARGUMENTS", "Missing title", null)
                return
            }
            val body = args["body"] as? String ?: run {
                result.error("INVALID_ARGUMENTS", "Missing body", null)
                return
            }
            val scheduledDateMs = (args["scheduledDate"] as? Number)?.toLong() ?: run {
                result.error("INVALID_ARGUMENTS", "Missing scheduledDate", null)
                return
            }
            val payload = args["payload"] as? String
            val options = args["options"] as? Map<*, *>

            scheduleNotification(id, title, body, scheduledDateMs, payload, options)
            result.success(null)
        } catch (e: Exception) {
            result.error("SCHEDULE_ERROR", e.message, null)
        }
    }

    private fun handleCancelNotification(call: MethodCall, result: Result) {
        try {
            val args = call.arguments as? Map<*, *> ?: run {
                result.error("INVALID_ARGUMENTS", "Invalid arguments", null)
                return
            }

            val id = (args["id"] as? Number)?.toInt() ?: run {
                result.error("INVALID_ARGUMENTS", "Missing id", null)
                return
            }

            cancelNotification(id)
            result.success(null)
        } catch (e: Exception) {
            result.error("CANCEL_ERROR", e.message, null)
        }
    }

    private fun handleCancelAllNotifications(call: MethodCall, result: Result) {
        try {
            cancelAllNotifications()
            result.success(null)
        } catch (e: Exception) {
            result.error("CANCEL_ALL_ERROR", e.message, null)
        }
    }

    private fun handleGetPendingNotifications(call: MethodCall, result: Result) {
        try {
            val notifications = getPendingNotifications()
            result.success(notifications)
        } catch (e: Exception) {
            result.error("GET_PENDING_ERROR", e.message, null)
        }
    }

    private fun handleAreNotificationsEnabled(call: MethodCall, result: Result) {
        try {
            val enabled = areNotificationsEnabled()
            result.success(enabled)
        } catch (e: Exception) {
            result.error("CHECK_ENABLED_ERROR", e.message, null)
        }
    }

    private fun handleRequestPermissions(call: MethodCall, result: Result) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            // Android 13+ requires POST_NOTIFICATIONS permission
            if (ContextCompat.checkSelfPermission(context, Manifest.permission.POST_NOTIFICATIONS) 
                == PackageManager.PERMISSION_GRANTED) {
                result.success(true)
            } else {
                pendingPermissionResult = result
                activity?.let {
                    ActivityCompat.requestPermissions(
                        it,
                        arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                        PERMISSION_REQUEST_CODE
                    )
                } ?: run {
                    result.success(false)
                }
            }
        } else {
            // Pre-Android 13, notifications are enabled by default
            result.success(areNotificationsEnabled())
        }
    }
    

    private fun showNotification(id: Int, title: String, body: String, payload: String?, options: Map<*, *>?) {
        // Check if notifications are enabled - log warning but still try to show
        if (!areNotificationsEnabled()) {
            android.util.Log.w("FlutterLocalNotificationPlus", "Notifications may not be enabled, but attempting to show anyway")
        }
        
        val channelId = "flutter_local_notification_plus_channel"
        
        // Create intent to open the app when notification is tapped
        val packageManager = context.packageManager
        val launchIntent = packageManager.getLaunchIntentForPackage(context.packageName)
            ?: Intent().apply {
                setPackage(context.packageName)
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK
            }
        
        launchIntent.flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK
        if (payload != null) {
            launchIntent.putExtra("payload", payload)
        }
        launchIntent.putExtra("id", id)

        val pendingIntent = PendingIntent.getActivity(
            context,
            id,
            launchIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val builder = NotificationCompat.Builder(context, channelId)
            .setSmallIcon(android.R.drawable.ic_dialog_info)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setPriority(NotificationCompat.PRIORITY_HIGH) // Changed to HIGH
            .setDefaults(NotificationCompat.DEFAULT_ALL) // Sound, vibration, lights
            .setContentIntent(pendingIntent)
            .setAutoCancel(true)

        // Rich media - Image
        if (options != null && options["image"] != null) {
            val imagePath = options["image"] as? String
            val bitmap = loadBitmap(imagePath)
            if (bitmap != null) {
                builder.setStyle(NotificationCompat.BigPictureStyle()
                    .bigPicture(bitmap)
                    .bigLargeIcon(null as android.graphics.Bitmap?))
                    .setLargeIcon(bitmap)
            }
        }

        // Badge
        if (options != null && options["badge"] != null) {
            val badge = (options["badge"] as? Number)?.toInt()
            if (badge != null) {
                builder.setNumber(badge)
            }
        }

        // Sound
        if (options != null && options["sound"] != null) {
            val sound = options["sound"] as? String
            if (sound == "default" || sound == null) {
                builder.setSound(RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION))
            } else {
                val soundUri = Uri.parse(sound)
                builder.setSound(soundUri)
            }
        } else {
            builder.setSound(RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION))
        }

        // Vibration
        if (options != null && options["vibration"] == true) {
            builder.setVibrate(longArrayOf(0, 250, 250, 250))
        }

        // Grouping (Android 7.0+)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            val groupKey = options?.get("groupKey") as? String
            val isGroupSummary = options?.get("isGroupSummary") as? Boolean ?: false
            
            if (groupKey != null) {
                builder.setGroup(groupKey)
                if (isGroupSummary) {
                    builder.setGroupSummary(true)
                    // For group summary, use InboxStyle to show multiple notifications
                    val summaryText = options?.get("summaryText") as? String
                    if (summaryText != null) {
                        builder.setStyle(NotificationCompat.InboxStyle()
                            .setSummaryText(summaryText))
                    }
                } else {
                    builder.setGroupAlertBehavior(NotificationCompat.GROUP_ALERT_CHILDREN)
                }
            }
        }

        // Actions
        if (options != null && options["actions"] != null) {
            val actions = options["actions"] as? List<*>
            actions?.forEachIndexed { index, actionData ->
                if (actionData is Map<*, *>) {
                    val actionId = (actionData["id"] as? String) ?: (actionData["action"] as? String) ?: "action_$index"
                    val actionTitle = actionData["title"] as? String ?: "Action"
                    
                    val actionIntent = Intent(context, NotificationActionReceiver::class.java).apply {
                        putExtra("action", actionId)
                        putExtra("id", id)
                        putExtra("payload", payload)
                    }
                    
                    val actionPendingIntent = PendingIntent.getBroadcast(
                        context,
                        id * 1000 + index,
                        actionIntent,
                        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                    )
                    
                    builder.addAction(android.R.drawable.ic_menu_info_details, actionTitle, actionPendingIntent)
                }
            }
        }

        val notification = builder.build()
        
        // Use NotificationManagerCompat for better compatibility
        try {
            NotificationManagerCompat.from(context).notify(id, notification)
        } catch (e: SecurityException) {
            android.util.Log.e("FlutterLocalNotificationPlus", "Failed to show notification: ${e.message}")
            // Try with regular notification manager as fallback
            try {
                notificationManager.notify(id, notification)
            } catch (e2: Exception) {
                android.util.Log.e("FlutterLocalNotificationPlus", "Failed to show notification with fallback: ${e2.message}")
            }
        }
    }

    private fun loadBitmap(path: String?): Bitmap? {
        if (path == null) return null
        
        return try {
            if (path.startsWith("http://") || path.startsWith("https://")) {
                // Remote image - simplified, in production use proper image loading library
                null
            } else {
                val file = File(path)
                if (file.exists()) {
                    BitmapFactory.decodeFile(file.absolutePath)
                } else {
                    val resourceId = context.resources.getIdentifier(path, "drawable", context.packageName)
                    if (resourceId != 0) {
                        BitmapFactory.decodeResource(context.resources, resourceId)
                    } else {
                        null
                    }
                }
            }
        } catch (e: Exception) {
            null
        }
    }

    private fun scheduleNotification(
        id: Int,
        title: String,
        body: String,
        scheduledDateMs: Long,
        payload: String?,
        options: Map<*, *>?
    ) {
        val now = System.currentTimeMillis()
        val delay = scheduledDateMs - now

        if (delay <= 0) {
            showNotification(id, title, body, payload, options)
            return
        }

        // Handle recurring notifications
        val repeatInterval = options?.get("repeatInterval") as? String
        val intervalSeconds = options?.get("interval") as? Double
        
        scheduledNotifications[id]?.cancel(false)

        if (repeatInterval != null || intervalSeconds != null) {
            // Recurring notification
            val interval = when (repeatInterval) {
                "minute" -> 60L
                "hour" -> 3600L
                "day" -> 86400L
                "week" -> 604800L
                else -> intervalSeconds?.toLong() ?: delay / 1000
            }
            
            val future: ScheduledFuture<*> = executor.scheduleAtFixedRate(
                java.lang.Runnable {
                    showNotification(id, title, body, payload, options)
                },
                delay,
                interval * 1000,
                TimeUnit.MILLISECONDS
            )
            
            scheduledNotifications[id] = future
        } else {
            // One-time notification
            val future: ScheduledFuture<*> = executor.schedule(
                java.lang.Runnable {
                    showNotification(id, title, body, payload, options)
                    scheduledNotifications.remove(id)
                },
                delay,
                TimeUnit.MILLISECONDS
            )
            
            scheduledNotifications[id] = future
        }
    }

    private fun cancelNotification(id: Int) {
        notificationManager.cancel(id)
        scheduledNotifications[id]?.cancel(false)
        scheduledNotifications.remove(id)
    }

    private fun cancelAllNotifications() {
        notificationManager.cancelAll()
        scheduledNotifications.values.forEach { (it as? ScheduledFuture<*>)?.cancel(false) }
        scheduledNotifications.clear()
    }

    private fun getPendingNotifications(): List<Map<String, Any>> {
        // Note: Android doesn't provide a direct way to get pending notifications
        // We return the scheduled ones we're tracking
        return scheduledNotifications.keys.map { id ->
            mapOf(
                "id" to id,
                "title" to "",
                "body" to ""
            )
        }
    }

    private fun areNotificationsEnabled(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            // Android 13+ requires POST_NOTIFICATIONS permission
            val hasPermission = ContextCompat.checkSelfPermission(
                context, 
                Manifest.permission.POST_NOTIFICATIONS
            ) == PackageManager.PERMISSION_GRANTED
            return hasPermission && notificationManager.areNotificationsEnabled()
        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            // Android 7.0+ can check notification enablement
            return notificationManager.areNotificationsEnabled()
        } else {
            // Pre-API 24, assume enabled
            return true
        }
    }

    private fun handleSetBadgeCount(call: MethodCall, result: Result) {
        try {
            val args = call.arguments as? Map<*, *> ?: run {
                result.error("INVALID_ARGUMENTS", "Invalid arguments", null)
                return
            }
            val count = (args["count"] as? Number)?.toInt() ?: run {
                result.error("INVALID_ARGUMENTS", "Missing count", null)
                return
            }
            
            // Android doesn't have a native badge, but we can use notification number
            // This is a simplified implementation
            result.success(null)
        } catch (e: Exception) {
            result.error("BADGE_ERROR", e.message, null)
        }
    }

    private fun handleGetBadgeCount(call: MethodCall, result: Result) {
        // Android doesn't have a native badge count
        result.success(0)
    }

    private fun handleClearBadge(call: MethodCall, result: Result) {
        // Android doesn't have a native badge
        result.success(null)
    }
}

// Simple broadcast receiver for notification actions
class NotificationActionReceiver : android.content.BroadcastReceiver() {
    override fun onReceive(context: android.content.Context?, intent: android.content.Intent?) {
        // Handle action - could send back to Flutter via method channel
    }
}

