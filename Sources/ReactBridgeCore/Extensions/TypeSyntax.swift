//
//  TypeSyntax.swift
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

import SwiftSyntax
import SwiftDiagnostics


extension TypeSyntax {
  
  /// `Void` or `()`
  var isVoid: Bool {
    if let identifier = self.as(IdentifierTypeSyntax.self) {
      return identifier.name.text == "Void" && identifier.genericArgumentClause == nil
    }
    if let tuple = self.as(TupleTypeSyntax.self) {
      return tuple.elements.isEmpty
    }
    return false
  }
  
  /// Modules that can qualify a supported type: `Foundation.Date`, `Swift.String`, ...
  private static let knownModules: Set<String> = ["Swift", "Foundation", "CoreGraphics", "UIKit", "AppKit", "React"]
  
  private static func objcType(name: TokenSyntax, genericArgumentClause: GenericArgumentClauseSyntax?, typeName: String) throws -> ObjcType {
    let swiftType = "\(name.trimmed)"
    
    // Generic
    if let generic = genericArgumentClause {
      switch (swiftType, generic.arguments.first?.argument, generic.arguments.last?.argument) {
        case ("Array", .type(let type)?, _):
          return .array(try type.objcType())
          
        case ("Dictionary", .type(let keyType)?, .type(let valueType)?):
          return .dictionary(try keyType.objcType(), try valueType.objcType())
          
        case ("Set", .type(let type)?, _):
          return .set(try type.objcType())
          
        case ("Optional", .type(let type)?, _):
          return .optional(try type.objcType())
          
        default:
          throw Diagnostic(node: name, message: ErrorMessage.unsupportedType(typeName: typeName))
      }
    }
    // Regular
    guard let objcType = ObjcType(swiftType: swiftType) else {
      throw Diagnostic(node: name, message: ErrorMessage.unsupportedType(typeName: typeName))
    }
    return objcType
  }
  
  func objcType() throws -> ObjcType {
    if let attributed = self.as(AttributedTypeSyntax.self) {
      return try attributed.baseType.objcType()
    }
    else if let identifier = self.as(IdentifierTypeSyntax.self) {
      return try Self.objcType(name: identifier.name, genericArgumentClause: identifier.genericArgumentClause, typeName: "\(identifier.name.trimmed)")
    }
    // Qualified with a known module, e.g. `Foundation.Date`
    else if let member = self.as(MemberTypeSyntax.self),
            let module = member.baseType.as(IdentifierTypeSyntax.self),
            Self.knownModules.contains(module.name.text) {
      return try Self.objcType(name: member.name, genericArgumentClause: member.genericArgumentClause, typeName: "\(member.trimmed)")
    }
    // Implicitly unwrapped optional, e.g. `String!`
    else if let optional = self.as(ImplicitlyUnwrappedOptionalTypeSyntax.self) {
      let type = try optional.wrappedType.objcType()
      return .optional(type)
    }
    // Optional
    else if let optional = self.as(OptionalTypeSyntax.self) {
      let type = try optional.wrappedType.objcType()
      return .optional(type)
    }
    // Array
    else if let array = self.as(ArrayTypeSyntax.self) {
      let type = try array.element.objcType()
      return .array(type)
    }
    // Dictionary
    else if let dictionary = self.as(DictionaryTypeSyntax.self) {
      let keyType = try dictionary.key.objcType()
      let valueType = try dictionary.value.objcType()
      return .dictionary(keyType, valueType)
    }
    
    throw Diagnostic(node: self, message: ErrorMessage.unsupportedType(typeName: "\(trimmed)"))
  }
}
