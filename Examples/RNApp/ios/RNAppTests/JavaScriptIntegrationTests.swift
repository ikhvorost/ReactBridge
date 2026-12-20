import CoreGraphics
import Foundation
import React
import Testing
import UIKit
@testable import RNApp

// Each test evaluates JavaScript in the app (see `ReactBridgeTests.tsx`) and checks what native code or JavaScript received.

@Suite("JavaScript calls native methods")
struct JavaScriptToNativeTests {

  @Test("String arguments")
  func createEvent() async throws {
    let result = try await JSEvaluator.evaluate("TestModule.createEvent('Wedding', 'Las Vegas')")
    #expect(result as? [String] == ["Wedding", "Las Vegas"])
  }

  @Test("Supported argument types")
  func types() async throws {
    // React Native converts numbers to `Date` as milliseconds.
    let result = try await JSEvaluator.evaluate("TestModule.types(true, 7, 1.5, 1000, 'https://example.com', { x: 1, y: 2 }, null)")
    #expect(result as? [String] == ["true", "7", "1.5", "1.0", "https://example.com", "(1.0, 2.0)", "nil"])
  }

  @Test("Collections")
  func collections() async throws {
    let result = try await JSEvaluator.evaluate("TestModule.collections(['a', 'b'], { x: 1 }, 5)")
    #expect(result as? [String] == [#"["a", "b"]"#, #"["x": 1]"#, "5"])
  }

  @Test("Renamed method")
  func renamed() async throws {
    #expect(try await JSEvaluator.evaluate("TestModule.renamed('value')") as? String == "value")
  }

  @Test("Overloaded methods")
  func overloads() async throws {
    #expect(try await JSEvaluator.evaluate("TestModule.overloadString('a')") as? String == "a")
    #expect(try await JSEvaluator.evaluate("TestModule.overloadNumber(2.5)") as? Double == 2.5)
  }

  @Test("Methods run on the module's method queue")
  func methodQueue() async throws {
    #expect(try await JSEvaluator.evaluate("TestModule.threadCheck()") as? Bool == true)
  }
}

@Suite("JavaScript receives native results")
struct NativeToJavaScriptTests {

  @Test("Expression")
  func expression() async throws {
    #expect(try await JSEvaluator.evaluate("1 + 2") as? Double == 3)
  }

  @Test("JavaScript error")
  func error() async throws {
    await #expect(throws: JSEvaluationError.self) {
      try await JSEvaluator.evaluate("throw new Error('boom')")
    }
  }

  @Test("Callback")
  func callback() async throws {
    let result = try await JSEvaluator.evaluate("new Promise(resolve => TestModule.callback('hello', resolve))")
    #expect(result as? String == "echo:hello")
  }

  @Test("Promise resolve")
  func promiseResolve() async throws {
    #expect(try await JSEvaluator.evaluate("TestModule.add(1.5, 2)") as? Double == 3.5)
  }

  @Test("Promise reject")
  func promiseReject() async throws {
    let result = try await JSEvaluator.evaluate("TestModule.fail().catch(e => ({ code: e.code, message: e.message }))")
    #expect(result as? [String: String] == ["code": "E_FAIL", "message": "failed"])
  }

  @Test("Error callback")
  func errorCallback() async throws {
    let result = try await JSEvaluator.evaluate("new Promise(resolve => TestModule.errorCallback(error => resolve(error.message)))")
    #expect(result as? String == "oops")
  }

  @Test("Callback called after the method returns")
  func escapingCallback() async throws {
    let result = try await JSEvaluator.evaluate("new Promise(resolve => TestModule.later(resolve))")
    #expect(result as? String == "later")
  }

  @Test("Synchronous method")
  func sync() async throws {
    #expect(try await JSEvaluator.evaluate("TestModule.syncValue()") as? String == "Las Vegas")
  }

  @Test("Event from an inherited module")
  func event() async throws {
    let source = """
      new Promise(resolve => {
        const subscription = new NativeEventEmitter(TestEmitter).addListener('TestEvent', event => {
          subscription.remove();
          resolve(event.value);
        });
        TestEmitter.start();
      })
      """
    #expect(try await JSEvaluator.evaluate(source) as? String == "event")
  }
}

