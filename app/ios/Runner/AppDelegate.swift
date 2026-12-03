import Flutter
import AudioToolbox
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Reminders (flutter_local_notifications): show a banner even when one
    // arrives while the app is open.
    UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "BackupFolders") {
      BackupFolders.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "TimerSound") {
      TimerSound.register(with: registrar)
    }
  }
}

/// The chime when a rest or hold timer ends. An alert sound vibrates too, and
/// only vibrates when the phone is on silent.
final class TimerSound: NSObject, FlutterPlugin {
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "diet_exercise/sound", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(TimerSound(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "chime":
      AudioServicesPlayAlertSound(SystemSoundID(1007))
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }
}

/// Tells Dart where backups can live.
///
/// `iCloudDocumentsPath` returns the app's iCloud Drive folder
/// (iCloud Drive › Diet & Exercise in the Files app), or nil when the phone is
/// not signed in to iCloud or iCloud Drive is off for this app. Dart then falls
/// back to the app's own Documents folder (Files › On My iPhone).
final class BackupFolders: NSObject, FlutterPlugin {
  static let containerId = "iCloud.com.roshanoscarsah.dietexercise"

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "diet_exercise/backup_folders", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(BackupFolders(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "iCloudDocumentsPath":
      // Apple asks for this lookup off the main thread: the first call can be slow.
      DispatchQueue.global(qos: .userInitiated).async {
        let path = BackupFolders.iCloudDocumentsPath()
        DispatchQueue.main.async { result(path) }
      }
    case "excludeFromBackup":
      // Progress photos stay on this phone: keep them out of iCloud and
      // computer backups of the device.
      guard let path = call.arguments as? String else {
        result(FlutterError(code: "bad_args", message: "path expected", details: nil))
        return
      }
      var url = URL(fileURLWithPath: path)
      var values = URLResourceValues()
      values.isExcludedFromBackup = true
      do {
        try url.setResourceValues(values)
        result(true)
      } catch {
        result(FlutterError(code: "failed", message: error.localizedDescription, details: nil))
      }
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private static func iCloudDocumentsPath() -> String? {
    guard let container = FileManager.default.url(forUbiquityContainerIdentifier: containerId)
    else { return nil }
    let documents = container.appendingPathComponent("Documents", isDirectory: true)
    do {
      try FileManager.default.createDirectory(at: documents, withIntermediateDirectories: true)
      return documents.path
    } catch {
      return nil
    }
  }
}
