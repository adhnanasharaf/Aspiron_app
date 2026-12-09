import UIKit
import Flutter

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate, FlutterStreamHandler {
    private var eventSink: FlutterEventSink?
    private let captureChannelName = "com.aspiron.security/capture"
    private let captureEventChannelName = "com.aspiron.security/capture_events"

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        let controller: FlutterViewController = window?.rootViewController as! FlutterViewController

        // MethodChannel for synchronous check
        let methodChannel = FlutterMethodChannel(name: captureChannelName, binaryMessenger: controller.binaryMessenger)
        methodChannel.setMethodCallHandler { [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) in
            guard let self = self else { return }
            if call.method == "isCaptured" {
                if #available(iOS 11.0, *) {
                    result(UIScreen.main.isCaptured)
                } else {
                    result(false)
                }
            } else {
                result(FlutterMethodNotImplemented)
            }
        }

        // EventChannel for real-time notification stream
        let eventChannel = FlutterEventChannel(name: captureEventChannelName, binaryMessenger: controller.binaryMessenger)
        eventChannel.setStreamHandler(self)

        // Observe screen capture (Screen Recording, AirPlay, QuickTime Mirroring)
        if #available(iOS 11.0, *) {
            NotificationCenter.default.addObserver(
                self,
                selector: #selector(screenCaptureStatusChanged),
                name: UIScreen.capturedDidChangeNotification,
                object: nil
            )
        }

        GeneratedPluginRegistrant.register(with: self)
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    @available(iOS 11.0, *)
    @objc private func screenCaptureStatusChanged() {
        let isCaptured = UIScreen.main.isCaptured
        DispatchQueue.main.async { [weak self] in
            self?.eventSink?(isCaptured)
        }
    }

    // FlutterStreamHandler implementation
    public func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        self.eventSink = events
        if #available(iOS 11.0, *) {
            events(UIScreen.main.isCaptured)
        } else {
            events(false)
        }
        return nil
    }

    public func onCancel(withArguments arguments: Any?) -> FlutterError? {
        self.eventSink = nil
        return nil
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}
