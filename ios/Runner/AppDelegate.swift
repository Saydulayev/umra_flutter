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
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PasteButton") {
      registrar.register(
        PasteButtonFactory(messenger: registrar.messenger()),
        withId: "umra/paste_button"
      )
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "SystemShare") {
      FlutterMethodChannel(name: "umra/share", binaryMessenger: registrar.messenger())
        .setMethodCallHandler { call, result in
          guard call.method == "text", let text = call.arguments as? String else {
            return result(FlutterMethodNotImplemented)
          }
          Self.share(text)
          result(nil)
        }
    }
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

extension AppDelegate {
  /// Системное окно «Поделиться», см. `shareText`.
  fileprivate static func share(_ text: String) {
    let window = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap(\.windows)
      .first(where: \.isKeyWindow)
    guard var top = window?.rootViewController else { return }
    while let presented = top.presentedViewController { top = presented }
    let sheet = UIActivityViewController(activityItems: [text], applicationActivities: nil)
    // На iPad окно обязано знать, откуда появиться.
    if let popover = sheet.popoverPresentationController {
      popover.sourceView = top.view
      popover.sourceRect = CGRect(x: top.view.bounds.midX, y: top.view.bounds.midY, width: 0, height: 0)
      popover.permittedArrowDirections = []
    }
    top.present(sheet, animated: true)
  }
}

/// Системная кнопка «Вставить» для Flutter, см. `SystemPasteButton`.
private final class PasteButtonFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }

  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    PasteButton(
      frame: frame,
      colors: args as? [String: NSNumber] ?? [:],
      channel: FlutterMethodChannel(
        name: "umra/paste_button_\(viewId)",
        binaryMessenger: messenger
      )
    )
  }
}

private final class PasteButton: UIView, FlutterPlatformView {
  private let channel: FlutterMethodChannel

  init(frame: CGRect, colors: [String: NSNumber], channel: FlutterMethodChannel) {
    self.channel = channel
    super.init(frame: frame)
    let background = Self.color(colors["background"])
    let foreground = Self.color(colors["foreground"])
    let button: UIControl
    if #available(iOS 16.0, *) {
      pasteConfiguration = UIPasteConfiguration(
        acceptableTypeIdentifiers: ["public.plain-text", "public.utf8-plain-text"]
      )
      let configuration = UIPasteControl.Configuration()
      configuration.displayMode = .labelOnly
      configuration.cornerStyle = .fixed
      configuration.cornerRadius = 16
      configuration.baseBackgroundColor = background
      configuration.baseForegroundColor = foreground
      let control = UIPasteControl(configuration: configuration)
      control.target = self
      button = control
    } else {
      // До iOS 16 разрешение на вставку не спрашивали.
      let plain = UIButton(type: .system)
      plain.setTitle("Вставить", for: .normal)
      plain.titleLabel?.font = .preferredFont(forTextStyle: .headline)
      plain.setTitleColor(foreground, for: .normal)
      plain.backgroundColor = background
      plain.layer.cornerRadius = 16
      plain.addTarget(self, action: #selector(pasteText), for: .touchUpInside)
      button = plain
    }
    button.frame = bounds
    button.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    addSubview(button)
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) не используется")
  }

  func view() -> UIView { self }

  override func paste(itemProviders: [NSItemProvider]) {
    guard let provider = itemProviders.first(where: { $0.canLoadObject(ofClass: String.self) })
    else { return send("") }
    _ = provider.loadObject(ofClass: String.self) { [weak self] text, _ in
      DispatchQueue.main.async { self?.send(text ?? "") }
    }
  }

  @objc private func pasteText() {
    send(UIPasteboard.general.string ?? "")
  }

  private func send(_ text: String) {
    channel.invokeMethod("pasted", arguments: text)
  }

  private static func color(_ argb: NSNumber?) -> UIColor {
    let value = argb?.uint32Value ?? 0xFF00_0000
    func part(_ shift: UInt32) -> CGFloat { CGFloat((value >> shift) & 0xFF) / 255 }
    return UIColor(red: part(16), green: part(8), blue: part(0), alpha: part(24))
  }
}
