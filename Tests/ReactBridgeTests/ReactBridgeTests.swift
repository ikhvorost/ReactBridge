import SwiftSyntax
import SwiftSyntaxMacros
import SwiftSyntaxMacrosTestSupport
import Testing

// Macro implementations build for the host, so the corresponding module is not available when cross-compiling.
// Cross-compiled tests may still make use of the macro itself in end-to-end tests.
#if DEBUG && canImport(ReactBridgeMacros)

@testable import ReactBridgeMacros

@Suite struct ReactMethodTests {
  
  let macros: [String: Macro.Type] = [
    "ReactMethod": ReactMethod.self,
  ]
  
  /// The generated function as the macro makes it. The next lines are indented as members of a class.
  func rct_export(name: String, selector: String, isSync: Bool = false, jsName: String? = nil) -> String {
    ReactMethod.reactExport(jsName: "\"\(jsName ?? name)\"", objcName: selector, isSync: isSync)
      .trimmedDescription
      .split(separator: "\n", omittingEmptySubsequences: false)
      .enumerated()
      .map { $0.offset == 0 ? String($0.element) : "  " + $0.element }
      .joined(separator: "\n")
  }
  
  @Test func selectors() {
    // default
    assertMacroExpansion(
      """
      @ReactModule
      class A {
        @ReactMethod
        @objc
        func test(count: Int) {}
      
        @ReactMethod
        @objc
        func test(_ count: Int) {}
      
        @ReactMethod
        @objc
        func test(in count: Int) {}
      
        @ReactMethod
        @objc
        func test(in _: Int) {}
      
        @ReactMethod
        @objc
        func test(_: Int) {}
      
        @ReactMethod
        @objc
        func test(_: Int, text: String) {}
      
        @ReactMethod
        @objc
        func test(_: Int, _ text: String) {}
      
        @ReactMethod
        @objc
        func test(_: Int, text _: String) {}
      
        @ReactMethod
        @objc
        func test(_: Int, _: String) {}
      
        @ReactMethod
        @objc
        func test(_ text: String?) {}
      
        @ReactMethod
        @objc
        func test(point: CGPoint, array: [Int], dict: [String : Int], set: Set<Int>) {}
      
        @ReactMethod
        @objc
        func test(resolve: @escaping RCTPromiseResolveBlock, reject: RCTPromiseRejectBlock) {}
      
        @ReactMethod
        @objc
        func test(countOfItems: Int) {}
      }
      """,
      expandedSource:
      """
      @ReactModule
      class A {
        @objc
        func test(count: Int) {}
      
        \(rct_export(name: "test", selector: "testWithCount:(NSInteger)count"))
        @objc
        func test(_ count: Int) {}
      
        \(rct_export(name: "test", selector: "test:(NSInteger)count"))
        @objc
        func test(in count: Int) {}
      
        \(rct_export(name: "test", selector: "testIn:(NSInteger)count"))
        @objc
        func test(in _: Int) {}
      
        \(rct_export(name: "test", selector: "testIn:(NSInteger)_"))
        @objc
        func test(_: Int) {}
      
        \(rct_export(name: "test", selector: "test:(NSInteger)_"))
        @objc
        func test(_: Int, text: String) {}
      
        \(rct_export(name: "test", selector: "test:(NSInteger)_ text:(NSString * _Nonnull)text"))
        @objc
        func test(_: Int, _ text: String) {}
      
        \(rct_export(name: "test", selector: "test:(NSInteger)_ :(NSString * _Nonnull)text"))
        @objc
        func test(_: Int, text _: String) {}
      
        \(rct_export(name: "test", selector: "test:(NSInteger)_ text:(NSString * _Nonnull)_"))
        @objc
        func test(_: Int, _: String) {}
      
        \(rct_export(name: "test", selector: "test:(NSInteger)_ :(NSString * _Nonnull)_"))
        @objc
        func test(_ text: String?) {}
      
        \(rct_export(name: "test", selector: "test:(NSString * _Nullable)text"))
        @objc
        func test(point: CGPoint, array: [Int], dict: [String : Int], set: Set<Int>) {}
      
        \(rct_export(name: "test", selector: "testWithPoint:(CGPoint)point array:(NSArray<NSNumber *> * _Nonnull)array dict:(NSDictionary * _Nonnull)dict set:(NSSet * _Nonnull)set"))
        @objc
        func test(resolve: @escaping RCTPromiseResolveBlock, reject: RCTPromiseRejectBlock) {}
      
        \(rct_export(name: "test", selector: "testWithResolve:(RCTPromiseResolveBlock)resolve reject:(RCTPromiseRejectBlock)reject"))
        @objc
        func test(countOfItems: Int) {}
      
        \(rct_export(name: "test", selector: "testWithCountOfItems:(NSInteger)countOfItems"))
      }
      """,
      macros: macros
    )
    
    // firstLabelWithDifferentParamName
    assertMacroExpansion(
      """
      @ReactModule
      class A {
        @ReactMethod
        @objc
        func test(title name: String) {}
      
        @ReactMethod
        @objc
        func test(title name: String, location place: String) {}
      
        @ReactMethod
        @objc
        func test(with name: String) {}
      
        @ReactMethod
        @objc
        func test(from start: Int) {}
      
        @ReactMethod
        @objc
        func test(from: Int) {}
      }
      """,
      expandedSource:
      """
      @ReactModule
      class A {
        @objc
        func test(title name: String) {}
      
        \(rct_export(name: "test", selector: "testWithTitle:(NSString * _Nonnull)name"))
        @objc
        func test(title name: String, location place: String) {}
      
        \(rct_export(name: "test", selector: "testWithTitle:(NSString * _Nonnull)name location:(NSString * _Nonnull)place"))
        @objc
        func test(with name: String) {}
      
        \(rct_export(name: "test", selector: "testWith:(NSString * _Nonnull)name"))
        @objc
        func test(from start: Int) {}
      
        \(rct_export(name: "test", selector: "testFrom:(NSInteger)start"))
        @objc
        func test(from: Int) {}
      
        \(rct_export(name: "test", selector: "testFrom:(NSInteger)from"))
      }
      """,
      macros: macros
    )
    
    // objcSelector
    assertMacroExpansion(
      """
      @ReactModule
      class A {
        @ReactMethod
        @objc(createEvent:at:)
        func create(title: String, location: String) {}
      
        @ReactMethod
        @objc(run)
        func run() {}
      
        @ReactMethod
        @objc(setCount:)
        func test(count: Int) {}
      
        @ReactMethod
        @objc(add::)
        func add(a: Int, b: Int) {}
      
        @ReactMethod
        @objc()
        func empty() {}
      }
      """,
      expandedSource:
      """
      @ReactModule
      class A {
        @objc(createEvent:at:)
        func create(title: String, location: String) {}
      
        \(rct_export(name: "create", selector: "createEvent:(NSString * _Nonnull)title at:(NSString * _Nonnull)location"))
        @objc(run)
        func run() {}
      
        \(rct_export(name: "run", selector: "run"))
        @objc(setCount:)
        func test(count: Int) {}
      
        \(rct_export(name: "test", selector: "setCount:(NSInteger)count"))
        @objc(add::)
        func add(a: Int, b: Int) {}
      
        \(rct_export(name: "add", selector: "add:(NSInteger)a :(NSInteger)b"))
        @objc()
        func empty() {}
      
        \(rct_export(name: "empty", selector: "empty"))
      }
      """,
      macros: macros
    )
    
    // backticks
    assertMacroExpansion(
      """
      @ReactModule
      class A {
        @ReactMethod
        @objc
        func `default`(`class`: Int) {}
      }
      """,
      expandedSource:
      """
      @ReactModule
      class A {
        @objc
        func `default`(`class`: Int) {}
      
        \(rct_export(name: "default", selector: "defaultWithClass:(NSInteger)class"))
      }
      """,
      macros: macros
    )
  }
  
