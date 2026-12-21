//
//  ReactView.swift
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


/// The implementation of the `@ReactView` macro.
open class ReactView {
}

extension ReactView: MemberMacro {
  
  /// Generates the view manager registration and the `moduleName()`, `requiresMainQueueSetup()` and `methodQueue` members of the class.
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
      
      // The superclass is the first inherited type. `NSObject` can't be a view manager,
      // other classes can't be checked since they might be subclasses of `RCTViewManager`.
      guard let superclass = classDecl.inheritanceClause?.typeNames.first, superclass != "NSObject" else {
        throw Diagnostic(node: classDecl.name, message: ErrorMessage.mustInherit(className: className, superclassName: "RCTViewManager", orExisting: "view manager"))
      }
      
      ReactModule.diagnoseDuplicateNames(in: classDecl, context: context)
      
      // Error: nil argument
      try node.validateNoNilArguments()
      
      let jsName = node.arguments()["jsName"]?.stringValue ?? "\"\(className)\""
      
      let access = ReactModule.accessModifier(of: classDecl)
      
      return [
        ReactModule.moduleInitializer(name: className),
        ReactModule.moduleName(name: jsName, override: true, access: access),
        ReactModule.requiresMainQueueSetup(value: true, override: true, access: access),
        ReactModule.methodQueue(queue: ".main", override: true, access: access)
      ]
    }
    catch let diagnostic as Diagnostic {
      context.diagnose(diagnostic)
    }
    return []
  }
}
