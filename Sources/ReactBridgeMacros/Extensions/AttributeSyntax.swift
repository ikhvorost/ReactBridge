//
//  AttributeSyntax.swift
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


extension AttributeSyntax {
  
  /// The attribute name without a module qualifier: `ReactModule` for both `@ReactModule` and `@ReactBridge.ReactModule`.
  var name: String {
    if let member = attributeName.as(MemberTypeSyntax.self) {
      return member.name.text
    }
    return attributeName.trimmedDescription
  }
  
  /// Labeled arguments of the attribute by name.
  func arguments() -> [String : ExprSyntax] {
    var dict = [String : ExprSyntax]()
    arguments?.as(LabeledExprListSyntax.self)?.forEach {
      if let name = $0.label?.trimmed.text {
        dict[name] = $0.expression.trimmed
      }
    }
    return dict
  }
  
  /// Throws an error if an argument is passed as a literal `nil`, e.g. `@ReactMethod(jsName: nil)`.
  /// Such an argument must be omitted instead.
  func validateNoNilArguments() throws {
    guard let argument = arguments?.as(LabeledExprListSyntax.self)?.first(where: { $0.expression.is(NilLiteralExprSyntax.self) }),
          let label = argument.label
    else {
      return
    }
    throw Diagnostic(node: argument, message: ErrorMessage.nilArgument(name: "\(label.trimmed)"))
  }
  
  /// The names of an explicit Objective-C selector, e.g. `["create", "location"]` for `@objc(create:location:)`.
  /// `nil` if the attribute has no explicit selector.
  var objcSelectorNames: [String]? {
    guard case .objCName(let pieces)? = arguments else {
      return nil
    }
    return pieces.map { "\($0.name?.trimmed.text ?? "")" }
  }
}

extension AttributeListSyntax {
  
  /// The `@objc` attribute with or without an explicit selector: `@objc` or `@objc(name:)`.
  var objcAttribute: AttributeSyntax? {
    for element in self {
      if case .attribute(let attribute) = element, attribute.attributeName.trimmedDescription == "objc" {
        return attribute
      }
    }
    return nil
  }
  
  var isObjc: Bool {
    objcAttribute != nil
  }
}
