import Flutter
import UIKit
import CluphySDK

/// Bridges Dart calls to the native Cluphy iOS SDK. It keeps no queue or state of its own, and every
/// call replies exactly once, including on error.
public final class CluphyFlutterPlugin: NSObject, FlutterPlugin {

    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "com.wzagroup.cluphy/flutter", binaryMessenger: registrar.messenger())
        registrar.addMethodCallDelegate(CluphyFlutterPlugin(), channel: channel)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        let args = call.arguments as? [String: Any] ?? [:]

        func string(_ key: String) -> String? { args[key] as? String }
        func int(_ key: String, _ fallback: Int) -> Int { (args[key] as? NSNumber)?.intValue ?? fallback }
        func bool(_ key: String, _ fallback: Bool) -> Bool { (args[key] as? NSNumber)?.boolValue ?? fallback }
        func map(_ key: String) -> [String: Any]? { args[key] as? [String: Any] }
        func missing(_ key: String) { result(FlutterError(code: "cluphy_error", message: "Missing argument '\(key)'", details: nil)) }

        switch call.method {
        case "initialize":
            guard let writeKey = string("writeKey") else { return missing("writeKey") }
            guard let serverUrl = string("serverUrl") else { return missing("serverUrl") }
            if let name = string("wrapperName"), let version = string("wrapperVersion") {
                Cluphy.setWrapper(name: name, version: version)
            }
            Cluphy.initialize(config: CluphyConfig(
                writeKey: writeKey,
                serverUrl: serverUrl,
                flushIntervalSeconds: int("flushIntervalSeconds", 30),
                flushAt: int("flushAt", 20),
                maxQueueSize: int("maxQueueSize", 10_000),
                sessionTimeoutSeconds: int("sessionTimeoutSeconds", 1_800),
                trackAppLifecycle: bool("trackAppLifecycle", true),
                optOutByDefault: bool("optOutByDefault", false),
                debug: bool("debug", false)))
            result(nil)
        case "track":
            guard let name = string("name") else { return missing("name") }
            Cluphy.track(name, properties: map("properties"))
            result(nil)
        case "screen":
            guard let name = string("name") else { return missing("name") }
            Cluphy.screen(name, properties: map("properties"))
            result(nil)
        case "identify":
            guard let userId = string("userId") else { return missing("userId") }
            Cluphy.identify(userId, traits: map("traits"))
            result(nil)
        case "group":
            guard let groupType = string("groupType") else { return missing("groupType") }
            guard let groupKey = string("groupKey") else { return missing("groupKey") }
            Cluphy.group(groupType, key: groupKey, traits: map("traits"))
            result(nil)
        case "unsetGroup":
            guard let groupType = string("groupType") else { return missing("groupType") }
            Cluphy.unsetGroup(groupType)
            result(nil)
        case "register":
            Cluphy.register(map("properties") ?? [:])
            result(nil)
        case "unregister":
            guard let key = string("key") else { return missing("key") }
            Cluphy.unregister(key)
            result(nil)
        case "reset":
            Cluphy.reset()
            result(nil)
        case "optOut":
            Cluphy.optOut()
            result(nil)
        case "optIn":
            Cluphy.optIn()
            result(nil)
        case "isOptedOut":
            result(Cluphy.isOptedOut)
        case "distinctId":
            result(Cluphy.distinctId)
        case "flush":
            // The native completion runs on a background queue; Flutter replies must be sent on the main thread.
            Cluphy.flush { DispatchQueue.main.async { result(nil) } }
        default:
            result(FlutterMethodNotImplemented)
        }
    }
}
