//
//  ErrorMessage.swift
//
//  Created by Iurii Khvorost <iurii.khvorost@gmail.com> on 2023/08/10.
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

import SwiftDiagnostics
import SwiftSyntax


extension SwiftDiagnostics.Diagnostic: Swift.Error {}

enum ErrorMessage: DiagnosticMessage {
  // Errors
  case funcOnly(macroName: String)
  case classOnly(macroName: String)
  case varOnly(macroName: String)
  case varNoType(name: String)
  case objcOnly(name: String)
  /// `orExisting` is a kind of an existing class that can be inherited instead, e.g. "module".
  case mustInherit(className: String, superclassName: String, orExisting: String? = nil)
  case mustConform(className: String, protocolName: String)
  case mustBeClass
  case unsupportedType(typeName: String)
  case duplicateMethodName(name: String)
  case moduleOnly(macroName: String)
  case viewOnly(macroName: String)
  case nilArgument(name: String)
  case genericClass(macroName: String)
  /// `modifier` is `static`, `class`, `async`, `throws` or `rethrows`.
  case unsupportedFunc(name: String, modifier: String)
  
  // Warnings
  case nonSync
  
  var severity: DiagnosticSeverity {
    switch self {
      case .funcOnly, 
          .classOnly,
          .varOnly,
          .varNoType,
          .objcOnly,
          .unsupportedType,
          .duplicateMethodName,
          .moduleOnly,
          .viewOnly,
          .nilArgument,
          .genericClass,
          .unsupportedFunc,
          .mustInherit,
          .mustConform,
          .mustBeClass:
        return .error
      case .nonSync:
        return .warning
    }
  }
  
  var message: String {
    let message = switch self {
      // Errors
      case .funcOnly(let macroName):
        "@\(macroName) can only be applied to a func"
      case .classOnly(let macroName):
        "@\(macroName) can only be applied to a class"
      case .varOnly(let macroName):
        "@\(macroName) can only be applied to a single variable"
      case .varNoType(let name):
        "'\(name)' has not been given an explicit type"
      case .objcOnly(let name):
        "'\(name)' must be marked with '@objc'"
      case .mustInherit(let className, let superclassName, let orExisting):
        "'\(className)' must inherit '\(superclassName)'" + (orExisting.map { " or an existing \($0)" } ?? "")
      case .mustConform(let className, let protocolName):
        "'\(className)' must conform '\(protocolName)'"
      case .mustBeClass:
        "Return type must be any class type or 'Any'"
      case .unsupportedType(let typeName):
        "'\(typeName)' type is not supported"
      case .moduleOnly(let macroName):
        "@\(macroName) can only be used in a class marked with @ReactModule or @ReactView"
      case .genericClass(let macroName):
        "@\(macroName) can't be applied to a generic class"
      case .unsupportedFunc(let name, let modifier):
        "'\(name)' can't be exported: '\(modifier)' functions are not supported"
      case .nilArgument(let name):
        "'\(name)' can't be nil, omit the argument to use the default value"
      case .viewOnly(let macroName):
        "@\(macroName) can only be used in a class marked with @ReactView"
      case .duplicateMethodName(let name):
        "Method name \(name) is used more than once, specify a unique method name or jsName"
        
      // Warnings
      case .nonSync:
        "Functions with a defined return type should be synchronous"
    }
    return "ReactBridge: \(message)"
  }
  
  var diagnosticID: MessageID {
    MessageID(domain: "ReactBridge", id: message)
  }
}
