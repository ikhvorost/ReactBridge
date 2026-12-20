import React
import ReactBridge

/// Native module that inherits `RCTEventEmitter` and sends an event to JavaScript.
@ReactModule(jsName: "TestEmitter")
final class TestEmitter: RCTEventEmitter {

  override func supportedEvents() -> [String]! {
    ["TestEvent"]
  }

  /// JavaScript calls this after it subscribes to `TestEvent`.
  @ReactMethod
  @objc func start() {
    sendEvent(withName: "TestEvent", body: ["value": "event"])
  }
}
