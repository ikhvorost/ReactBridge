import Foundation
import React
import ReactBridge

/// A module that conforms to `RCTInvalidating`: React Native calls `invalidate()` itself, so the method is not exported.
@ReactModule
final class InvalidatingModule: NSObject, RCTBridgeModule, RCTInvalidating {
  nonisolated(unsafe) private(set) var invalidateCount = 0

  /// Makes the module visible in `NativeModules`, which lists only modules with exported methods.
  @ReactMethod(isSync: true)
  @objc func ping() -> String {
    "pong"
  }

  func invalidate() {
    invalidateCount += 1
  }
}
