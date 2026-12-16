import SwiftSyntax


extension TokenSyntax {
  
  /// The identifier without backticks: `default` -> default. Other tokens (e.g. `_`) are returned as they are.
  var plainName: String {
    identifier?.name ?? trimmed.text
  }
}
