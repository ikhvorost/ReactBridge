import React
import ReactBridge
import UIKit

/// A nested object of the view, set through the `keyPath` of `@ReactProperty`.
final class TestViewConfiguration: NSObject {
  @objc var radius: CGFloat = 0
}

/// The native view rendered by `ReactBridgeTests.tsx`. Tests read the values it receives.
final class NativeTestView: UIView {
  @objc let configuration = TestViewConfiguration()
  @objc var title: String?
  @objc var tint: CGColor?
  @objc var customValue: String?

  // Each handler sends an event to JavaScript once it is set. JavaScript stores it in `viewEvents`.
  @objc var onPress: RCTBubblingEventBlock? {
    didSet { send(onPress, "pressed") }
  }

  @objc var onDirect: RCTDirectEventBlock? {
    didSet { send(onDirect, "direct") }
  }

  @objc var onCapturing: RCTCapturingEventBlock? {
    didSet { send(onCapturing, "capturing") }
  }

  private func send(_ handler: RCTBubblingEventBlock?, _ value: String) {
    guard let handler else { return }
    DispatchQueue.main.async {
      handler(["value": value])
    }
  }
}

/// Native UI component rendered by `ReactBridgeTests.tsx`.
@ReactView(jsName: "TestView")
final class TestViewManager: RCTViewManager {

  @ReactProperty
  var title: String?

  @ReactProperty(keyPath: "configuration.radius")
  var radius: CGFloat?

  @ReactProperty
  var tint: CGColor?

  @ReactProperty
  var onPress: RCTBubblingEventBlock?

  @ReactProperty
  var onDirect: RCTDirectEventBlock?

  @ReactProperty
  var onCapturing: RCTCapturingEventBlock?

  @ReactProperty(isCustom: true)
  var customValue: String?

  @objc
  func set_customValue(_ value: String?, forView: NativeTestView?, withDefaultView: NativeTestView?) {
    forView?.customValue = value.map { "custom:" + $0 }
  }

  /// A method of the view manager that JavaScript calls with the React tag of a view.
  @ReactMethod
  @objc func setTitle(_ reactTag: NSNumber, _ title: String) {
    (bridge.uiManager.view(forReactTag: reactTag) as? NativeTestView)?.title = title
  }

  override func view() -> UIView {
    NativeTestView()
  }
}
