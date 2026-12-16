import SwiftSyntax


extension InheritanceClauseSyntax {
  
  /// Names of the inherited classes and protocols without module qualifiers, e.g. `["NSObject", "RCTBridgeModule"]`.
  var typeNames: [String] {
    inheritedTypes.compactMap { inherited in
      let type = inherited.type.trimmed
      if let identifier = type.as(IdentifierTypeSyntax.self) {
        return identifier.name.text
      }
      if let member = type.as(MemberTypeSyntax.self) {
        return member.name.text
      }
      return nil
    }
  }
}
