#if os(macOS)
import Foundation
import Testing

/// Runs the tests of the React Native app in `Examples/RNApp` on an iOS simulator and checks that they pass.
///
/// The run needs Node, CocoaPods and an iOS simulator. Set `RNAPP_DESTINATION` to choose another simulator, for example `platform=iOS Simulator,name=iPhone 17 Pro`.
@Suite(.disabled("Integration tests should run manually"))
struct RNAppTests {

  private static let environment = ProcessInfo.processInfo.environment

  private static let appURL = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent()  // ReactBridgeTests
    .deletingLastPathComponent()  // Tests
    .deletingLastPathComponent()  // package root
    .appendingPathComponent("Examples/RNApp")

  private static let iosURL = appURL.appendingPathComponent("ios")

  @Test("React Native app tests", .timeLimit(.minutes(30)))
  func rnApp() throws {
    let fileManager = FileManager.default

    // Install dependencies on the first run.
    if !fileManager.fileExists(atPath: Self.appURL.appendingPathComponent("node_modules").path) {
      try #require(Self.run(["npm", "ci"], in: Self.appURL) == 0, "npm ci failed")
    }
    if !fileManager.fileExists(atPath: Self.iosURL.appendingPathComponent("Pods").path) {
      try #require(Self.run(["pod", "install"], in: Self.iosURL) == 0, "pod install failed")
    }

    let destination = Self.environment["RNAPP_DESTINATION"] ?? "platform=iOS Simulator,name=iPhone 17"
    let status = try Self.run(
      [
        "xcodebuild", "test",
        "-workspace", "RNApp.xcworkspace",
        "-scheme", "RNApp",
        "-destination", destination,
        "-skipMacroValidation",
      ],
      in: Self.iosURL
    )
    #expect(status == 0, "RNApp tests failed")
  }

  /// Runs a command and returns its exit status. The output is discarded.
  private static func run(_ arguments: [String], in directory: URL) throws -> Int32 {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
    process.arguments = arguments
    process.currentDirectoryURL = directory
    process.standardOutput = FileHandle.nullDevice
    process.standardError = FileHandle.nullDevice

    var environment = Self.environment
    // Xcode runs tests with a minimal PATH, so add the usual locations of Node and CocoaPods.
    environment["PATH"] = ["/opt/homebrew/bin", "/usr/local/bin", environment["PATH"] ?? "/usr/bin:/bin"].joined(separator: ":")
    // CocoaPods requires a UTF-8 locale.
    environment["LANG"] = environment["LANG"] ?? "en_US.UTF-8"
    process.environment = environment

    try process.run()
    process.waitUntilExit()
    return process.terminationStatus
  }
}
#endif
