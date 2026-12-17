---
title: iOS push notifications for Flutter SDK
slug: flutter-sdk-push-ios
category:
  uri: /branches/2/categories/guides/Developers
parent:
  uri: flutter-sdk-push-notifications
content:
  excerpt: Enable push notifications on iOS using the Flutter SDK
---

The Flutter SDK relies on the native iOS SDK to handle push notifications on iOS. This guide provides shortened instructions for iOS within the context of the Flutter SDK and refers to the [push notifications documentation for the iOS SDK](https://documentation.bloomreach.com/engagement/docs/ios-sdk-push-notifications) for details.

> 👍
>
> The SDK provides a push setup self-check feature to help developers successfully set up push notifications. The self-check will try to track the push token, request the {user.mkg} backend to send a silent push to the device, and check if the app is ready to open push notifications.
>
> To enable the setup check, call `ExponeaPlugin().checkPushSetup()` **before** [initializing the SDK](https://documentation.bloomreach.com/engagement/docs/flutter-sdk-setup#initialize-the-sdk).
>
> On iOS, the setup check doesn't run if you initialize the SDK with any of these:
> - `inAppMessagesOfflineEnabled` set to `true`
> - `regenerateDeviceIdOnAnonymize` set to `true`
> - a `customerIdentifier` passed to `configure()`
>
> To run the setup check, initialize the SDK without these settings during development. Call `identifyCustomer()` after `configure()` instead of passing `customerIdentifier`.

> ❗️Important
>
> SDK versions 2.3.0 and higher use event-based token tracking to support multiple mobile applications per project. Learn more about [Push notifications for Flutter SDK](https://documentation.bloomreach.com/engagement/docs/flutter-sdk-push-notifications#token-tracking-via-notification_state-event) (Token tracking via notification_state event).

> ❗️
>
> The behaviour of push notification delivery and click tracking may be affected by the tracking consent feature, which, if enabled, requires explicit consent for tracking. Refer to the [Tracking consent for Flutter SDK](https://documentation.bloomreach.com/engagement/docs/flutter-sdk-tracking-consent) for details.

## Prerequisites

To be able to send push notifications to iOS devices from {user.mkg}, you must:

- Obtain an Apple Push Notification service (APNs) authentication token signing key
- Add and configure the Apple Push Notification Service integration in the {user.mkg} web app

> 📘
>
> Follow the instructions in [Configure Apple Push Notification Service](https://documentation.bloomreach.com/engagement/docs/ios-sdk-configure-apns) in the native iOS SDK documentation if you haven't set this up yet.

## Integration

This section describes the steps to add the minimum push notification functionality (receive alert notifications) to your app.

### Step 1: Enable push capabilities

Open the Xcode project located in the `ios` folder in your Flutter project.

In Xcode, select your application target, and on the `Signing & Capabilities` tab, add the following capabilities:

- `Push Notifications`
   Required for alert push notifications.
- `Background Modes` (select `Remote notifications`)
   Required for silent push notifications.
- `App Groups` (create a new app group for your app)
   Required for application extensions that handle push notification delivery and rich content.

> ❗️
>
> An Apple developer account with a paid membership is required to add the `Push Notifications` capability.

![](https://raw.githubusercontent.com/exponea/exponea-flutter-sdk/main/Documentation/images/ios-capabilities.png)

### Step 2: Implement application delegate methods

For your application to be able to respond to push notification-related events, its `AppDelegate` must implement several methods (see the [native iOS SDK documentation](https://documentation.bloomreach.com/engagement/docs/ios-sdk-push-notifications#step-3-implement-application-delegate-methods) for details).

The [`ExponeaFlutterAppDelegate`](https://github.com/exponea/exponea-flutter-sdk/blob/main/ios/exponea/Sources/exponea/ExponeaFlutterAppDelegate.swift) class in the Flutter SDK provides default implementations of these methods. We recommend that you extend `ExponeaFlutterAppDelegate` in your `AppDelegate`. 

Open `AppDelegate.swift` and replace the contents with the following:

```swift
import Foundation
import Flutter
import exponea

@main
@objc class AppDelegate: ExponeaFlutterAppDelegate, FlutterImplicitEngineDelegate {

    func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
        GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    }
}
```

> ❗️
>
> When adopting the UIScene lifecycle (Flutter 3.38+), you must:
> 1. Extend `ExponeaFlutterAppDelegate` — push notification delegate setup is automatic unless you override `application(_:didFinishLaunchingWithOptions:)`. If you override it, call `configurePushNotificationDelegate()` at the start of your override, before `super`, so the push notification delegate is configured before launch returns. If you don't extend `ExponeaFlutterAppDelegate`, call `SwiftExponeaPlugin.setUserNotificationCenterDelegate(yourDelegate)` at the start of `application(_:didFinishLaunchingWithOptions:)` instead.
> 2. Add `FlutterImplicitEngineDelegate` conformance to your `AppDelegate` and move `GeneratedPluginRegistrant.register` to `didInitializeImplicitFlutterEngine` — calling `GeneratedPluginRegistrant.register(with: self)` in `application:didFinishLaunchingWithOptions:` doesn't work in UIScene mode.
> 3. Add a `UIApplicationSceneManifest` entry to your `Info.plist` with `UISceneDelegateClassName` set to `FlutterSceneDelegate`.
>
> Refer to Flutter's [UISceneDelegate adoption guide](https://docs.flutter.dev/release/breaking-changes/uiscenedelegate) for full migration instructions, and to the [Flutter SDK version update guide](https://documentation.bloomreach.com/engagement/docs/flutter-sdk-version-update#update-to-version-300-or-higher) for the complete Exponea SDK 3.0.0+ checklist.

If you don't want to or are not able to extend `ExponeaFlutterAppDelegate`, use it as a reference for implementing the required delegate methods yourself.

### Step 3: Configure app group

When you [initialize the SDK](https://documentation.bloomreach.com/engagement/docs/ios-sdk-setup#initialize-the-sdk), you must set the `appGroup` property to the app group you created in [step 1](#step-1-enable-push-capabilities):

```dart
import 'package:exponea/exponea.dart';

final _plugin = ExponeaPlugin();
_plugin.configure(ExponeaConfiguration(
  // ...
  ios: IOSExponeaConfiguration(
    appGroup: 'your app group',
  ),
));
```

### Step 4: Request notification permission

Your app requires explicit permission from the user to receive "alert" notifications that are visible to the user. 

You can request authorization by calling `ExponeaPlugin().requestPushAuthorization()`:

```dart
_plugin.requestPushAuthorization()
.then((accepted) => print("User has ${accepted ? 'accepted': 'rejected'} push notifications."))
.catchError((error) => print('Error: $error'));
```

> 📘 Note
>
> `notification_state` events reflect push notification permission status in the `valid` and `description` properties. For more details, see [Token tracking via notification_state event](https://documentation.bloomreach.com/engagement/docs/flutter-sdk-push-notifications#token-tracking-via-notification_state-event).

### Checklist:

 - [ ] {user.mkg} should now be able to send push notifications to iOS devices. Refer to the [Creating a new notification](https://documentation.bloomreach.com/engagement/docs/mobile-push-notifications#creating-a-new-notification) guide for instructions.
 - [ ] At this point, your app doesn't show images or actions in push notifications. Follow the instructions to implement [rich push notifications](#rich-push-notifications) if you want to support this.

## Customization

This section describes the customizations you can implement once you have integrated the minimum push notification functionality.

### Rich push notifications

Rich push notifications can contain images and buttons. To enable this functionality, you must add two application extensions: a **Notification Service Extension** and a **Notification Content Extension**.

For each extension, follow the instructions in [Notification Extensions](https://documentation.bloomreach.com/engagement/docs/ios-sdk-notification-extensions) in the native iOS SDK documentation to set it up correctly to use the Exponea Notification Service included in the iOS SDK.

> 📘
>
> Your extension targets need the `ExponeaSDK-Notifications` library in the same version as the `ExponeaSDK` that the Flutter SDK installs. Follow the Swift Package Manager steps in the native guide:
>
> 1. In Xcode, open `ios/Runner.xcworkspace` and select **File > Add Package Dependencies...**.
> 2. Enter `https://github.com/exponea/exponea-ios-sdk`, set **Dependency Rule** to **Exact Version**, and enter the `ExponeaSDK` version that the Flutter SDK uses. Flutter lists it under **Package Dependencies** in the Xcode project navigator and in the `Package.resolved` file in `ios/Runner.xcworkspace/xcshareddata/swiftpm/`. The [release notes](https://documentation.bloomreach.com/engagement/docs/flutter-sdk-release-notes) for each Flutter SDK release also name it.
> 3. Add the `ExponeaSDK-Notifications` library to each extension target. The Flutter SDK already adds `ExponeaSDK` to your app, so don't add it to any target.
>
> If the two versions differ, Xcode stops resolving packages and reports the conflict. When you update the Flutter SDK, set the exact version of the `exponea-ios-sdk` package in your Xcode project to the new `ExponeaSDK` version.
>
> If your app turned off Swift Package Manager and installs the Flutter SDK through CocoaPods, add `ExponeaSDK-Notifications` to your extension targets in `ios/Podfile` instead. Native iOS SDK versions after 5.1.0 aren't published to CocoaPods trunk. Install the SDK from the GitHub repository, using the same tag as the `ExponeaSDK` line in your `Runner` target (see [CocoaPods setup](https://documentation.bloomreach.com/engagement/docs/flutter-sdk-setup#cocoapods)):
>
> ```ruby
> target 'NotificationService' do
>   use_frameworks!
>   pod 'ExponeaSDK-Notifications', :git => 'https://github.com/exponea/exponea-ios-sdk.git', :tag => '5.3.0'
> end
>
> target 'NotificationContent' do
>   use_frameworks!
>   pod 'ExponeaSDK-Notifications', :git => 'https://github.com/exponea/exponea-ios-sdk.git', :tag => '5.3.0'
> end
> ```
>
> (Replace `NotificationService` and `NotificationContent` with your extension targets' names)
>
> CocoaPods doesn't warn you when the two versions differ. When you update the Flutter SDK, update the tag of `ExponeaSDK` in your `Runner` target and of `ExponeaSDK-Notifications` in your extension targets to the same version.

Calling the `ExponeaNotificationContentService.didReceive()` method will enhance the notification body with the image and actions delivered within the `UNNotification` payload. Notification actions shown by `ExponeaNotificationContentService` are registered with configurations to open your application with required information and handle campaign clicks automatically.

#### Checklist:
 - [ ] Check that push notifications with images and buttons sent from {user.mkg} are correctly displayed on your device. Push delivery tracking should work.
 - [ ] If you don't see buttons in the expanded push notification, the content extension is **not** running. Double check `UNNotificationExtensionCategory` in `Info.plist` - notice the placement inside `NSExtensionAttributes`. Check that the `iOS Deployment Target` is the same for the extensions and the main app.

### Retrieve push notification token manually

If your running app needs to retrieve the current push token, use `ExponeaPlugin().trackPushToken(...)`.

A common use case is when the `ExponeaPlugin().anonymize()` method is called. Invoking `anonymize` removes the push notification token from local storage. Hence, it needs to be updated right after `anonymize`, or before or after `identifyCustomer`, depending on your push notifications usage.

``` swift
Messaging.messaging().token { token, error in
  if let token = token {
    SwiftExponeaPlugin.handlePushNotificationToken(deviceToken: token)
    resolve(nil)
  } else {
    reject(error)
  }
}
```

### Show foreground notifications

The system calls the following method if the app is in the foreground while a push notification arrives. The default implementation shows the push notification. You can override this method if you want to change the default behavior.

```swift
    override func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        // show notification even if the app is in the foreground
        if #available(iOS 14, *) {
            completionHandler([.banner, .list, .sound])
        } else {
            completionHandler([.alert, .sound])
        }
    }
```