extension UIView {
  /// The first view of type `T` in this view's hierarchy, including itself.
  func first<T: UIView>(_ type: T.Type) -> T? {
    (self as? T) ?? subviews.lazy.compactMap { $0.first(type) }.first
  }
}

@Suite("JavaScript renders a native UI component")
struct NativeViewTests {

  /// Returns `value` of the mounted native test view once it is set.
  @MainActor
  private func view<Value>(_ value: @escaping (NativeTestView) -> Value?) async throws -> Value {
    try await eventually("Native test view", timeout: 30) { @MainActor in
      UIApplication.shared.connectedScenes
        .compactMap { ($0 as? UIWindowScene)?.keyWindow }
        .lazy
        .compactMap { $0.first(NativeTestView.self) }
        .first
        .flatMap(value)
    }
  }

  /// Returns the value of an event that JavaScript received from the native test view.
  private func event(_ name: String) async throws -> String {
    try await eventually("Event '\(name)'", timeout: 30) {
      try? await JSEvaluator.evaluate("viewEvents.\(name) ?? null") as? String
    }
  }

  @Test("Property")
  func title() async throws {
    #expect(try await view(\.title) == "Hello")
  }

  @Test("Method of the view manager")
  func method() async throws {
    let tag = try await eventually("View tag", timeout: 30) {
      try? await JSEvaluator.evaluate("testViewTag()") as? Double
    }
    _ = try await JSEvaluator.evaluate("NativeModules.TestView.setTitle(\(Int(tag)), 'Changed')")
    #expect(try await view { $0.title == "Changed" ? $0.title : nil } == "Changed")
  }

  @Test("Property with a key path")
  func keyPath() async throws {
    #expect(try await view { $0.configuration.radius > 0 ? $0.configuration.radius : nil } == 8)
  }

  @Test("Color property")
  func color() async throws {
    #expect(try await view { $0.tint.map { UIColor(cgColor: $0).rgba } } == [1, 0, 0, 1])
  }

  @Test("Property with a custom setter")
  func customSetter() async throws {
    #expect(try await view(\.customValue) == "custom:abc")
  }

  @Test("Bubbling event property")
  func bubblingEvent() async throws {
    #expect(try await event("onPress") == "pressed")
  }

  @Test("Direct event property")
  func directEvent() async throws {
    #expect(try await event("onDirect") == "direct")
  }

  @Test("Capturing event property")
  func capturingEvent() async throws {
    #expect(try await event("onCapturing") == "capturing")
  }

  @Test("Default name and main queue")
  func defaults() {
    #expect(DefaultView.moduleName() == "DefaultView")
    #expect(DefaultView.requiresMainQueueSetup())
    #expect(DefaultView().methodQueue == DispatchQueue.main)
  }
}

@Suite("Module registration")
struct ModuleRegistrationTests {

  @Test("Legacy architecture")
  func legacyArchitecture() async throws {
    #expect(!RCTIsNewArchEnabled())
    // The legacy renderer doesn't install the Fabric UI manager in JavaScript.
    #expect(try await JSEvaluator.evaluate("globalThis.nativeFabricUIManager == null") as? Bool == true)
  }

  @Test("Default name is the class name")
  func defaultName() async throws {
    #expect(DefaultModule.moduleName() == "DefaultModule")
    #expect(try await JSEvaluator.evaluate("NativeModules.DefaultModule.hello()") as? String == "hello")
  }

  @Test("Main queue setup")
  func mainQueueSetup() {
    #expect(!DefaultModule.requiresMainQueueSetup())
    #expect(MainQueueSetupModule.requiresMainQueueSetup())
  }

