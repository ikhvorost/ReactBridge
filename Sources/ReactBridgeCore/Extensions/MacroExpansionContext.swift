import SwiftSyntax
import SwiftSyntaxMacros


extension MacroExpansionContext {
  
  /// Whether the macro is used inside a type marked with one of the attributes, e.g. `["ReactModule", "ReactView"]`.
  func isInside(attributes names: [String]) -> Bool {
    guard let decl = lexicalContext.first?.asProtocol(WithAttributesSyntax.self) else {
      return false
    }
    
    return decl.attributes.contains { element in
      guard case .attribute(let attribute) = element else {
        return false
      }
      return names.contains(attribute.attributeName.trimmedDescription)
    }
  }
}
