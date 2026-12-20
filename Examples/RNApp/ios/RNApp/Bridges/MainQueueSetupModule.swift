import Foundation
import React
import ReactBridge

/// A module that must be initialized on the main queue.
@ReactModule(requiresMainQueueSetup: true)
final class MainQueueSetupModule: NSObject, RCTBridgeModule {}