  @Test("Constants to export")
  func constantsToExport() async throws {
    #expect(try await JSEvaluator.evaluate("TestModule.answer") as? Double == 42)
    #expect(try await JSEvaluator.evaluate("TestModule.greeting") as? String == "hello")
    #expect(try await JSEvaluator.evaluate("TestModule.nested.flag") as? Bool == true)
  }

  @Test("RCTInvalidating module")
  func invalidating() async throws {
    // React Native finds `invalidate()` through the protocol, so it doesn't need to be exported.
    let module = InvalidatingModule()
    #expect((module as AnyObject) is RCTInvalidating)
    module.invalidate()
    #expect(module.invalidateCount == 1)

    #expect(try await JSEvaluator.evaluate("NativeModules.InvalidatingModule.ping()") as? String == "pong")
    #expect(try await JSEvaluator.evaluate("typeof NativeModules.InvalidatingModule.invalidate") as? String == "undefined")
  }

  @Test("Public and open classes")
  func accessLevels() {
    #expect(PublicModule.moduleName() == "PublicModule")
    #expect(!PublicModule.requiresMainQueueSetup())
    #expect(OpenModule.moduleName() == "OpenModule")
    #expect(PublicView.moduleName() == "PublicView")
    #expect(PublicView.requiresMainQueueSetup())
    #expect(PublicView().methodQueue == DispatchQueue.main)
  }
}

@Suite("Supported types")
struct SupportedTypesTests {

  /// Evaluates a call of a `TypesModule` method.
  private func types(_ call: String) async throws -> Any? {
    try await JSEvaluator.evaluate("NativeModules.TypesModule.\(call)")
  }

  @Test("Numbers")
  func numbers() async throws {
    let result = try await types("numbers(1, 2, 3, 4, 5, 6, 7, 8, 9, 1.5, 2.5, 3.5, 4.5, 5.5)")
    #expect(result as? [Double] == [1, 2, 3, 4, 5, 6, 7, 8, 9, 1.5, 2.5, 3.5, 4.5, 5.5])
  }

  @Test("Structures")
  func structures() async throws {
    let result = try await types("""
      structures(
        { width: 1, height: 2 },
        { x: 3, y: 4, width: 5, height: 6 },
        { a: 1, b: 0, c: 0, d: 1, tx: 7, ty: 8 },
        { top: 9, left: 10, bottom: 11, right: 12 })
      """)
    // Size, rect, transform, then insets.
    #expect(result as? [Double] == [1, 2, 3, 4, 5, 6, 1, 1, 7, 9, 10, 11, 12])
  }

  @Test("Color", arguments: ["0xFFFF0000", "[1, 0, 0, 1]"])
  func color(value: String) async throws {
    #expect(try await types("color(\(value))") as? [Double] == [1, 0, 0, 1])
  }

  // React Native converts `Data` from the UTF-8 bytes of a string and `TimeZone` from an offset in minutes.
  @Test("Values")
  func values() async throws {
    let result = try await types("values('hello', 'fr_FR', 60, [1, 2, 5], 'https://example.com/a')")
    #expect(result as? [String] == ["aGVsbG8=", "fr_FR", "3600", "1,2,5", "https://example.com/a"])
  }

  @Test("Collections")
  func collections() async throws {
    let result = try await types("collections(['b', 'a'], [1, 2, 3], { x: 1 }, [1, 2])")
    #expect(result as? [String] == ["a,b", "3", "1", "2"])
  }

  @Test("Any object")
  func objects() async throws {
    let result = try await types("objects('a', 'b', 'c', 'd')")
    #expect(result as? [String] == ["a", "b", "c", "d"])
  }

  @Test("Types qualified with a module")
  func qualified() async throws {
    let result = try await types("qualified(1000, 'text', 'implicit', ['https://a.com', 'https://b.com'])")
    #expect(result as? [String] == ["1.0", "text", "implicit", "https://a.com,https://b.com"])
  }

  @Test("Returned class type")
  func returnedClass() async throws {
    #expect(try await types("dictionary()") as? [String: String] == ["key": "value"])
  }
}
