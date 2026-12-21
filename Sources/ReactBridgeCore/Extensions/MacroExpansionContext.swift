//
//  MacroExpansionContext.swift
//
//  Created by Iurii Khvorost <iurii.khvorost@gmail.com> on 2026/12/21.
//  Copyright © 2026 Iurii Khvorost. All rights reserved.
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


extension MacroExpansionContext {
  
  /// Whether the macro is used inside a type marked with one of the attributes, e.g. `["ReactModule", "ReactView"]`.
  ///
  /// An extension is accepted without a check because a macro cannot see the attributes of the extended type.
  func isInside(attributes names: [String]) -> Bool {
    if lexicalContext.first?.is(ExtensionDeclSyntax.self) == true {
      return true
    }
    
    guard let decl = lexicalContext.first?.asProtocol(WithAttributesSyntax.self) else {
      return false
    }
    
    return decl.attributes.contains { element in
      guard case .attribute(let attribute) = element else {
        return false
      }
      return names.contains(attribute.name)
    }
  }
}
