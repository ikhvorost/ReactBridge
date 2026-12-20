import React
import ReactBridge
import UIKit

/// A view manager registered with default arguments: the JavaScript name is the class name.
@ReactView
final class DefaultView: RCTViewManager {
  override func view() -> UIView {
    UIView()
  }
}
