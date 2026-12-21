#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Helpers used by the code that the `ReactBridge` macros generate.
@interface ReactBridgeUtils: NSObject

/// Creates an `RCTMethodInfo` structure that describes an exported method.
///
/// The structure and its strings are allocated once and never freed, because React Native keeps the pointer for the lifetime of the app.
///
/// @param jsName The method name in JavaScript.
/// @param objcName The Objective-C selector of the method with parameter types and names.
/// @param isSync Whether JavaScript calls the method synchronously.
/// @return A pointer to the `RCTMethodInfo` structure.
+ (const void *)methodInfo:(NSString *)jsName objcName:(NSString *)objcName isSync:(BOOL)isSync;

@end

NS_ASSUME_NONNULL_END
