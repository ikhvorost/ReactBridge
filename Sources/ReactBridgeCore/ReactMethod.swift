//
//  ReactMethod.swift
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


/// Same list as `PREPOSITION(...)` in Swift's `lib/Basic/PartsOfSpeech.def`.
fileprivate let prepositions: Set<String> = [
  "above", "after", "along", "alongside", "as", "at", "before", "below", "by", "following", "for",
  "from", "given", "in", "including", "inside", "into", "matching", "of", "on", "passing",
  "preceding", "since", "to", "until", "using", "via", "when", "with", "within",
]

fileprivate extension String {
  var uppercasedFirst: String {
    prefix(1).uppercased() + dropFirst()
  }
  
  /// Swift omits the "With" prefix in an `@objc` selector when the first word of the first argument label is a preposition.
  var startsWithPreposition: Bool {
    let firstWord = prefix(1) + dropFirst().prefix { !$0.isUppercase }
    return prepositions.contains(firstWord.lowercased())
  }
}

/// The implementation of the `@ReactMethod` macro.
open class ReactMethod {
}

extension ReactMethod: PeerMacro {
  
  static func reactExport(jsName: String, objcName: String, isSync: Bool) -> DeclSyntax {
    // A unique suffix of the function among overloads. It's built from the Objective-C selector (that must be unique in a class)
    // without the types and parameter names: `testWithCount:(NSInteger)count text:(NSString * _Nonnull)text` -> `testWithCount_text_`.
    let exportName = objcName
      .replacingOccurrences(of: #"\([^)]*\)\s*\w+"#, with: "", options: .regularExpression) // `(type)name`
      .replacingOccurrences(of: " ", with: "")
      .replacingOccurrences(of: ":", with: "_")
    
    return """
    @objc static nonisolated func __rct_export__\(raw: exportName)() -> UnsafeRawPointer {
      ReactBridgeUtils.methodInfo(\(raw: jsName), objcName: "\(raw: objcName)", isSync: \(raw: isSync))
    }
    """
  }
  
  /// A selector from an explicit `@objc(name:other:)` attribute completed with the parameter types and names,
  /// or `nil` if the function has no explicit selector.
  /// Swift reports a mismatch between the selector and the parameters by itself.
  private static func explicitObjcSelector(funcDecl: FunctionDeclSyntax, parameterList: FunctionParameterListSyntax) throws -> String? {
    guard let names = funcDecl.attributes.objcAttribute?.objcSelectorNames else {
      return nil
    }
    
    if parameterList.isEmpty {
      return names.first ?? funcDecl.name.plainName
    }
    
    return try zip(names, parameterList).map { name, param in
      let objcType = try param.type.objcType().text(root: true)
      let paramName = (param.secondName ?? param.firstName).plainName
      return "\(name):(\(objcType))\(paramName)"
    }
    .joined(separator: " ")
  }
  
  private static func objcSelector(funcDecl: FunctionDeclSyntax) throws -> String {
    let parameterList = funcDecl.signature.parameterClause.parameters
    
    if let selector = try explicitObjcSelector(funcDecl: funcDecl, parameterList: parameterList) {
      return selector
    }
    
    var selector = funcDecl.name.plainName
    
    for param in parameterList {
      let objcType = try param.type.objcType().text(root: true)
      let firstName = param.firstName.plainName
      let secondName = param.secondName?.plainName ?? firstName
      
      if param == parameterList.first {
        if firstName != "_" {
          // The selector part comes from the argument label, not from the parameter name.
          let prefix = firstName.startsWithPreposition ? "" : "With"
          selector += "\(prefix)\(firstName.uppercasedFirst):(\(objcType))\(secondName)"
          continue
        }
      }
      else {
        selector += " " // Next param
      }
      
      selector += "\(firstName != "_" ? firstName : ""):(\(objcType))\(secondName)"
    }
    
    return selector
  }

  /// The first `static`, `class`, `async` or `throws` keyword of the function, if any.
  private static func unsupportedModifier(of funcDecl: FunctionDeclSyntax) -> (node: Syntax, name: String)? {
    if let modifier = funcDecl.modifiers.first(where: { $0.name.tokenKind == .keyword(.static) || $0.name.tokenKind == .keyword(.class) }) {
      return (Syntax(modifier), modifier.name.text)
    }
    if let async = funcDecl.signature.effectSpecifiers?.asyncSpecifier {
      return (Syntax(async), async.text)
    }
    if let throwsClause = funcDecl.signature.effectSpecifiers?.throwsClause {
      return (Syntax(throwsClause), throwsClause.throwsSpecifier.text)
    }
    return nil
  }

  /// Generates the `__rct_export__` function that describes the method to React Native.
  public static func expansion(
    of node: AttributeSyntax,
    providingPeersOf declaration: some DeclSyntaxProtocol,
    in context: some MacroExpansionContext)
  throws -> [DeclSyntax]
  {
    do {
      // Error: func
      guard let funcDecl = declaration.as(FunctionDeclSyntax.self) else {
        throw Diagnostic(node: declaration, message: ErrorMessage.funcOnly(macroName: "\(self)"))
      }
      
      // Error: @ReactModule or @ReactView
      guard context.isInside(attributes: ["ReactModule", "ReactView"]) else {
        throw Diagnostic(node: node, message: ErrorMessage.moduleOnly(macroName: "\(self)"))
      }
      
      // Error: nil argument
      try node.validateNoNilArguments()
      
      // Error: @objc
      guard funcDecl.attributes.isObjc else {
        let funcName = "\(funcDecl.name.trimmed)"
        throw Diagnostic(node: funcDecl, message: ErrorMessage.objcOnly(name: funcName))
      }
      
      // Error: static, class, async, throws (React Native calls instance methods with a fixed signature)
      if let (node, modifier) = unsupportedModifier(of: funcDecl) {
        throw Diagnostic(node: node, message: ErrorMessage.unsupportedFunc(name: "\(funcDecl.name.trimmed)", modifier: modifier))
      }
    
      let objcName = try objcSelector(funcDecl: funcDecl)
      let funcName = funcDecl.name.plainName
      
      let arguments = node.arguments()
      
      let jsName = arguments["jsName"]?.stringValue ?? "\"\(funcName)\""
      let isSync = arguments["isSync"]?.boolValue == true
      
      // Return type: `Void` and `()` mean no return value
      if let returnType = funcDecl.signature.returnClause?.type, returnType.isVoid == false {
        if isSync == false {
          // Warning: isSync
          let diagnostic = Diagnostic(node: node, message: ErrorMessage.nonSync)
          context.diagnose(diagnostic)
        }
        
        let objcType = try returnType.objcType()
        guard objcType.isObject else {
          throw Diagnostic(node: returnType, message: ErrorMessage.mustBeClass)
        }
      }
      
      return [
        reactExport(jsName: jsName, objcName: objcName, isSync: isSync)
      ]
    }
    catch let diagnostic as Diagnostic {
      context.diagnose(diagnostic)
    }
    return []
  }
}
