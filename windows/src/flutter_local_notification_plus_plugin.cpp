#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_windows.h>
#include <flutter/standard_method_codec.h>
#include <windows.h>
#include <memory>
#include <map>
#include <thread>
#include <chrono>

namespace {

class FlutterLocalNotificationPlusPlugin : public flutter::Plugin {
 public:
  static void RegisterWithRegistrar(flutter::PluginRegistrarWindows *registrar);

  FlutterLocalNotificationPlusPlugin();

  virtual ~FlutterLocalNotificationPlusPlugin();

 private:
  void HandleMethodCall(
      const flutter::MethodCall<flutter::EncodableValue> &method_call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);

  void ShowNotification(int id, const std::string& title, const std::string& body);
  void ScheduleNotification(int id, const std::string& title, const std::string& body, int64_t scheduledDate);
  void CancelNotification(int id);
  void CancelAllNotifications();
};

void FlutterLocalNotificationPlusPlugin::RegisterWithRegistrar(
    flutter::PluginRegistrarWindows *registrar) {
  auto channel =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          registrar->messenger(), "flutter_local_notification_plus",
          &flutter::StandardMethodCodec::GetInstance());

  auto plugin = std::make_unique<FlutterLocalNotificationPlusPlugin>();

  channel->SetMethodCallHandler(
      [plugin_pointer = plugin.get()](const auto &call, auto result) {
        plugin_pointer->HandleMethodCall(call, std::move(result));
      });

  registrar->AddPlugin(std::move(plugin));
}

FlutterLocalNotificationPlusPlugin::FlutterLocalNotificationPlusPlugin() {}

FlutterLocalNotificationPlusPlugin::~FlutterLocalNotificationPlusPlugin() {}

void FlutterLocalNotificationPlusPlugin::HandleMethodCall(
    const flutter::MethodCall<flutter::EncodableValue> &method_call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  if (method_call.method_name().compare("initialize") == 0) {
    result->Success(flutter::EncodableValue(true));
  } else if (method_call.method_name().compare("showNotification") == 0) {
    const auto* args = std::get_if<flutter::EncodableMap>(method_call.arguments());
    if (args) {
      auto id = std::get<int>(args->at(flutter::EncodableValue("id")));
      auto title = std::get<std::string>(args->at(flutter::EncodableValue("title")));
      auto body = std::get<std::string>(args->at(flutter::EncodableValue("body")));
      ShowNotification(id, title, body);
      result->Success();
    } else {
      result->Error("INVALID_ARGUMENTS", "Invalid arguments");
    }
  } else if (method_call.method_name().compare("scheduleNotification") == 0) {
    const auto* args = std::get_if<flutter::EncodableMap>(method_call.arguments());
    if (args) {
      auto id = std::get<int>(args->at(flutter::EncodableValue("id")));
      auto title = std::get<std::string>(args->at(flutter::EncodableValue("title")));
      auto body = std::get<std::string>(args->at(flutter::EncodableValue("body")));
      auto scheduledDate = std::get<int64_t>(args->at(flutter::EncodableValue("scheduledDate")));
      ScheduleNotification(id, title, body, scheduledDate);
      result->Success();
    } else {
      result->Error("INVALID_ARGUMENTS", "Invalid arguments");
    }
  } else if (method_call.method_name().compare("cancelNotification") == 0) {
    const auto* args = std::get_if<flutter::EncodableMap>(method_call.arguments());
    if (args) {
      auto id = std::get<int>(args->at(flutter::EncodableValue("id")));
      CancelNotification(id);
      result->Success();
    } else {
      result->Error("INVALID_ARGUMENTS", "Invalid arguments");
    }
  } else if (method_call.method_name().compare("cancelAllNotifications") == 0) {
    CancelAllNotifications();
    result->Success();
  } else if (method_call.method_name().compare("areNotificationsEnabled") == 0) {
    result->Success(flutter::EncodableValue(true));
  } else if (method_call.method_name().compare("requestPermissions") == 0) {
    result->Success(flutter::EncodableValue(true));
  } else if (method_call.method_name().compare("getPendingNotifications") == 0) {
    result->Success(flutter::EncodableValue(flutter::EncodableList()));
  } else {
    result->NotImplemented();
  }
}

void FlutterLocalNotificationPlusPlugin::ShowNotification(int id, const std::string& title, const std::string& body) {
  // Windows 10+ toast notifications
  // Simplified implementation - in production use Windows.UI.Notifications API
  MessageBoxA(NULL, body.c_str(), title.c_str(), MB_OK | MB_ICONINFORMATION);
}

void FlutterLocalNotificationPlusPlugin::ScheduleNotification(int id, const std::string& title, const std::string& body, int64_t scheduledDate) {
  // Schedule notification using Windows Task Scheduler or timer
  // Simplified implementation
  auto now = std::chrono::duration_cast<std::chrono::milliseconds>(
      std::chrono::system_clock::now().time_since_epoch()).count();
  int64_t delay = scheduledDate - now;
  
  if (delay > 0) {
    std::thread([id, title, body, delay]() {
      std::this_thread::sleep_for(std::chrono::milliseconds(delay));
      MessageBoxA(NULL, body.c_str(), title.c_str(), MB_OK | MB_ICONINFORMATION);
    }).detach();
  } else {
    ShowNotification(id, title, body);
  }
}

void FlutterLocalNotificationPlusPlugin::CancelNotification(int id) {
  // Cancel scheduled notification
}

void FlutterLocalNotificationPlusPlugin::CancelAllNotifications() {
  // Cancel all notifications
}

}  // namespace

void FlutterLocalNotificationPlusPluginRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar) {
  FlutterLocalNotificationPlusPlugin::RegisterWithRegistrar(
      flutter::PluginRegistrarManager::GetInstance()
          ->GetRegistrar<flutter::PluginRegistrarWindows>(registrar));
}

