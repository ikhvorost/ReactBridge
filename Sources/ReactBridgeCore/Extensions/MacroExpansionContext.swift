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
