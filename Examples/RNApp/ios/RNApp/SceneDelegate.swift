import React
import UIKit

/// Starts React Native with the legacy architecture: `RCTBridge` and `RCTRootView`.
/// `React_RCTAppDelegate` isn't imported: with React Native 0.81 built from source it hides `RCTBridgeModule`
/// from other files of the module that only import `React`.
class SceneDelegate: NSObject, UIWindowSceneDelegate, RCTBridgeDelegate {
  var window: UIWindow?
  var bridge: RCTBridge?

  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    guard let windowScene = scene as? UIWindowScene,
          let bridge = RCTBridge(delegate: self, launchOptions: nil)
    else {
      return
    }

    self.bridge = bridge
    let rootViewController = UIViewController()
    rootViewController.view = RCTRootView(bridge: bridge, moduleName: "RNApp", initialProperties: nil)

    let window = UIWindow(windowScene: windowScene)
    window.rootViewController = rootViewController
    window.makeKeyAndVisible()
    self.window = window
  }

  /// The JavaScript bundle embedded at build time (`FORCE_BUNDLING` in Debug), so tests don't need Metro.
  func sourceURL(for bridge: RCTBridge) -> URL? {
    Bundle.main.url(forResource: "main", withExtension: "jsbundle")
  }
}
