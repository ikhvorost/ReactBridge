import Foundation
import React
import ReactBridge
import UIKit

/// Receives every supported type and returns what it got, as values the tests can compare.
@ReactModule(jsName: "TypesModule")
final class TypesModule: NSObject, RCTBridgeModule {

  @ReactMethod(isSync: true)
  @objc func numbers(a: Int8, b: Int16, c: Int32, d: Int64, e: UInt, f: UInt8, g: UInt16, h: UInt32, i: UInt64, j: Float, k: Float32, l: Float64, m: TimeInterval, n: CGFloat) -> Any {
    let integers: [Double] = [Double(a), Double(b), Double(c), Double(d), Double(e), Double(f), Double(g), Double(h), Double(i)]
    return integers + [Double(j), Double(k), l, m, Double(n)]
  }

  @ReactMethod(isSync: true)
  @objc func structures(size: CGSize, rect: CGRect, transform: CGAffineTransform, insets: UIEdgeInsets) -> Any {
    let geometry: [CGFloat] = [size.width, size.height, rect.minX, rect.minY, rect.width, rect.height]
    let matrix: [CGFloat] = [transform.a, transform.d, transform.tx, insets.top, insets.left, insets.bottom, insets.right]
    return geometry + matrix
  }

  @ReactMethod(isSync: true)
  @objc func color(color: UIColor) -> Any {
    color.rgba
  }

  @ReactMethod(isSync: true)
  @objc func values(data: Data, locale: Locale, timeZone: TimeZone, indexSet: IndexSet, request: URLRequest) -> Any {
    [data.base64EncodedString(), locale.identifier, "\(timeZone.secondsFromGMT())", indexSet.map(String.init).joined(separator: ","), request.url?.absoluteString ?? ""]
  }

  @ReactMethod(isSync: true)
  @objc func collections(set: Set<String>, array: NSArray, dictionary: NSDictionary, nsSet: NSSet) -> Any {
    [set.sorted().joined(separator: ","), "\(array.count)", "\(dictionary.count)", "\(nsSet.count)"]
  }

  @ReactMethod(isSync: true)
  @objc func objects(any: Any, object: AnyObject, hashable: AnyHashable, nsObject: NSObject) -> Any {
    ["\(any)", "\(object)", "\(hashable)", "\(nsObject)"]
  }

  /// Types qualified with a module, and an implicitly unwrapped optional.
  @ReactMethod(isSync: true)
  @objc func qualified(date: Foundation.Date, text: Swift.String, implicit: String!, urls: Swift.Array<Foundation.URL>) -> Any {
    ["\(date.timeIntervalSince1970)", text, implicit ?? "", urls.map(\.absoluteString).joined(separator: ",")]
  }

  /// A method can return any class type.
  @ReactMethod(isSync: true)
  @objc func dictionary() -> NSDictionary {
    ["key": "value"]
  }
}
