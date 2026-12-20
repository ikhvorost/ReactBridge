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

/// A public view manager: the generated overrides must be as accessible as the class.
@ReactView
public final class PublicView: RCTViewManager {
  public override func view() -> UIView {
    UIView()
  }
}
