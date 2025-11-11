#ifndef FLUTTER_PLUGIN_FLUTTER_LOCAL_NOTIFICATION_PLUS_PLUGIN_H_
#define FLUTTER_PLUGIN_FLUTTER_LOCAL_NOTIFICATION_PLUS_PLUGIN_H_

#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_windows.h>

#include <memory>

namespace flutter_local_notification_plus {

class FlutterLocalNotificationPlusPlugin : public flutter::Plugin {
 public:
  static void RegisterWithRegistrar(flutter::PluginRegistrarWindows *registrar);

  FlutterLocalNotificationPlusPlugin();

  virtual ~FlutterLocalNotificationPlusPlugin();

  // Disallow copy and assign.
  FlutterLocalNotificationPlusPlugin(const FlutterLocalNotificationPlusPlugin&) = delete;
  FlutterLocalNotificationPlusPlugin& operator=(const FlutterLocalNotificationPlusPlugin&) = delete;

 private:
  void HandleMethodCall(
      const flutter::MethodCall<flutter::EncodableValue> &method_call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);
};

}  // namespace flutter_local_notification_plus

#endif  // FLUTTER_PLUGIN_FLUTTER_LOCAL_NOTIFICATION_PLUS_PLUGIN_H_

