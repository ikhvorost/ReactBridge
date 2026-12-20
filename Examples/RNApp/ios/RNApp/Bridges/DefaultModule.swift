import Foundation
import React
import ReactBridge

/// A module registered with default arguments: the JavaScript name is the class name.
@ReactModule
final class DefaultModule: NSObject, RCTBridgeModule {
  @ReactMethod(isSync: true)
  @objc func hello() -> String {
    "hello"
  }
}
