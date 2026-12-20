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

/// A public module: the generated members must be public to satisfy the public `RCTBridgeModule` protocol.
@ReactModule
public final class PublicModule: NSObject, RCTBridgeModule {}

/// An open module that can be subclassed.
@ReactModule
open class OpenModule: NSObject, RCTBridgeModule {}
