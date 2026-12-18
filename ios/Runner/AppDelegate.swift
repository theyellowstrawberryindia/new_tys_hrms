import CoreLocation
import Flutter
import UIKit
import UserNotifications
import Vision

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private lazy var officeExit = OfficeExitMonitor()
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    if launchOptions?[.location] != nil { _ = officeExit }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let officeChannel = FlutterMethodChannel(
      name: "com.tys.hrms/office_exit",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    officeChannel.setMethodCallHandler { [weak self] call, result in
      guard let self else {
        result(FlutterMethodNotImplemented)
        return
      }
      self.officeExit.handle(call, result: result)
    }
    let channel = FlutterMethodChannel(
      name: "com.tys.hrms/document_ocr",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { call, result in
      guard call.method == "recognize" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard let arguments = call.arguments as? [String: Any],
            let path = arguments["path"] as? String, !path.isEmpty else {
        result(FlutterError(code: "invalid_image", message: "Image path is missing.", details: nil))
        return
      }
      DispatchQueue.global(qos: .userInitiated).async {
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        do {
          try VNImageRequestHandler(url: URL(fileURLWithPath: path)).perform([request])
          let text = request.results?.compactMap { $0.topCandidates(1).first?.string }
            .joined(separator: "\n") ?? ""
          DispatchQueue.main.async { result(text) }
        } catch {
          DispatchQueue.main.async {
            result(FlutterError(code: "ocr_failed", message: "Could not read image text.", details: nil))
          }
        }
      }
    }
  }
}

private final class OfficeExitMonitor: NSObject, CLLocationManagerDelegate {
  private let manager = CLLocationManager()
  private let defaults = UserDefaults.standard
  private let key = "officeExitGeofence"

  override init() {
    super.init()
    manager.delegate = self
  }

  private var authorized: Bool {
    manager.authorizationStatus == .authorizedAlways &&
      manager.accuracyAuthorization == .fullAccuracy &&
      CLLocationManager.isMonitoringAvailable(for: CLCircularRegion.self)
  }

  private var registration: [String: Any]? {
    defaults.dictionary(forKey: key)
  }

  private var now: Double { Date().timeIntervalSince1970 * 1000 }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let arguments = call.arguments as? [String: Any]
    switch call.method {
    case "hasAccess":
      result(authorized)
    case "requestAccess":
      if manager.authorizationStatus == .authorizedWhenInUse ||
        manager.authorizationStatus == .notDetermined {
        manager.requestAlwaysAuthorization()
      } else if let url = URL(string: UIApplication.openSettingsURLString) {
        UIApplication.shared.open(url)
      }
      result(nil)
    case "stop":
      stop()
      result(nil)
    case "trace":
      guard authorized,
            let state = registration,
            let id = arguments?["id"] as? String, state["id"] as? String == id,
            let expiry = state["expiresAt"] as? Double, now < expiry else {
        result(nil)
        return
      }
      result(["exitAt": state["exitAt"] ?? 0, "entryAt": state["entryAt"] ?? 0])
    case "latest":
      guard authorized,
            let state = registration,
            let id = arguments?["id"] as? String, state["id"] as? String == id,
            let expiry = state["expiresAt"] as? Double, now < expiry,
            let event = state["event"] as? [String: Any] else {
        result(nil)
        return
      }
      result(event)
    case "start":
      guard authorized,
            let id = arguments?["id"] as? String, id.hasPrefix("hrms-office-"),
            let latitude = arguments?["latitude"] as? Double,
            let longitude = arguments?["longitude"] as? Double,
            let radius = arguments?["radius"] as? Double,
            let expiry = arguments?["expiresAt"] as? NSNumber,
            now < expiry.doubleValue,
            radius > 0, radius <= manager.maximumRegionMonitoringDistance,
            CLLocationCoordinate2DIsValid(.init(latitude: latitude, longitude: longitude)) else {
        result(false)
        return
      }
      if registration?["id"] as? String == id,
         manager.monitoredRegions.contains(where: { $0.identifier == id }) {
        result(true)
        return
      }
      if registration?["id"] as? String != id {
        stop()
        defaults.set(["id": id, "expiresAt": expiry.doubleValue], forKey: key)
      }
      let region = CLCircularRegion(
        center: .init(latitude: latitude, longitude: longitude),
        radius: radius,
        identifier: id
      )
      region.notifyOnEntry = true
      region.notifyOnExit = true
      manager.startMonitoring(for: region)
      result(true)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func stop() {
    defaults.removeObject(forKey: key)
    for region in manager.monitoredRegions where region.identifier.hasPrefix("hrms-office-") {
      manager.stopMonitoring(for: region)
    }
  }

  func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    if !authorized { stop() }
  }

  func locationManager(_ manager: CLLocationManager, didEnterRegion region: CLRegion) {
    record(region, outside: false)
  }

  func locationManager(_ manager: CLLocationManager, didExitRegion region: CLRegion) {
    record(region, outside: true)
  }

  private func record(_ region: CLRegion, outside: Bool) {
    guard authorized, var state = registration,
          state["id"] as? String == region.identifier,
          let expiry = state["expiresAt"] as? Double else { return }
    guard now < expiry else {
      stop()
      return
    }
    let recordedAt = Int64(now)
    state["event"] = ["timestamp": recordedAt, "outside": outside]
    state[outside ? "exitAt" : "entryAt"] = recordedAt
    defaults.set(state, forKey: key)
  }
}
