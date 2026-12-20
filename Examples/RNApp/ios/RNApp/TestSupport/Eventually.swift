import Foundation

/// The error thrown when something doesn't happen in time.
struct TimeoutError: Error, CustomStringConvertible {
  let name: String
  let seconds: Double

  var description: String {
    "\(name) did not happen within \(seconds) seconds"
  }
}

/// Polls `check` until it returns a value, or throws `TimeoutError` after `timeout` seconds.
func eventually<Value>(_ name: String, timeout: Double, _ check: () async -> Value?) async throws -> Value {
  let deadline = Date(timeIntervalSinceNow: timeout)
  while true {
    if let value = await check() {
      return value
    }
    guard Date() < deadline else {
      throw TimeoutError(name: name, seconds: timeout)
    }
    try await Task.sleep(nanoseconds: 5_000_000)
  }
}