  @Test func types() {
    // moreTypes
    assertMacroExpansion(
      """
      @ReactModule
      class A {
        @ReactMethod
        @objc
        func test(a: Float32, b: Float64, c: IndexSet, d: Locale, e: TimeZone, f: CGAffineTransform, g: UIEdgeInsets, h: CGColor, i: AnyHashable, j: TimeInterval, k: NSObject) {}
      }
      """,
      expandedSource:
      """
      @ReactModule
      class A {
        @objc
        func test(a: Float32, b: Float64, c: IndexSet, d: Locale, e: TimeZone, f: CGAffineTransform, g: UIEdgeInsets, h: CGColor, i: AnyHashable, j: TimeInterval, k: NSObject) {}
      
        \(rct_export(name: "test", selector: "testWithA:(float)a b:(double)b c:(NSIndexSet * _Nonnull)c d:(NSLocale * _Nonnull)d e:(NSTimeZone * _Nonnull)e f:(CGAffineTransform)f g:(UIEdgeInsets)g h:(CGColor)h i:(id  _Nonnull)i j:(double)j k:(id  _Nonnull)k"))
      }
      """,
      macros: macros
    )
    
    // qualifiedAndImplicitlyUnwrappedTypes
    assertMacroExpansion(
      """
      @ReactModule
      class A {
        @ReactMethod
        @objc
        func test(a: Foundation.Date, b: Swift.String, c: String!, d: Swift.Array<Foundation.URL>, e: [Foundation.Data]?) {}
      }
      """,
      expandedSource:
      """
      @ReactModule
      class A {
        @objc
        func test(a: Foundation.Date, b: Swift.String, c: String!, d: Swift.Array<Foundation.URL>, e: [Foundation.Data]?) {}
      
        \(rct_export(name: "test", selector: "testWithA:(NSDate * _Nonnull)a b:(NSString * _Nonnull)b c:(NSString * _Nullable)c d:(NSArray<NSURL *> * _Nonnull)d e:(NSArray<NSData *> * _Nullable)e"))
      }
      """,
      macros: macros
    )
    
    // noConverters
    do {
      let diagnostics = [
        DiagnosticSpec(message: ErrorMessage.unsupportedType(typeName: "NSMutableArray").message, line: 5, column: 16),
        DiagnosticSpec(message: ErrorMessage.unsupportedType(typeName: "NSMutableDictionary").message, line: 9, column: 16),
        DiagnosticSpec(message: ErrorMessage.unsupportedType(typeName: "NSMutableSet").message, line: 13, column: 15),
        DiagnosticSpec(message: ErrorMessage.unsupportedType(typeName: "Decimal").message, line: 17, column: 17),
        DiagnosticSpec(message: ErrorMessage.unsupportedType(typeName: "MyModule.Date").message, line: 21, column: 16),
      ]
      
      assertMacroExpansion(
        """
        @ReactModule
        class A {
          @ReactMethod
          @objc
          func b(list: NSMutableArray) {}
        
          @ReactMethod
          @objc
          func c(dict: NSMutableDictionary) {}
        
          @ReactMethod
          @objc
          func d(set: NSMutableSet) {}
        
          @ReactMethod
          @objc
          func e(color: Decimal) {}
        
          @ReactMethod
          @objc
          func f(date: MyModule.Date) {}
        }
        """,
        expandedSource:
        """
        @ReactModule
        class A {
          @objc
          func b(list: NSMutableArray) {}
          @objc
          func c(dict: NSMutableDictionary) {}
          @objc
          func d(set: NSMutableSet) {}
          @objc
          func e(color: Decimal) {}
          @objc
          func f(date: MyModule.Date) {}
        }
        """,
        diagnostics: diagnostics,
        macros: macros
      )
    }
  }
  
