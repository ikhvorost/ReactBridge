//
//  ReactModule.swift
//
//  Created by Iurii Khvorost <iurii.khvorost@gmail.com> on 2023/07/24.
//  Copyright © 2023 Iurii Khvorost. All rights reserved.
//
//  Permission is hereby granted, free of charge, to any person obtaining a copy
//  of this software and associated documentation files (the "Software"), to deal
//  in the Software without restriction, including without limitation the rights
//  to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
//  copies of the Software, and to permit persons to whom the Software is
//  furnished to do so, subject to the following conditions:
//
//  The above copyright notice and this permission notice shall be included in
//  all copies or substantial portions of the Software.
//
//  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
//  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
//  FITNESS FOR A PARTICULAR PURPOSE AND NON-INFRINGEMENT. IN NO EVENT SHALL THE
//  AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
//  LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
//  OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
//  THE SOFTWARE.
//

import SwiftSyntax
import SwiftSyntaxMacros
import SwiftDiagnostics


open class ReactModule {
}

extension ReactModule: MemberMacro {

  /// Swift 6.3 or later supports module initialization functions (`@section`)
  static let isSwiftVersion63: Bool = {
#if compiler(>=6.3)
    true
#else
    false
#endif
  }()

  static func initialize(name: String) -> DeclSyntax {
    """
    @section("__DATA,__mod_init_func")
    static let initialize_\(raw: name): @convention(c) () -> Void = {
      RCTRegisterModule(\(raw: name).self)
    }
    """
  }
  
  // Deprecated from Swift 6.3
  static let registerModule: DeclSyntax =
    """
    @objc static nonisolated func _registerModule() {
      RCTRegisterModule(self)
    }
    """
  
  static func moduleName(name: String, override: Bool = false) -> DeclSyntax {
    """
    @objc \(raw: override ? "override " : "")nonisolated class func moduleName() -> String! {
      \(raw: name)
    }
    """
  }
  
  static func requiresMainQueueSetup(value: Bool, override: Bool = false) -> DeclSyntax {
    """
    @objc \(raw: override ? "override " : "")nonisolated class func requiresMainQueueSetup() -> Bool {
      \(raw: value)
    }
    """
  }
  
  static func methodQueue(queue: String, override: Bool = false) -> DeclSyntax {
    """
    @objc \(raw: override ? "override " : "")nonisolated var methodQueue: DispatchQueue {
      \(raw: queue)
    }
    """
  }
  
  /// Reports `@ReactMethod` functions of a class that are exported to JavaScript under the same name.
  private static func diagnoseDuplicateNames(in classDecl: ClassDeclSyntax, context: some MacroExpansionContext) {
    var jsNames = Set<String>()
    
    for member in classDecl.memberBlock.members {
      guard let funcDecl = member.decl.as(FunctionDeclSyntax.self) else {
        continue
      }
      
      for case .attribute(let attribute) in funcDecl.attributes {
        guard attribute.attributeName.trimmedDescription == "ReactMethod" else {
          continue
        }
        
        let jsName = attribute.arguments()["jsName"]?.stringValue ?? "\"\(funcDecl.name.trimmed)\""
        if jsNames.insert(jsName).inserted == false {
          context.diagnose(Diagnostic(node: attribute, message: ErrorMessage.duplicateMethodName(name: jsName)))
        }
      }
    }
  }
  
  public static func expansion(of node: AttributeSyntax, providingMembersOf declaration: some DeclGroupSyntax, conformingTo protocols: [TypeSyntax], in context: some MacroExpansionContext) throws -> [DeclSyntax] {
    do {
      // Error: class
      guard let classDecl = declaration.as(ClassDeclSyntax.self) else {
        throw Diagnostic(node: declaration, message: ErrorMessage.classOnly(macroName: "\(self)"))
      }
      
      let className = "\(classDecl.name.trimmed)"
      
      // Error: generic class (a static `@section` registration isn't allowed in a generic type)
      if let generic = classDecl.genericParameterClause {
        throw Diagnostic(node: generic, message: ErrorMessage.genericClass(macroName: "\(self)"))
      }
      
      guard let inheritance = classDecl.inheritanceClause?.typeNames else {
        throw Diagnostic(node: classDecl.name, message: ErrorMessage.mustInherit(className: className, superclassName: "NSObject", orExisting: "module"))
      }
      
      var override = false
      if inheritance.contains("NSObject") {
        if inheritance.contains("RCTBridgeModule") == false {
          throw Diagnostic(node: classDecl.name, message: ErrorMessage.mustConform(className: className, protocolName: "RCTBridgeModule"))
        }
      }
      else {
        override = true
      }
      
      diagnoseDuplicateNames(in: classDecl, context: context)
      
      // Error: nil argument
      try node.validateNoNilArguments()
      
      let arguments = node.arguments()
      let jsName = arguments["jsName"]?.stringValue ?? "\"\(className)\""
      let mainQueueSetup = arguments["requiresMainQueueSetup"]?.boolValue == true
      let initialize = isSwiftVersion63
        ? initialize(name: className)
        : registerModule
      
      var items: [DeclSyntax] = [
        initialize,
        moduleName(name: jsName, override: override),
        requiresMainQueueSetup(value: mainQueueSetup, override: override),
      ]
      
      if let queue = arguments["methodQueue"]?.stringValue {
        items.append(methodQueue(queue: queue, override: override))
      }
      
      return items
    }
    catch let diagnostic as Diagnostic {
      context.diagnose(diagnostic)
    }
    return []
  }
}
