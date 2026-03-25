import Flutter
import UIKit

@objc class LlamaPlugin: NSObject, FlutterPlugin {

    static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(
            name: "ai_hub/llama",
            binaryMessenger: registrar.messenger()
        )
        let instance = LlamaPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
    }

    func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "loadModel":
            result(FlutterError(
                code: "NOT_AVAILABLE",
                message: "Offline models run on-device via the Dart runtime on iOS. Use the Models tab to download a GGUF model.",
                details: nil
            ))
        case "infer":
            result(FlutterError(
                code: "NOT_AVAILABLE",
                message: "Offline inference uses the Dart-side local provider on iOS.",
                details: nil
            ))
        case "unloadModel":
            result(nil)
        case "getFreeMemoryMB":
            let total = ProcessInfo.processInfo.physicalMemory / 1024 / 1024
            result(Int(total / 2))
        default:
            result(FlutterMethodNotImplemented)
        }
    }
}