  @Test func context() {
    // moduleOnly
    do {
      let diagnostic = DiagnosticSpec(message: ErrorMessage.moduleOnly(macroName: "ReactMethod").message, line: 2, column: 3)
      
      assertMacroExpansion(
        """
        class A {
          @ReactMethod
          @objc
          func test() {}
        }
        """,
        expandedSource:
        """
        class A {
          @objc
          func test() {}
        }
        """,
        diagnostics: [diagnostic],
        macros: macros
      )
    }
    
    // noAttributedContext
    do {
      let moduleOnly = ErrorMessage.moduleOnly(macroName: "ReactMethod").message
      
      // No enclosing declaration
      assertMacroExpansion(
        """
        @ReactMethod
        @objc
        func test() {}
        """,
        expandedSource:
        """
        @objc
        func test() {}
        """,
        diagnostics: [DiagnosticSpec(message: moduleOnly, line: 1, column: 1)],
        macros: macros
      )
      
      // Attributes of the enclosing class are conditional (`#if`), not plain attributes
      assertMacroExpansion(
        """
        #if DEBUG
        @MainActor
        #endif
        class A {
          @ReactMethod
          @objc
          func test() {}
        }
        """,
        expandedSource:
        """
        #if DEBUG
        @MainActor
        #endif
        class A {
          @objc
          func test() {}
        }
        """,
        diagnostics: [DiagnosticSpec(message: moduleOnly, line: 5, column: 3)],
        macros: macros
      )
    }
    
    // extension
    assertMacroExpansion(
      """
      extension A {
        @ReactMethod
        @objc
        func test() {}
      }
      """,
      expandedSource:
      """
      extension A {
        @objc
        func test() {}
      
        \(rct_export(name: "test", selector: "test"))
      }
      """,
      macros: macros
    )
    
    // qualifiedModule
    assertMacroExpansion(
      """
      @ReactBridge.ReactModule
      class A {
        @ReactMethod
        @objc
        func test() {}
      }
      """,
      expandedSource:
      """
      @ReactBridge.ReactModule
      class A {
        @objc
        func test() {}
      
        \(rct_export(name: "test", selector: "test"))
      }
      """,
      macros: macros
    )
    
    // reactView
    assertMacroExpansion(
      """
      @ReactView
      class A {
        @ReactMethod
        @objc
        func test() {}
      }
      """,
      expandedSource:
      """
      @ReactView
      class A {
        @objc
        func test() {}
      
        \(rct_export(name: "test", selector: "test"))
      }
      """,
      macros: macros
    )
  }
  
  @Test func errors() {
    // diagnosticID
    do {
      let diagnosticID = ErrorMessage.funcOnly(macroName: "ReactMethod").diagnosticID
      #expect("\(diagnosticID)" == #"MessageID(domain: "ReactBridge", id: "ReactBridge: @ReactMethod can only be applied to a func")"#)
    }
    
    // var
    do {
      let diagnostic = DiagnosticSpec(message: ErrorMessage.funcOnly(macroName: "ReactMethod").message, line: 3, column: 3)
      
      assertMacroExpansion(
        """
        @ReactModule
        class A {
          @ReactMethod
          var name: String
        }
        """,
        expandedSource:
        """
        @ReactModule
        class A {
          var name: String
        }
        """,
        diagnostics: [diagnostic],
        macros: macros
      )
    }
    
    // objc
    do {
      let diagnostic = DiagnosticSpec(message: ErrorMessage.objcOnly(name: "test").message, line: 3, column: 3)
      
      assertMacroExpansion(
        """
        @ReactModule
        class A {
          @ReactMethod
          func test() {}
        }
        """,
        expandedSource:
        """
        @ReactModule
        class A {
          func test() {}
        }
        """,
        diagnostics: [diagnostic],
        macros: macros
      )
    }
    
    // unsupportedFuncs
    do {
      let diagnostics = [
        DiagnosticSpec(message: ErrorMessage.unsupportedFunc(name: "a", modifier: "static").message, line: 5, column: 3),
        DiagnosticSpec(message: ErrorMessage.unsupportedFunc(name: "b", modifier: "class").message, line: 9, column: 3),
        DiagnosticSpec(message: ErrorMessage.unsupportedFunc(name: "c", modifier: "async").message, line: 13, column: 12),
        DiagnosticSpec(message: ErrorMessage.unsupportedFunc(name: "d", modifier: "throws").message, line: 17, column: 12),
      ]
      
      assertMacroExpansion(
        """
        @ReactModule
        class A {
          @ReactMethod
          @objc
          static func a() {}
        
          @ReactMethod
          @objc
          class func b() {}
        
          @ReactMethod
          @objc
          func c() async {}
        
          @ReactMethod
          @objc
          func d() throws {}
        }
        """,
        expandedSource:
        """
        @ReactModule
        class A {
          @objc
          static func a() {}
          @objc
          class func b() {}
          @objc
          func c() async {}
          @objc
          func d() throws {}
        }
        """,
        diagnostics: diagnostics,
        macros: macros
      )
    }
    
    // nilJSName
    do {
      let diagnostic = DiagnosticSpec(message: ErrorMessage.nilArgument(name: "jsName").message, line: 3, column: 16)
      
      assertMacroExpansion(
        """
        @ReactModule
        class A {
          @ReactMethod(jsName: nil)
          @objc
          func test(count: Int) {}
        }
        """,
        expandedSource:
        """
        @ReactModule
        class A {
          @objc
          func test(count: Int) {}
        }
        """,
        diagnostics: [diagnostic],
        macros: macros
      )
    }
  }
  
