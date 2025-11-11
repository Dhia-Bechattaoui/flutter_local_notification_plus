#include <flutter_linux/flutter_linux.h>
#include <gtk/gtk.h>
#include <sys/utsname.h>
#include <cstring>
#include <memory>
#include <map>
#include <thread>
#include <chrono>

#define FLUTTER_LOCAL_NOTIFICATION_PLUS_PLUGIN(obj) \
  (G_TYPE_CHECK_INSTANCE_CAST((obj), flutter_local_notification_plus_plugin_get_type(), \
                              FlutterLocalNotificationPlusPlugin))

struct _FlutterLocalNotificationPlusPlugin {
  GObject parent_instance;
};

G_DEFINE_TYPE(FlutterLocalNotificationPlusPlugin, flutter_local_notification_plus_plugin, g_object_get_type())

static void flutter_local_notification_plus_plugin_iface_init(
    FlPluginInterface* iface) {
  iface->handle_method_call = flutter_local_notification_plus_plugin_handle_method_call;
}

static void flutter_local_notification_plus_plugin_class_init(
    FlutterLocalNotificationPlusPluginClass* klass) {}

static void flutter_local_notification_plus_plugin_init(
    FlutterLocalNotificationPlusPlugin* self) {}

static void show_notification(int id, const gchar* title, const gchar* body) {
  // Use libnotify for Linux notifications
  // Simplified implementation
  GtkWidget* dialog = gtk_message_dialog_new(
      NULL,
      GTK_DIALOG_MODAL,
      GTK_MESSAGE_INFO,
      GTK_BUTTONS_OK,
      "%s\n\n%s",
      title,
      body);
  gtk_dialog_run(GTK_DIALOG(dialog));
  gtk_widget_destroy(dialog);
}

static void flutter_local_notification_plus_plugin_handle_method_call(
    FlutterLocalNotificationPlusPlugin* self,
    FlMethodCall* method_call) {
  const gchar* method = fl_method_call_get_name(method_call);
  FlValue* args = fl_method_call_get_args(method_call);

  g_autoptr(FlMethodResponse) response = nullptr;

  if (strcmp(method, "initialize") == 0) {
    response = FL_METHOD_RESPONSE(fl_method_success_response_new(fl_value_new_bool(true)));
  } else if (strcmp(method, "showNotification") == 0) {
    FlValue* id_value = fl_value_lookup_string(args, "id");
    FlValue* title_value = fl_value_lookup_string(args, "title");
    FlValue* body_value = fl_value_lookup_string(args, "body");
    
    if (id_value && title_value && body_value) {
      int id = fl_value_get_int(id_value);
      const gchar* title = fl_value_get_string(title_value);
      const gchar* body = fl_value_get_string(body_value);
      show_notification(id, title, body);
      response = FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
    } else {
      response = FL_METHOD_RESPONSE(fl_method_error_response_new(
          "INVALID_ARGUMENTS", "Invalid arguments", nullptr));
    }
  } else if (strcmp(method, "scheduleNotification") == 0) {
    FlValue* id_value = fl_value_lookup_string(args, "id");
    FlValue* title_value = fl_value_lookup_string(args, "title");
    FlValue* body_value = fl_value_lookup_string(args, "body");
    FlValue* scheduled_date_value = fl_value_lookup_string(args, "scheduledDate");
    
    if (id_value && title_value && body_value && scheduled_date_value) {
      // Schedule notification - simplified
      response = FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
    } else {
      response = FL_METHOD_RESPONSE(fl_method_error_response_new(
          "INVALID_ARGUMENTS", "Invalid arguments", nullptr));
    }
  } else if (strcmp(method, "cancelNotification") == 0) {
    response = FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
  } else if (strcmp(method, "cancelAllNotifications") == 0) {
    response = FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
  } else if (strcmp(method, "areNotificationsEnabled") == 0) {
    response = FL_METHOD_RESPONSE(fl_method_success_response_new(fl_value_new_bool(true)));
  } else if (strcmp(method, "requestPermissions") == 0) {
    response = FL_METHOD_RESPONSE(fl_method_success_response_new(fl_value_new_bool(true)));
  } else if (strcmp(method, "getPendingNotifications") == 0) {
    response = FL_METHOD_RESPONSE(fl_method_success_response_new(fl_value_new_list()));
  } else {
    response = FL_METHOD_RESPONSE(fl_method_not_implemented_response_new());
  }

  fl_method_call_respond(method_call, response, nullptr);
}

void flutter_local_notification_plus_plugin_register_with_registrar(
    FlPluginRegistrar* registrar) {
  FlutterLocalNotificationPlusPlugin* plugin = FLUTTER_LOCAL_NOTIFICATION_PLUS_PLUGIN(
      g_object_new(flutter_local_notification_plus_plugin_get_type(), nullptr));

  fl_plugin_registrar_add_plugin(registrar, FL_PLUGIN(plugin));
  g_object_unref(plugin);
}

