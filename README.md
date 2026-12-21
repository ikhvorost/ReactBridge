# ReactBridge

[![Swift 6.4, 6.3](https://img.shields.io/badge/Swift-6.4%20|%206.3-f48041.svg?style=flat&logo=swift)](https://developer.apple.com/swift)
![Platforms: iOS, macOS, tvOS, visionOS, watchOS](https://img.shields.io/badge/Platforms-iOS%20|%20macOS%20|%20tvOS%20|%20visionOS%20|%20watchOS%20-blue.svg?style=flat&logo=apple)
[![Swift Package Manager: compatible](https://img.shields.io/badge/Swift%20Package%20Manager-compatible-4BC51D.svg?style=flat&logo=apple)](https://swift.org/package-manager/)
[![React Native: 0.60](https://img.shields.io/badge/React%20Native-0.60-61dafb.svg?style=flat&logo=react)](https://reactnative.dev/)
[![Build](https://github.com/ikhvorost/ReactBridge/actions/workflows/swift.yml/badge.svg)](https://github.com/ikhvorost/ReactBridge/actions/workflows/swift.yml)
[![codecov](https://codecov.io/gh/ikhvorost/ReactBridge/graph/badge.svg?token=0MNGNA5W90)](https://codecov.io/gh/ikhvorost/ReactBridge)
[![Swift Doc Coverage](https://img.shields.io/badge/Swift%20Doc%20Coverage-100%25-f39f37?logo=google-docs&logoColor=white)](https://github.com/ikhvorost/swift-doc-coverage)

`ReactBridge` provides Swift macros for React Native to expose Native Modules and UI Components to JavaScript.

Without it, a Swift native module needs a separate Objective-C file that repeats every declaration:

``` objc
@interface RCT_EXTERN_MODULE(Calendar, NSObject)
RCT_EXTERN_METHOD(createEvent:(NSString *)title location:(NSString *)location)
@end
```

With `ReactBridge` you annotate the Swift code itself and the macros generate the registration:

``` swift
import React
import ReactBridge

@ReactModule(jsName: "Calendar")
class CalendarModule: NSObject, RCTBridgeModule {

  @ReactMethod
  @objc func createEvent(title: String, location: String) {
    print("Create event '\(title)' at '\(location)'")
  }
}
```

``` js
import { NativeModules } from 'react-native';

NativeModules.Calendar.createEvent('Wedding', 'Las Vegas');
```

- [Requirements](#requirements)
- [Installation](#installation)
  - [XCode](#xcode)
  - [Swift Package](#swift-package)
- [Getting Started](#getting-started)
  - [Native Module](#native-module)
  - [Native UI Component](#native-ui-component)
  - [TypeScript](#typescript)
- [Documentation](#documentation)
  - [`@ReactModule`](#reactmodule)
  - [`@ReactMethod`](#reactmethod)
  - [`@ReactView`](#reactview)
  - [`@ReactProperty`](#reactproperty)
  - [Supported types](#supported-types)
  - [Compile-time diagnostics](#compile-time-diagnostics)
  - [How it works](#how-it-works)
- [Troubleshooting](#troubleshooting)
- [Licensing](#licensing)

## Requirements

- Xcode 26.4 or later.
- Swift 6.3 or later.
- React Native 0.60 or later. The package builds on the `RCTBridgeModule` / `RCTViewManager` bridge API, so with the New Architecture it depends on React Native's interoperability layer.
- Minimum deployment targets: iOS 13, macOS 10.15, tvOS 13, visionOS 1, watchOS 6. React Native itself only supports a subset of these platforms.

## Installation

### XCode

1. Select `File > Add Package Dependencies...`. (Note: The menu options may vary depending on the version of Xcode being used.)
2. Enter the URL for the package repository: `https://github.com/ikhvorost/ReactBridge.git`
3. Enter a specific version or a range of versions for `Dependency Rule` and a needed target for `Add to Project`.
4. Import the package in your source files: 
```
import React
import ReactBridge
...
```

### Swift Package

For a swift package you can add `ReactBridge` directly to your dependencies in your `Package.swift` file:

```swift
let package = Package(
    ...
    dependencies: [
        .package(url: "https://github.com/ikhvorost/ReactBridge.git", from: "1.6.2")
    ],
    targets: [
        .target(name: "YourPackage",
            dependencies: [
                .product(name: "ReactBridge", package: "ReactBridge")
            ]
        ),
        ...
    ...
)
```

## Getting Started

### Native Module

Attach `@ReactModule` macro to your class definition and it exports and registers the native module class with React Native and that will allow you to access its code from JavaScript:

``` swift
import React
import ReactBridge

@ReactModule
class CalendarModule: NSObject, RCTBridgeModule {
}
```

> **Note**
> `ReactBridge` requires to import `React` library.
> Swift class must be inherited from `NSObject` and must conform to `RCTBridgeModule` protocol.

The `@ReactModule` macro also takes optional `jsName` argument that specifies the name that will be accessible as in your JavaScript code:

``` swift
@ReactModule(jsName: "Calendar")
class CalendarModule: NSObject, RCTBridgeModule {
}
```

> **Note**
> If you do not specify a name, the JavaScript module name will match the Swift class name.

Now the native module can then be accessed in JavaScript like this:

``` js
import { NativeModules } from 'react-native';
const { Calendar } = NativeModules;
```

**Methods**

React Native will not expose any methods in a native module to JavaScript unless explicitly told to. This can be done using the `@ReactMethod` macro:

``` swift
@ReactModule(jsName: "Calendar")
class CalendarModule: NSObject, RCTBridgeModule {
  
  @ReactMethod
  @objc func createEvent(title: String, location: String) {
    print("Create event '\(title)' at '\(location)'")
  }
}
```

> **Note**
> The exported method must be marked with `@objc` attribute.

Now that you have the native module available, you can invoke your native method `createEvent()`:

``` js
Calendar.createEvent('Wedding', 'Las Vegas');
```

**Callbacks**

Methods marked with `@ReactMethod` macro are asynchronous by default but if it's needed to pass data from Swift to JavaScript you can use the callback parameter with `RCTResponseSenderBlock` type:

``` swift
@ReactMethod
@objc func createEvent(title: String, location: String, callback: RCTResponseSenderBlock) {
  print("Create event '\(title)' at '\(location)'")
  let eventId = 10
  callback([eventId])
}
```

> **Note**
> If the callback is called after the method returns (for example from an asynchronous task), mark the parameter as `@escaping`: `callback: @escaping RCTResponseSenderBlock`. The same applies to `resolve` and `reject` below.

This method could then be accessed in JavaScript using the following:

``` js
Calendar.createEvent('Wedding', 'Las Vegas', eventId => {
  console.log(`Created a new event with id ${eventId}`);
});
```

**Promises**

Native modules can also fulfill promises, which can simplify your JavaScript, especially when using async/await syntax:

``` swift
@ReactMethod
@objc func createEvent(title: String, location: String, resolve: RCTPromiseResolveBlock, reject: RCTPromiseRejectBlock) {
  do {
    let eventId = try makeEvent(title: title, location: location)
    resolve(eventId)
  }
  catch {
    let error = error as NSError
    reject("\(error.code)", error.localizedDescription, error)
  }
}
```

The JavaScript counterpart of this method returns a promise:

``` js
Calendar.createEvent('Wedding', 'Las Vegas')
  .then(eventId => {
    console.log(`Created a new event with id ${eventId}`);
  })
  .catch(error => {
    console.error(`Error: ${error}`);
  });
```

**Synchronous methods**

Set `isSync: true` to call a method synchronously from JavaScript on the JavaScript thread. The method returns its value directly instead of using a callback or a promise:

``` swift
@ReactMethod(isSync: true)
@objc func defaultLocation() -> String {
  "Las Vegas"
}
```

``` js
const location = Calendar.defaultLocation();
```

> **Note**
> The return type must be a class type or `Any`. A method with a return type that is not marked `isSync: true` produces a compiler warning.

**Method names and overloads**

By default the JavaScript method name matches the Swift method name. Use the `jsName` argument to change it, for example to give overloaded methods unique JavaScript names:

``` swift
@ReactMethod(jsName: "createEventAt")
@objc func createEvent(title: String, location: String) {}

@ReactMethod(jsName: "createEventOn")
@objc func createEvent(title: String, date: Date) {}
```

Overloads are allowed when their Objective-C selectors differ. To set the selector yourself, use an explicit `@objc(name:)` attribute. The macro builds the exported selector from it:

``` swift
@ReactMethod
@objc(createEvent:at:)
func createEvent(_ title: String, location: String) {}
```

> **Note**
> Two methods in a class can't be exported under the same JavaScript name.

**Queues**

By default a module is initialized on a global queue and its methods are called on a global queue. If the module touches UIKit or has to be ready before any JavaScript runs, use the `requiresMainQueueSetup` and `methodQueue` arguments:

``` swift
@ReactModule(requiresMainQueueSetup: true, methodQueue: .main)
class CalendarModule: NSObject, RCTBridgeModule {
}
```

> **Note**
> `@ReactView` always sets `requiresMainQueueSetup` to `true` and `methodQueue` to `.main`.

**Access control**

The generated `moduleName()`, `requiresMainQueueSetup()` and `methodQueue` members get the same access level as the class (`public`, `open` or `package`), so a module declared in a Swift package works without extra changes:

``` swift
@ReactModule
public class CalendarModule: NSObject, RCTBridgeModule {
}
```

**Inheritance**

It's possible to inherit another native module (which implements `RCTBridgeModule` protocol) and override existing or append additional functionality. For instance, to signal events to JavaScript you can subclass `RCTEventEmitter`:

``` swift
@ReactModule
class EventEmitter: RCTEventEmitter {
  
  nonisolated(unsafe) static private(set) var shared: EventEmitter?
  
  override init() {
    super.init()
    Self.shared = self
  }
  
  override func supportedEvents() -> [String]! {
    ["EventReminder"]
  }
  
  func sendReminderEvent(title: String) {
    sendEvent(withName: "EventReminder", body: ["title" : title])
  }
}

...

EventEmitter.shared?.sendReminderEvent(title: "Dinner Party")
```

Then in JavaScript you can create `NativeEventEmitter` with your module and subscribe to a particular event:

``` js
const { EventEmitter } = NativeModules;

this.eventEmitter = new NativeEventEmitter(EventEmitter);
this.emitterSubscription = this.eventEmitter.addListener('EventReminder', event => {
  console.log(event); // Prints: { title: 'Dinner Party' }
});
```

For more details about Native Modules, see: https://reactnative.dev/docs/native-modules-ios.

### Native UI Component

To expose a native view you should attach `@ReactView` macro to a subclass of `RCTViewManager` that is also typically the delegate for the view, sending events back to JavaScript via the bridge.

``` swift
import React
import ReactBridge
import MapKit
import UIKit

@ReactView
class MapView: RCTViewManager {

  override func view() -> UIView! {
    MKMapView()
  }
}
```

> **Note**
> The Native UI Component examples use `UIKit` and `MapKit`, so they apply to iOS and tvOS. 

The JavaScript component name comes from the class name (`MapView`). Use the `jsName` argument of `@ReactView` to set another name:

``` swift
@ReactView(jsName: "NativeMap")
class MapView: RCTViewManager {

  override func view() -> UIView! {
    MKMapView()
  }
}
```

``` js
const NativeMap = requireNativeComponent('NativeMap');
```

Then you need a little bit of JavaScript to make this a usable React component:

``` js
import {requireNativeComponent} from 'react-native';

const MapView = requireNativeComponent('MapView');

... 
render() {
  return <MapView style={{flex: 1}} />;
}
```

**Properties**

To bridge over some native properties of a native view we can declare properties with the same name on our view manager class and mark them with `@ReactProperty` macro. Let's say we want to be able to disable zooming:

``` swift
@ReactView
class MapView: RCTViewManager {

  @ReactProperty
  var zoomEnabled: Bool?

  override func view() -> UIView! {
    MKMapView()
  }
}
```

> **Note**
> The target properties of a view must be visible for Objective-C.

Now to actually disable zooming, we set the property in JavaScript:

``` js
<MapView style={{flex: 1}} zoomEnabled={false} />
```

By default a property is set on the view by its own name. Use the `keyPath` argument to set a value at another key path of the view:

``` swift
@ReactProperty(keyPath: "layer.cornerRadius")
var cornerRadius: CGFloat?
```

For more complex properties you can pass `json` from JavaScript directly to native properties of your view (if they are implemented) or use `isCustom` argument to inform React Native that a custom setter is implemented on your view manager:

``` swift
@ReactView
class MapView: RCTViewManager {

  @ReactProperty
  var zoomEnabled: Bool?
  
  @ReactProperty(isCustom: true)
  var region: [String : Double]?
  
  @objc 
  func set_region(_ json: [String : Double]?, forView: MKMapView?, withDefaultView: MKMapView?) {
    guard let latitude = json?["latitude"],
          let latitudeDelta = json?["latitudeDelta"],
          let longitude = json?["longitude"],
          let longitudeDelta = json?["longitudeDelta"]
    else {
      return
    }
    
    let region = MKCoordinateRegion(
      center: CLLocationCoordinate2D(latitude: latitude, longitude: longitude), 
      span: MKCoordinateSpan(latitudeDelta: latitudeDelta, longitudeDelta: longitudeDelta)
    )
    forView?.setRegion(region, animated: true)
  }
  
  override func view() -> UIView! {
    MKMapView()
  }
}
```

> **Note**
> The custom setter must have the following signature: `@objc func set_Name(_ value: Type, forView: ViewType?, withDefaultView: ViewType?)`

JavaScript code with `region` property:

``` js
<MapView
  style={{flex: 1}}
  zoomEnabled={false}
  region={{
    latitude: 37.48,
    longitude: -122.1,
    latitudeDelta: 0.1,
    longitudeDelta: 0.1,
  }}
/>
```

**Events**

To deal with events from the user like changing the visible region we can map input event handlers from JavaScript to native view properties with `RCTBubblingEventBlock` type.

Let's add new `onRegionChange` property to a subclass of MKMapView:

``` swift
class NativeMapView: MKMapView {
  @objc var onRegionChange: RCTBubblingEventBlock?
}

@ReactView
class MapView: RCTViewManager {
  
  @ReactProperty
  var onRegionChange: RCTBubblingEventBlock?
  
  override func view() -> UIView! {
    let mapView = NativeMapView()
    mapView.delegate = self
    return mapView
  }
}

extension MapView: MKMapViewDelegate {
  
  func mapView(_ mapView: MKMapView, regionDidChangeAnimated animated: Bool) {
    guard let mapView = mapView as? NativeMapView else {
      return
    }
    
    let region = mapView.region
    mapView.onRegionChange?([
      "latitude": region.center.latitude,
      "longitude": region.center.longitude,
      "latitudeDelta": region.span.latitudeDelta,
      "longitudeDelta": region.span.longitudeDelta,
    ])
  }
}
```

> **Note**
> All properties with `RCTBubblingEventBlock` must be prefixed with `on` and marked with `@objc`.

Calling the `onRegionChange` event handler property results in calling the same callback property in JavaScript:

``` js
function App(): React.JSX.Element {
  const onRegionChange = (event: NativeSyntheticEvent<Region>) => {
    const region = event.nativeEvent;
    console.log(region.latitude);
  };

  return (
    <MapView
      style={{flex: 1}}
      onRegionChange={onRegionChange}
    />
  );
}
```



For more details about Native UI Components, see: https://reactnative.dev/docs/native-components-ios.

### TypeScript

React Native does not generate types for native code, so declare them yourself:

``` ts
import {NativeModules, requireNativeComponent, ViewProps} from 'react-native';

interface CalendarModule {
  createEvent(title: string, location: string): Promise<number>;
  defaultLocation(): string;
}
export const Calendar = NativeModules.Calendar as CalendarModule;

interface MapViewProps extends ViewProps {
  zoomEnabled?: boolean;
}
export const MapView = requireNativeComponent<MapViewProps>('MapView');
```

## Documentation

### `@ReactModule`

The macro exports and registers a class as a native module for React Native.

``` swift
@ReactModule(jsName: String? = nil, requiresMainQueueSetup: Bool = false, methodQueue: DispatchQueue? = nil)
```

**Parameters**

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `jsName` | `String?` | `nil` | JavaScript module name. If omitted, it matches the class name. |
| `requiresMainQueueSetup` | `Bool` | `false` | Whether the module must be initialized on the main queue, before any JavaScript code executes. If `false`, the class initializer is called on a global queue. |
| `methodQueue` | `DispatchQueue?` | `nil` | The queue used to call all exported methods. If omitted, exported methods are called on a global queue. |

### `@ReactMethod`

The macro exposes a method of a native module to JavaScript.

``` swift
@ReactMethod(jsName: String? = nil, isSync: Bool = false)
```

**Parameters**

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `jsName` | `String?` | `nil` | JavaScript method name. If omitted, it matches the method name. |
| `isSync` | `Bool` | `false` | If `true`, JavaScript calls the method synchronously on the JavaScript thread. Otherwise the call is asynchronous. |

### `@ReactView`

The macro exports and registers a class as a native UI component for React Native.

``` swift
@ReactView(jsName: String? = nil)
```

**Parameters**

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `jsName` | `String?` | `nil` | JavaScript UI component name. If omitted, it matches the class name. |

### `@ReactProperty`

The macro exports a property of a native view to JavaScript.

``` swift
@ReactProperty(keyPath: String? = nil, isCustom: Bool = false)
```

**Parameters**

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `keyPath` | `String?` | `nil` | Key path in the view where the value is set. If omitted, it matches the property name. |
| `isCustom` | `Bool` | `false` | If `true`, the value is handled by a custom setter on the view manager: `@objc func set_Name(_ value: Type, forView: ViewType?, withDefaultView: ViewType?)`. `keyPath` is ignored in this case. |

### Supported types

Parameters of `@ReactMethod` functions, return types and `@ReactProperty` types are converted by React Native's own converters. The macros accept the following Swift types, optionally wrapped in `Optional` (`T?`, `T!`):

| Category | Swift types |
| --- | --- |
| Strings and values | `String`, `Date`, `Data`, `URL`, `URLRequest`, `IndexSet`, `Locale`, `TimeZone`, `NSNumber` |
| Numbers | `Bool`, `Int`, `Int8`...`Int64`, `UInt`, `UInt8`...`UInt64`, `Float`, `Float32`, `Double`, `Float64`, `TimeInterval`, `CGFloat` |
| Structures | `CGPoint`, `CGSize`, `CGRect`, `CGAffineTransform`, `UIEdgeInsets`, `CGColor` |
| Colors | `UIColor`, `NSColor` |
| Collections | `[T]` / `Array<T>`, `[K: V]` / `Dictionary<K, V>`, `Set<T>`, `NSArray`, `NSDictionary`, `NSSet` |
| Any object | `Any`, `AnyObject`, `AnyHashable`, `NSObject` |
| Blocks | `RCTResponseSenderBlock`, `RCTResponseErrorBlock`, `RCTPromiseResolveBlock`, `RCTPromiseRejectBlock`, `RCTDirectEventBlock`, `RCTBubblingEventBlock`, `RCTCapturingEventBlock` |

Types can be qualified with one of these modules: `Swift`, `Foundation`, `CoreGraphics`, `UIKit`, `AppKit`, `React` (for example `Foundation.Date`). Mutable collections such as `NSMutableArray` are not supported because React Native has no converters for them. Any other type produces the `type is not supported` error. A return type of a method must be a class type or `Any`, so numbers and structures can't be returned.

### Compile-time diagnostics

The macros check the declaration they are attached to and report these problems in Xcode. Every message starts with `ReactBridge: `.

| Message | Cause |
| --- | --- |
| `can only be applied to a class` | `@ReactModule` or `@ReactView` is attached to something other than a class. |
| `can't be applied to a generic class` | `@ReactModule` or `@ReactView` is attached to a generic class. |
| `must inherit 'NSObject' or an existing module` | A `@ReactModule` class has no superclass. |
| `must conform 'RCTBridgeModule'` | A `@ReactModule` class inherits `NSObject` but doesn't conform to `RCTBridgeModule`. |
| `must inherit 'RCTViewManager' or an existing view manager` | A `@ReactView` class has no superclass or inherits only `NSObject`. |
| `can only be applied to a func` | `@ReactMethod` is attached to something other than a function. |
| `must be marked with '@objc'` | A `@ReactMethod` function has no `@objc` attribute. |
| `functions are not supported` | A `@ReactMethod` function is `static`, `class`, `async` or `throws`. |
| `Method name ... is used more than once` | Two `@ReactMethod` functions in a class have the same JavaScript name. Set a unique `jsName`. |
| `Return type must be any class type or 'Any'` | A `@ReactMethod` function returns a number, structure or block. |
| `Functions with a defined return type should be synchronous` | A warning: a `@ReactMethod` function returns a value without `isSync: true`. |
| `can only be applied to a single variable` | `@ReactProperty` is attached to something other than a variable. |
| `has not been given an explicit type` | A `@ReactProperty` variable has no type annotation. |
| `type is not supported` | A parameter, return type or `@ReactProperty` type is not in [Supported types](#supported-types). |
| `can only be used in a class marked with @ReactView` | `@ReactProperty` is used outside a `@ReactView` class. |
| `can only be used in a class marked with @ReactModule or @ReactView` | `@ReactMethod` is used outside of such a class. |
| `can't be nil, omit the argument to use the default value` | A macro argument is explicitly set to `nil`. |

### How it works

The macros generate the members that `RCT_EXPORT_MODULE`, `RCT_EXPORT_METHOD` and `RCT_EXPORT_VIEW_PROPERTY` produce in Objective-C:

- `@ReactModule` and `@ReactView` add a registration of the class with `RCTRegisterModule`, plus `moduleName()`, `requiresMainQueueSetup()` and, if you pass `methodQueue`, a `methodQueue` property. The registration runs from a module initialization function.
- `@ReactMethod` adds an `@objc` `__rct_export__...` function that returns the JavaScript name, the Objective-C selector and the `isSync` flag of the method.
- `@ReactProperty` adds an `@objc` `propConfig_<name>()` function that returns the Objective-C type and the key path of the property.

To see the generated code in Xcode, right-click a macro and choose `Expand Macro`.

## Troubleshooting

- **Xcode asks to trust the macro.** `ReactBridge` is a Swift macro package. Choose `Trust & Enable` in the prompt, or in the Issue navigator.
- **A build on CI fails because the macro isn't trusted.** Pass `-skipMacroValidation` to `xcodebuild`.
- **A method or property isn't visible in JavaScript.** Check the compile-time diagnostics above. The usual causes are a missing `@objc` on a `@ReactMethod` function, or a `@ReactProperty` declared outside a `@ReactView` class.

## Licensing

This project is licensed under the MIT License. See [LICENSE](LICENSE) for more information.

[![Donate](https://www.paypalobjects.com/en_US/i/btn/btn_donate_SM.gif)](https://www.paypal.com/donate/?hosted_button_id=TSPDD3ZAAH24C)