  @Test func returnTypes() {
    // nonSync
    do {
      let nonSync = DiagnosticSpec(message: ErrorMessage.nonSync.message, line: 3, column: 3, severity: .warning)
      
      assertMacroExpansion(
        """
        @ReactModule
        class A {
          @ReactMethod
          @objc
          func test() -> String {}
        }
        """,
        expandedSource:
        """
        @ReactModule
        class A {
          @objc
          func test() -> String {}
        
          \(rct_export(name: "test", selector: "test"))
        }
        """,
        diagnostics: [nonSync],
        macros: macros
      )
    }
    
    // mustBeClass
    do {
      let mustBeClass = DiagnosticSpec(message: ErrorMessage.mustBeClass.message, line: 5, column: 18, severity: .error)
      
      assertMacroExpansion(
        """
        @ReactModule
        class A {
          @ReactMethod(isSync: true)
          @objc
          func test() -> Int {}
        }
        """,
        expandedSource:
        """
        @ReactModule
        class A {
          @objc
          func test() -> Int {}
        }
        """,
        diagnostics: [mustBeClass],
        macros: macros
      )
    }
    
    // syncReturnTypes
    assertMacroExpansion(
      """
      @ReactModule
      class A {
        @ReactMethod(isSync: true)
        @objc
        func test() -> String? {}
      
        @ReactMethod(isSync: true)
        @objc
        func test() -> [String] {}
      
        @ReactMethod(isSync: true)
        @objc
        func test() -> [String : Int]? {}
      
        @ReactMethod(isSync: true)
        @objc
        func test() -> Set<String> {}
      }
      """,
      expandedSource:
      """
      @ReactModule
      class A {
        @objc
        func test() -> String? {}
      
        \(rct_export(name: "test", selector: "test", isSync: true))
        @objc
        func test() -> [String] {}
      
        \(rct_export(name: "test", selector: "test", isSync: true))
        @objc
        func test() -> [String : Int]? {}
      
        \(rct_export(name: "test", selector: "test", isSync: true))
        @objc
        func test() -> Set<String> {}
      
        \(rct_export(name: "test", selector: "test", isSync: true))
      }
      """,
      macros: macros
    )
    
    // voidReturnType
    assertMacroExpansion(
      """
      @ReactModule
      class A {
        @ReactMethod
        @objc
        func test() -> Void {}
      
        @ReactMethod
        @objc
        func test() -> () {}
      }
      """,
      expandedSource:
      """
      @ReactModule
      class A {
        @objc
        func test() -> Void {}
      
        \(rct_export(name: "test", selector: "test"))
        @objc
        func test() -> () {}
      
        \(rct_export(name: "test", selector: "test"))
      }
      """,
      macros: macros
    )
  }
  
  @Test func exports() {
    // params
    assertMacroExpansion(
      """
      @ReactModule
      class A {
        @ReactMethod(jsName: "add", isSync: true)
        @objc
        func test(count: Int) {}
      }
      """,
      expandedSource:
      """
      @ReactModule
      class A {
        @objc
        func test(count: Int) {}
      
        \(rct_export(name: "test", selector: "testWithCount:(NSInteger)count", isSync: true, jsName: "add"))
      }
      """,
      macros: macros
    )
    
    // overloads
    // The expected generated function names are spelled out literally (not by `rct_export`)
    // to be sure that they are unique among overloads.
    assertMacroExpansion(
      """
      @ReactModule
      class A {
        @ReactMethod(jsName: "createWithTitle")
        @objc
        func create(title: String) {}
      
        @ReactMethod(jsName: "createWithLocation")
        @objc
        func create(title: String, location: String) {}
      
        @ReactMethod
        @objc
        func create() {}
      }
      """,
      expandedSource:
      """
      @ReactModule
      class A {
        @objc
        func create(title: String) {}
      
        @objc static nonisolated func __rct_export__createWithTitle_() -> UnsafeRawPointer {
          ReactBridgeUtils.methodInfo("createWithTitle", objcName: "createWithTitle:(NSString * _Nonnull)title", isSync: false)
        }
        @objc
        func create(title: String, location: String) {}
      
        @objc static nonisolated func __rct_export__createWithTitle_location_() -> UnsafeRawPointer {
          ReactBridgeUtils.methodInfo("createWithLocation", objcName: "createWithTitle:(NSString * _Nonnull)title location:(NSString * _Nonnull)location", isSync: false)
        }
        @objc
        func create() {}
      
        @objc static nonisolated func __rct_export__create() -> UnsafeRawPointer {
          ReactBridgeUtils.methodInfo("create", objcName: "create", isSync: false)
        }
      }
      """,
      macros: macros
    )
  }
}

/// The module registration as the macro makes it.
func initializeModule(name: String) -> DeclSyntax {
  ReactModule.moduleInitializer(name: name)
}

/// The generated declaration as text. The next lines are indented as members of a class.
func indented(_ decl: DeclSyntax, by spaces: Int, firstLine: Bool = true) -> String {
  let padding = String(repeating: " ", count: spaces)
  return decl.trimmedDescription
    .split(separator: "\n", omittingEmptySubsequences: false)
    .enumerated()
    .map { $0.offset == 0 && !firstLine ? String($0.element) : padding + $0.element }
    .joined(separator: "\n")
}

@Suite struct ReactModuleTests {
  
  private let macros: [String: Macro.Type] = [
    "ReactModule": ReactModule.self
  ]
  
  func methods(className: String, jsName: String? = nil, requiresMainQueueSetup: Bool = false, override: Bool = false, access: String = "") -> String {
    let members = [
      initializeModule(name: className),
      ReactModule.moduleName(name: "\"\(jsName ?? className)\"", override: override, access: access),
      ReactModule.requiresMainQueueSetup(value: requiresMainQueueSetup, override: override, access: access),
    ]
    return "\n" + members.map { indented($0, by: 4) }.joined(separator: "\n\n")
  }
  
