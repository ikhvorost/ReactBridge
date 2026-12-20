import Foundation
import React
import ReactBridge

/// Native module called from JavaScript.
@ReactModule(jsName: "TestModule", methodQueue: .main)
final class TestModule: NSObject, RCTBridgeModule {

  // MARK: Constants

  /// React Native reads the constants once and exposes them as properties of the JavaScript module.
  @objc func constantsToExport() -> [AnyHashable: Any]! {
    ["answer": 42, "greeting": "hello", "nested": ["flag": true]]
  }

  // MARK: Arguments
  // Each method resolves with the arguments it received, so a test can compare them.

  @ReactMethod
  @objc func createEvent(title: String, location: String, resolve: RCTPromiseResolveBlock, reject: RCTPromiseRejectBlock) {
    resolve([title, location])
  }

  @ReactMethod
  @objc func types(bool: Bool, int: Int, double: Double, date: Date, url: URL, point: CGPoint, optional: String?, resolve: RCTPromiseResolveBlock, reject: RCTPromiseRejectBlock) {
    resolve(["\(bool)", "\(int)", "\(double)", "\(date.timeIntervalSince1970)", url.absoluteString, "\(point)", "\(optional ?? "nil")"])
  }

  @ReactMethod
  @objc func collections(array: [String], dictionary: [String: Int], number: NSNumber, resolve: RCTPromiseResolveBlock, reject: RCTPromiseRejectBlock) {
    resolve(["\(array)", "\(dictionary)", "\(number)"])
  }

  @ReactMethod(jsName: "renamed")
  @objc func originalName(value: String, resolve: RCTPromiseResolveBlock, reject: RCTPromiseRejectBlock) {
    resolve(value)
  }

  @ReactMethod(jsName: "overloadString")
  @objc func overload(value: String, resolve: RCTPromiseResolveBlock, reject: RCTPromiseRejectBlock) {
    resolve(value)
  }

  @ReactMethod(jsName: "overloadNumber")
  @objc func overload(number: Double, resolve: RCTPromiseResolveBlock, reject: RCTPromiseRejectBlock) {
    resolve(number)
  }

  /// `methodQueue: .main` must run exported methods on the main thread.
  @ReactMethod
  @objc func threadCheck(resolve: RCTPromiseResolveBlock, reject: RCTPromiseRejectBlock) {
    resolve(Thread.isMainThread)
  }

  // MARK: Callback, promise and sync

  @ReactMethod
  @objc func callback(value: String, callback: RCTResponseSenderBlock) {
    callback(["echo:" + value])
  }

  @ReactMethod
  @objc func add(a: Double, b: Double, resolve: RCTPromiseResolveBlock, reject: RCTPromiseRejectBlock) {
    resolve(a + b)
  }

  @ReactMethod
  @objc func fail(resolve: RCTPromiseResolveBlock, reject: RCTPromiseRejectBlock) {
    reject("E_FAIL", "failed", nil)
  }

  @ReactMethod(isSync: true)
  @objc func syncValue() -> String {
    "Las Vegas"
  }

  @ReactMethod
  @objc func errorCallback(callback: RCTResponseErrorBlock) {
    callback(NSError(domain: "Test", code: 7, userInfo: [NSLocalizedDescriptionKey: "oops"]))
  }

  /// The callback is called after the method returns, so it must be `@escaping`.
  @ReactMethod
  @objc func later(callback: @escaping RCTResponseSenderBlock) {
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
      callback(["later"])
    }
  }

}
