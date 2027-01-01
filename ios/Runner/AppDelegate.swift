import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    // Плагин уведомлений не отличает «ещё не спрашивали» от «отказали»,
    // см. NotificationService.canAskPermission.
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "NotificationPermission") {
      FlutterMethodChannel(name: "umra/notifications", binaryMessenger: registrar.messenger())
        .setMethodCallHandler { call, result in
          guard call.method == "canAsk" else { return result(FlutterMethodNotImplemented) }
          UNUserNotificationCenter.current().getNotificationSettings { settings in
            let canAsk = settings.authorizationStatus == .notDetermined
            DispatchQueue.main.async { result(canAsk) }
          }
        }
    }
  }
}