  @Test func errors() {
    // struct
    do {
      let diagnostic = DiagnosticSpec(message: ErrorMessage.classOnly(macroName: "ReactModule").message, line: 1, column: 1)
          
      assertMacroExpansion(
        """
        @ReactModule
        struct Module {}
        """,
        expandedSource:
        """
        struct Module {}
        """,
        diagnostics: [diagnostic],
        macros: macros
      )
    }
    
    // NSObject
    do {
      let diagnostic = DiagnosticSpec(message: ErrorMessage.mustInherit(className: "Module", superclassName: "NSObject", orExisting: "module").message, line: 2, column: 7)
      
      assertMacroExpansion(
        """
        @ReactModule
        class Module {}
        """,
        expandedSource:
        """
        class Module {}
        """,
        diagnostics: [diagnostic],
        macros: macros
      )
    }
    
    // RCTBridgeModule
    do {
      let diagnostic = DiagnosticSpec(message: ErrorMessage.mustConform(className: "Module", protocolName: "RCTBridgeModule").message, line: 2, column: 7)
      
      assertMacroExpansion(
        """
        @ReactModule
        class Module: NSObject {}
        """,
        expandedSource:
        """
        class Module: NSObject {}
        """,
        diagnostics: [diagnostic],
        macros: macros
      )
    }
    
    // generic
    do {
      let diagnostic = DiagnosticSpec(message: ErrorMessage.genericClass(macroName: "ReactModule").message, line: 2, column: 13)
      
      assertMacroExpansion(
        """
        @ReactModule
        class Module<T>: NSObject, RCTBridgeModule {
        }
        """,
        expandedSource:
        """
        class Module<T>: NSObject, RCTBridgeModule {
        }
        """,
        diagnostics: [diagnostic],
        macros: macros
      )
    }
    
    // nilArguments
    do {
      let diagnostic = DiagnosticSpec(message: ErrorMessage.nilArgument(name: "jsName").message, line: 1, column: 14)
      
      assertMacroExpansion(
        """
        @ReactModule(jsName: nil)
        class Module: NSObject, RCTBridgeModule {
        }
        """,
        expandedSource:
        """
        class Module: NSObject, RCTBridgeModule {
        }
        """,
        diagnostics: [diagnostic],
        macros: macros
      )
    }
    
    // mustInheritMessage
    #expect(ErrorMessage.mustInherit(className: "A", superclassName: "B").message == "ReactBridge: 'A' must inherit 'B'")
  }
  
  @Test func inheritance() {
    // default
    assertMacroExpansion(
      """
      @ReactModule
      class Module: NSObject, RCTBridgeModule {
      }
      """,
      expandedSource:
      """
      class Module: NSObject, RCTBridgeModule {
      \(methods(className: "Module"))
      }
      """,
      macros: macros
    )
    
    // RCTEventEmitter
    assertMacroExpansion(
      """
      @ReactModule
      class Module: RCTEventEmitter {
      }
      """,
      expandedSource:
      """
      class Module: RCTEventEmitter {
      \(methods(className: "Module", override: true))
      }
      """,
      macros: macros
    )
    
    // similarNames
    do {
      let diagnostic = DiagnosticSpec(message: ErrorMessage.mustConform(className: "Module", protocolName: "RCTBridgeModule").message, line: 2, column: 7)
      
      // A class whose superclass only contains `NSObject` in its name is not `NSObject`
      assertMacroExpansion(
        """
        @ReactModule
        class Module: MyNSObjectBase {
        }
        """,
        expandedSource:
        """
        class Module: MyNSObjectBase {
        \(methods(className: "Module", override: true))
        }
        """,
        macros: macros
      )
      
      // A protocol that only contains `RCTBridgeModule` in its name is not `RCTBridgeModule`
      assertMacroExpansion(
        """
        @ReactModule
        class Module: NSObject, RCTBridgeModuleExtras {
        }
        """,
        expandedSource:
        """
        class Module: NSObject, RCTBridgeModuleExtras {
        }
        """,
        diagnostics: [diagnostic],
        macros: macros
      )
    }
    
    // qualifiedAndUnsupportedInheritedTypes
    do {
      let diagnostic = DiagnosticSpec(message: ErrorMessage.mustConform(className: "Module", protocolName: "RCTBridgeModule").message, line: 2, column: 7)
      
      // A module qualifier is ignored
      assertMacroExpansion(
        """
        @ReactModule
        class Module: Foundation.NSObject, React.RCTBridgeModule {
        }
        """,
        expandedSource:
        """
        class Module: Foundation.NSObject, React.RCTBridgeModule {
        \(methods(className: "Module"))
        }
        """,
        macros: macros
      )
      
      // An inherited type that is neither a plain nor a qualified name has no name
      assertMacroExpansion(
        """
        @ReactModule
        class Module: NSObject, any RCTBridgeModule {
        }
        """,
        expandedSource:
        """
        class Module: NSObject, any RCTBridgeModule {
        }
        """,
        diagnostics: [diagnostic],
        macros: macros
      )
    }
    
    // nested
    do {
      // The members are indented one more level inside `Outer`
      let members = methods(className: "Module")
        .split(separator: "\n", omittingEmptySubsequences: false)
        .map { $0.isEmpty ? String($0) : "  " + $0 }
        .joined(separator: "\n")
      
      assertMacroExpansion(
        """
        class Outer {
          @ReactModule
          class Module: NSObject, RCTBridgeModule {
          }
        }
        """,
        expandedSource:
        """
        class Outer {
          class Module: NSObject, RCTBridgeModule {
        \(members)
          }
        }
        """,
        macros: macros
      )
    }
  }
  
