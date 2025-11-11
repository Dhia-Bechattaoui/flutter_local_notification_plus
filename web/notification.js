// Web notification implementation using browser Notification API
(function() {
  'use strict';

  // Store scheduled notifications
  const scheduledNotifications = new Map();
  let notificationPermission = 'default';

  // Check if notifications are supported
  function isNotificationSupported() {
    return 'Notification' in window;
  }

  // Get current permission status
  function getNotificationPermission() {
    if (!isNotificationSupported()) {
      return 'denied';
    }
    return Notification.permission || 'default';
  }

  // Request notification permission
  function requestNotificationPermission() {
    if (!isNotificationSupported()) {
      return Promise.resolve(false);
    }

    if (Notification.permission === 'granted') {
      return Promise.resolve(true);
    }

    if (Notification.permission === 'denied') {
      return Promise.resolve(false);
    }

    return Notification.requestPermission().then(function(permission) {
      return permission === 'granted';
    });
  }

  // Show a notification
  function showNotification(id, title, body, options) {
    if (!isNotificationSupported()) {
      throw new Error('Notifications not supported');
    }

    if (Notification.permission !== 'granted') {
      throw new Error('Notification permission not granted');
    }

    const notificationOptions = {
      body: body,
      icon: options?.icon || '/favicon.png',
      badge: options?.badge || '/favicon.png',
      tag: options?.tag || String(id),
      requireInteraction: options?.requireInteraction || false,
      silent: options?.silent || false,
      timestamp: Date.now(),
      data: {
        id: id,
        payload: options?.payload || null
      }
    };

    if (options?.image) {
      notificationOptions.image = options.image;
    }

    if (options?.actions && Array.isArray(options.actions)) {
      notificationOptions.actions = options.actions.map(function(action) {
        return {
          action: action.id || action.action,
          title: action.title,
          icon: action.icon
        };
      });
    }

    const notification = new Notification(title, notificationOptions);

    // Handle notification click
    notification.onclick = function(event) {
      event.preventDefault();
      if (options?.onClick) {
        options.onClick(id, options.payload);
      }
      window.focus();
      notification.close();
    };

    // Handle action clicks
    if (options?.onActionClick) {
      notification.addEventListener('notificationclick', function(event) {
        if (event.action && options.onActionClick) {
          options.onActionClick(event.action, id, options.payload);
        }
      });
    }

    // Auto close after timeout
    if (options?.autoClose !== false) {
      const timeout = options?.timeout || 5000;
      setTimeout(function() {
        notification.close();
      }, timeout);
    }

    return notification;
  }

  // Schedule a notification
  function scheduleNotification(id, title, body, scheduledDate, options) {
    const now = Date.now();
    const delay = scheduledDate - now;

    if (delay <= 0) {
      return showNotification(id, title, body, options);
    }

    const timeoutId = setTimeout(function() {
      showNotification(id, title, body, options);
      scheduledNotifications.delete(id);
    }, delay);

    scheduledNotifications.set(id, timeoutId);
    return timeoutId;
  }

  // Cancel a scheduled notification
  function cancelNotification(id) {
    const timeoutId = scheduledNotifications.get(id);
    if (timeoutId) {
      clearTimeout(timeoutId);
      scheduledNotifications.delete(id);
      return true;
    }
    return false;
  }

  // Cancel all scheduled notifications
  function cancelAllNotifications() {
    scheduledNotifications.forEach(function(timeoutId) {
      clearTimeout(timeoutId);
    });
    scheduledNotifications.clear();
  }

  // Get pending notifications
  function getPendingNotifications() {
    return Array.from(scheduledNotifications.keys()).map(function(id) {
      return { id: id };
    });
  }

  // Expose API to Dart
  window.flutterLocalNotificationPlus = {
    isNotificationSupported: isNotificationSupported,
    getNotificationPermission: getNotificationPermission,
    requestNotificationPermission: requestNotificationPermission,
    showNotification: showNotification,
    scheduleNotification: scheduleNotification,
    cancelNotification: cancelNotification,
    cancelAllNotifications: cancelAllNotifications,
    getPendingNotifications: getPendingNotifications
  };
})();

