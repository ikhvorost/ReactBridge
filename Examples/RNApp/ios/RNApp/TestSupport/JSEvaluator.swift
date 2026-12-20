import Foundation
import React
import ReactBridge

/// The error of a JavaScript evaluation that threw.
struct JSEvaluationError: Error, CustomStringConvertible {
  let description: String
}

/// Evaluates JavaScript source strings sent by native code and returns the result.
///
/// Native code sends the `Evaluate` event with an id and the source. JavaScript evaluates the source with a global
/// `eval`, awaits a returned promise, and answers with `respond(id:response:)`: `{ value }` or `{ error }`.
@ReactModule(jsName: "JSEvaluator")
final class JSEvaluator: RCTEventEmitter {
  private actor Responses {
    private var values: [String: [String: Any]] = [:]

    func store(_ response: [String: Any], for id: String) {
      values[id] = response
    }

    func take(_ id: String) -> [String: Any]? {
      values.removeValue(forKey: id)
    }
  }

  private actor Readiness {
    var isReady = false

    func setReady() {
      isReady = true
    }
  }

  private static let responses = Responses()
  private static let readiness = Readiness()
  // Set when React Native creates the module, before JavaScript calls `ready`.
  private nonisolated(unsafe) static weak var emitter: JSEvaluator?

  override init() {
    super.init()
    Self.emitter = self
  }

  override func supportedEvents() -> [String]! {
    ["Evaluate"]
  }

  /// JavaScript calls this after it subscribes to `Evaluate`.
  @ReactMethod
  @objc func ready() {
    Task { await Self.readiness.setReady() }
  }

  /// JavaScript calls this with the outcome of an evaluation.
  @ReactMethod
  @objc func respond(id: String, response: [String: Any]) {
    Task { await Self.responses.store(response, for: id) }
  }

  /// Evaluates `source` in the JavaScript global scope and returns its value, awaiting a returned promise.
  static func evaluate(_ source: String, timeout: Double = 30) async throws -> Any? {
    _ = try await eventually("JavaScript evaluator", timeout: timeout) { await readiness.isReady ? true : nil }

    let id = UUID().uuidString
    emitter?.sendEvent(withName: "Evaluate", body: ["id": id, "source": source])

    let response = try await eventually("Evaluation of '\(source)'", timeout: timeout) { await responses.take(id) }
    if let error = response["error"] as? String {
      throw JSEvaluationError(description: error)
    }
    return response["value"]
  }
}