  @Test func accessLevels() {
    for (modifier, access) in [("public", "public "), ("open", "public "), ("package", "package "), ("private", ""), ("internal", "")] {
      // module
      assertMacroExpansion(
        """
        @ReactModule
        \(modifier) class Module: NSObject, RCTBridgeModule {
        }
        """,
        expandedSource:
        """
        \(modifier) class Module: NSObject, RCTBridgeModule {
        \(methods(className: "Module", access: access))
        }
        """,
        macros: macros
      )
      
      // inherited module
      assertMacroExpansion(
        """
        @ReactModule
        \(modifier) class Module: RCTEventEmitter {
        }
        """,
        expandedSource:
        """
        \(modifier) class Module: RCTEventEmitter {
        \(methods(className: "Module", override: true, access: access))
        }
        """,
        macros: macros
      )
    }
  }
  
  @Test func methods() {
    // duplicateMethodName
    do {
      let diagnostics = [
        DiagnosticSpec(message: ErrorMessage.duplicateMethodName(name: "\"test\"").message, line: 6, column: 3),
        DiagnosticSpec(message: ErrorMessage.duplicateMethodName(name: "\"test\"").message, line: 9, column: 3),
      ]
      
      assertMacroExpansion(
        """
        @ReactModule
        class Module: NSObject, RCTBridgeModule {
          @ReactMethod
          @objc func test(count: Int) {}
        
          @ReactMethod
          @objc func test(title: String, location: String) {}
        
          @ReactMethod
          @objc func test(_ a: Int, _ b: Int, _ c: Int) {}
        }
        """,
        expandedSource:
        """
        class Module: NSObject, RCTBridgeModule {
          @ReactMethod
          @objc func test(count: Int) {}
        
          @ReactMethod
          @objc func test(title: String, location: String) {}
        
          @ReactMethod
          @objc func test(_ a: Int, _ b: Int, _ c: Int) {}
        \(methods(className: "Module"))
        }
        """,
        diagnostics: diagnostics,
        macros: macros
      )
    }
    
    // qualifiedMethod
    do {
      let diagnostic = DiagnosticSpec(message: ErrorMessage.duplicateMethodName(name: "\"test\"").message, line: 6, column: 3)
      
      assertMacroExpansion(
        """
        @ReactModule
        class Module: NSObject, RCTBridgeModule {
          @ReactBridge.ReactMethod
          @objc func test(count: Int) {}
        
          @ReactBridge.ReactMethod
          @objc func test(title: String) {}
        }
        """,
        expandedSource:
        """
        class Module: NSObject, RCTBridgeModule {
          @ReactBridge.ReactMethod
          @objc func test(count: Int) {}
        
          @ReactBridge.ReactMethod
          @objc func test(title: String) {}
        \(methods(className: "Module"))
        }
        """,
        diagnostics: [diagnostic],
        macros: macros
      )
    }
    
    // uniqueMethodNames
    assertMacroExpansion(
      """
      @ReactModule
      class Module: NSObject, RCTBridgeModule {
        @ReactMethod(jsName: "testCount")
        @objc func test(count: Int) {}
      
        @ReactMethod
        @objc func test(title: String) {}
      }
      """,
      expandedSource:
      """
      class Module: NSObject, RCTBridgeModule {
        @ReactMethod(jsName: "testCount")
        @objc func test(count: Int) {}
      
        @ReactMethod
        @objc func test(title: String) {}
      \(methods(className: "Module"))
      }
      """,
      macros: macros
    )
    
    // nonFunctionMembers
    assertMacroExpansion(
      """
      @ReactModule
      class Module: NSObject, RCTBridgeModule {
        var count = 0
      
        @objc func plain() {}
      }
      """,
      expandedSource:
      """
      class Module: NSObject, RCTBridgeModule {
        var count = 0
      
        @objc func plain() {}
      \(methods(className: "Module"))
      }
      """,
      macros: macros
    )
  }
  
  @Test func params() {
    assertMacroExpansion(
      """
      @ReactModule(jsName: "Module2", requiresMainQueueSetup: true, methodQueue: .main)
      class A: NSObject, RCTBridgeModule {
      }
      """,
      expandedSource:
      """
      class A: NSObject, RCTBridgeModule {
      \(methods(className: "A", jsName: "Module2", requiresMainQueueSetup: true))

      \(indented(ReactModule.methodQueue(queue: ".main"), by: 4))
      }
      """,
      macros: macros
    )
  }
}

@Suite struct ReactPropertyTests {
  let macros: [String: Macro.Type] = [
    "ReactProperty": ReactProperty.self,
  ]
  
  func propConfig(name: String, objcType: String, keyPath: String? = nil, isCustom: Bool = false) -> String {
    let decl = ReactProperty.propConfig(name: name, objcType: objcType, keyPath: "\"\(isCustom ? "__custom__" : (keyPath ?? name))\"")
    return indented(decl, by: 2, firstLine: false)
  }
  
  @Test func errors() {
    // func
    do {
      let diagnostic = DiagnosticSpec(message: ErrorMessage.varOnly(macroName: "ReactProperty").message, line: 3, column: 3)
      
      assertMacroExpansion(
        """
        @ReactView
        class View {
          @ReactProperty
          func hide() {}
        }
        """,
        expandedSource:
        """
        @ReactView
        class View {
          func hide() {}
        }
        """,
        diagnostics: [diagnostic],
        macros: macros
      )
    }
    
    // viewOnly
    do {
      let diagnostic = DiagnosticSpec(message: ErrorMessage.viewOnly(macroName: "ReactProperty").message, line: 2, column: 3)
      
      assertMacroExpansion(
        """
        class View {
          @ReactProperty
          var a: Int
        }
        """,
        expandedSource:
        """
        class View {
          var a: Int
        }
        """,
        diagnostics: [diagnostic],
        macros: macros
      )
    }
    
    // noType
    do {
      let diagnostic = DiagnosticSpec(message: ErrorMessage.varNoType(name: "a").message, line: 4, column: 7)
      
      assertMacroExpansion(
        """
        @ReactView
        class View {
          @ReactProperty
          let a = 10
        }
        """,
        expandedSource:
        """
        @ReactView
        class View {
          let a = 10
        }
        """,
        diagnostics: [diagnostic],
        macros: macros
      )
    }
    
    // multiple
    do {
      // SwiftSyntaxMacroExpansion
      enum MacroApplicationError: String {
        //case accessorMacroOnVariableWithMultipleBindings = "accessor macro can only be applied to a single variable"
        case peerMacroOnVariableWithMultipleBindings = "peer macro can only be applied to a single variable"
        //case malformedAccessor = "macro returned a malformed accessor. Accessors should start with an introducer like 'get' or 'set'."
      }
      
      let diagnostic = DiagnosticSpec(message: MacroApplicationError.peerMacroOnVariableWithMultipleBindings.rawValue, line: 3, column: 3)
      
      assertMacroExpansion(
        """
        @ReactView
        class View {
          @ReactProperty
          let a: Int = 10, b: Int = 20
        }
        """,
        expandedSource:
        """
        @ReactView
        class View {
          let a: Int = 10, b: Int = 20
        }
        """,
        diagnostics: [diagnostic],
        macros: macros
      )
    }
    
    // tuplePattern
    do {
      let diagnostic = DiagnosticSpec(message: ErrorMessage.unsupportedType(typeName: "(Int, Int)").message, line: 4, column: 15)
      
      assertMacroExpansion(
        """
        @ReactView
        class View {
          @ReactProperty
          var (a, b): (Int, Int)
        }
        """,
        expandedSource:
        """
        @ReactView
        class View {
          var (a, b): (Int, Int)
        }
        """,
        diagnostics: [diagnostic],
        macros: macros
      )
    }
    
    // unsupported
    do {
      let unsupported1 = DiagnosticSpec(message: ErrorMessage.unsupportedType(typeName: "MyType").message, line: 4, column: 10)
      let unsupported2 = DiagnosticSpec(message: ErrorMessage.unsupportedType(typeName: "Decimal").message, line: 7, column: 14)
      let unsupported3 = DiagnosticSpec(message: ErrorMessage.unsupportedType(typeName: "(Int, String)").message, line: 10, column: 14)
      let unsupported4 = DiagnosticSpec(message: ErrorMessage.unsupportedType(typeName: "((Int) -> Void)").message, line: 13, column: 10)
      
      assertMacroExpansion(
        """
        @ReactView
        class View {
          @ReactProperty
          var a: MyType<Int>?
        
          @ReactProperty
          var color: Decimal?
        
          @ReactProperty
          var tuple: (Int, String)?
        
          @ReactProperty
          var f: ((Int) -> Void)?
        }
        """,
        expandedSource:
        """
        @ReactView
        class View {
          var a: MyType<Int>?
          var color: Decimal?
          var tuple: (Int, String)?
          var f: ((Int) -> Void)?
        }
        """,
        diagnostics: [unsupported1, unsupported2, unsupported3, unsupported4],
        macros: macros
      )
    }
  }
  
  @Test func expansion() {
    // default
    assertMacroExpansion(
      """
      @ReactView
      class View {
        @ReactProperty
        var id: Int?
      
        @ReactProperty
        var name: String = ""
      
        @ReactProperty
        var title: String?
      
        @ReactProperty
        var array: [String]?
      
        @ReactProperty
        var dict: [String : Int]?
      
        @ReactProperty
        var title: Optional<String>
      
        @ReactProperty
        var array: Array<String>?
      
        @ReactProperty
        var dict: Dictionary<String, Int>?
      
        @ReactProperty
        var set: Set<String>?
      
        @ReactProperty
        var onDirect: RCTDirectEventBlock?
      
        @ReactProperty
        var onBubbling: RCTBubblingEventBlock?
      
        @ReactProperty
        var onCapturing: RCTCapturingEventBlock?
      
        @ReactProperty(keyPath: "muted")
        var isMute: Bool?
      }
      """,
      expandedSource:
      """
      @ReactView
      class View {
        var id: Int?
      
        \(propConfig(name: "id", objcType: "NSInteger"))
        var name: String = ""
      
        \(propConfig(name: "name", objcType: "NSString"))
        var title: String?
      
        \(propConfig(name: "title", objcType: "NSString"))
        var array: [String]?
      
        \(propConfig(name: "array", objcType: "NSArray"))
        var dict: [String : Int]?
      
        \(propConfig(name: "dict", objcType: "NSDictionary"))
        var title: Optional<String>
      
        \(propConfig(name: "title", objcType: "NSString"))
        var array: Array<String>?
      
        \(propConfig(name: "array", objcType: "NSArray"))
        var dict: Dictionary<String, Int>?
      
        \(propConfig(name: "dict", objcType: "NSDictionary"))
        var set: Set<String>?
      
        \(propConfig(name: "set", objcType: "NSSet"))
        var onDirect: RCTDirectEventBlock?
      
        \(propConfig(name: "onDirect", objcType: "RCTDirectEventBlock"))
        var onBubbling: RCTBubblingEventBlock?
      
        \(propConfig(name: "onBubbling", objcType: "RCTBubblingEventBlock"))
        var onCapturing: RCTCapturingEventBlock?
      
        \(propConfig(name: "onCapturing", objcType: "RCTCapturingEventBlock"))
        var isMute: Bool?
      
        \(propConfig(name: "isMute", objcType: "BOOL", keyPath: "muted"))
      }
      """,
      macros: macros
    )
    
    // custom
    assertMacroExpansion(
      """
      @ReactView
      class View {
        @ReactProperty(isCustom: true)
        var alpha: Double?
      }
      """,
      expandedSource:
      """
      @ReactView
      class View {
        var alpha: Double?
      
        \(propConfig(name: "alpha", objcType: "double", isCustom: true))
      }
      """,
      macros: macros
    )
    
    // extension
    assertMacroExpansion(
      """
      extension View {
        @ReactProperty
        var a: Int?
      }
      """,
      expandedSource:
      """
      extension View {
        var a: Int?
      
        \(propConfig(name: "a", objcType: "NSInteger"))
      }
      """,
      macros: macros
    )
    
    // backticks
    assertMacroExpansion(
      """
      @ReactView
      class View {
        @ReactProperty
        var `default`: Bool?
      }
      """,
      expandedSource:
      """
      @ReactView
      class View {
        var `default`: Bool?
      
        \(propConfig(name: "default", objcType: "BOOL"))
      }
      """,
      macros: macros
    )
  }
}

@Suite struct ReactViewTests {
  let macros: [String: Macro.Type] = [
    "ReactView": ReactView.self,
  ]
  
  func methods(className: String, jsName: String? = nil, access: String = "") -> String {
    let members = [
      initializeModule(name: className),
      ReactModule.moduleName(name: "\"\(jsName ?? className)\"", override: true, access: access),
      ReactModule.requiresMainQueueSetup(value: true, override: true, access: access),
      ReactModule.methodQueue(queue: ".main", override: true, access: access),
    ]
    return "\n" + members.map { indented($0, by: 4) }.joined(separator: "\n\n")
  }
  
  @Test func errors() {
    // struct
    do {
      let diagnostic = DiagnosticSpec(message: ErrorMessage.classOnly(macroName: "ReactView").message, line: 1, column: 1)
      
      assertMacroExpansion(
        """
        @ReactView
        struct View {}
        """,
        expandedSource:
        """
        struct View {}
        """,
        diagnostics: [diagnostic],
        macros: macros
      )
    }
    
    // RCTViewManager
    do {
      let diagnostic = DiagnosticSpec(message: ErrorMessage.mustInherit(className: "View", superclassName: "RCTViewManager", orExisting: "view manager").message, line: 2, column: 7, severity: .error)
      
      assertMacroExpansion(
        """
        @ReactView
        class View {}
        """,
        expandedSource:
        """
        class View {}
        """,
        diagnostics: [diagnostic],
        macros: macros
      )
    }
    
    // NSObject
    do {
      let diagnostic = DiagnosticSpec(message: ErrorMessage.mustInherit(className: "View", superclassName: "RCTViewManager", orExisting: "view manager").message, line: 2, column: 7, severity: .error)
      
      assertMacroExpansion(
        """
        @ReactView
        class View: NSObject {}
        """,
        expandedSource:
        """
        class View: NSObject {}
        """,
        diagnostics: [diagnostic],
        macros: macros
      )
    }
    
    // generic
    do {
      let diagnostic = DiagnosticSpec(message: ErrorMessage.genericClass(macroName: "ReactView").message, line: 2, column: 11)
      
      assertMacroExpansion(
        """
        @ReactView
        class View<T>: RCTViewManager {}
        """,
        expandedSource:
        """
        class View<T>: RCTViewManager {}
        """,
        diagnostics: [diagnostic],
        macros: macros
      )
    }
  }
  
  @Test func duplicateMethodNames() {
    let diagnostics = [
      DiagnosticSpec(message: ErrorMessage.duplicateMethodName(name: "\"reload\"").message, line: 6, column: 3),
    ]
    
    assertMacroExpansion(
      """
      @ReactView
      class View: RCTViewManager {
        @ReactMethod
        @objc func reload() {}
      
        @ReactMethod
        @objc func reload(autoPlay: Bool) {}
      }
      """,
      expandedSource:
      """
      class View: RCTViewManager {
        @ReactMethod
        @objc func reload() {}
      
        @ReactMethod
        @objc func reload(autoPlay: Bool) {}
      \(methods(className: "View"))
      }
      """,
      diagnostics: diagnostics,
      macros: macros
    )
  }
  
  @Test func accessLevels() {
    for (modifier, access) in [("public", "public "), ("open", "public "), ("package", "package "), ("private", ""), ("internal", "")] {
      assertMacroExpansion(
        """
        @ReactView
        \(modifier) class View: RCTViewManager {
        }
        """,
        expandedSource:
        """
        \(modifier) class View: RCTViewManager {
        \(methods(className: "View", access: access))
        }
        """,
        macros: macros
      )
    }
  }
  
  @Test func expansion() {
    // default
    assertMacroExpansion(
      """
      @ReactView
      class View: RCTViewManager {
      }
      """,
      expandedSource:
      """
      class View: RCTViewManager {
      \(methods(className: "View"))
      }
      """,
      macros: macros
    )
    
    // RNCWebViewManager
    assertMacroExpansion(
      """
      @ReactView
      class View: RNCWebViewManager {
      }
      """,
      expandedSource:
      """
      class View: RNCWebViewManager {
      \(methods(className: "View"))
      }
      """,
      macros: macros
    )
    
    // params
    assertMacroExpansion(
      """
      @ReactView(jsName: "MyView")
      class View: RCTViewManager {
      }
      """,
      expandedSource:
      """
      class View: RCTViewManager {
      \(methods(className: "View", jsName: "MyView"))
      }
      """,
      macros: macros
    )
  }
}

#endif
