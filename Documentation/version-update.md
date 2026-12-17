---
title: Flutter SDK version update guide
slug: flutter-sdk-version-update
category:
  uri: /branches/2/categories/guides/Developers
parent:
  uri: flutter-sdk-release-notes
content:
  excerpt: Update Exponea Flutter SDK in your app to a new version
---

This guide will help you upgrade your Exponea SDK to the new version.

> 📘 Update the notification extensions too
>
> If you use
> * Rich push notifications: update `ExponeaSDK-Notifications` in your extension targets to the same version as `ExponeaSDK` every time you update the Flutter SDK.
> * Swift Package Manager: update the exact version of the `exponea-ios-sdk` package in your Xcode project. Xcode reports a conflict when the versions differ.
> * CocoaPods: update the `:tag` in `ios/Podfile` to the `ExponeaSDK` version that the Flutter SDK uses. Update it for `ExponeaSDK` in your `Runner` target and for `ExponeaSDK-Notifications` in your extension targets. CocoaPods doesn't warn you when the two versions differ.
>
> For details, see [Rich push notifications](https://documentation.bloomreach.com/engagement/docs/flutter-sdk-push-ios#rich-push-notifications).

## Update to version 4.1.0 or higher

Version 4.1.0 updates the native Android SDK to version 5.6.0 and the native iOS SDK to version 5.3.0.

### In-app messages load from a catalog by default

Starting with version 4.1.0, the SDK loads in-app messages from a catalog by default. The catalog lists every in-app message in the project, without their content. The SDK requests a message's content only when an event triggers the message.

This changes how the SDK handles in-app messages when there's no network connection. Earlier versions downloaded all in-app messages targeted at the current customer, with their content, so the SDK could show them offline. Now the SDK shows a catalog message offline only if it already loaded the message's content since the last catalog load. The SDK keeps this content in memory only, so it's lost when the app restarts.

To keep the previous behavior, set `inAppMessagesOfflineEnabled` to `true`:

```dart
final configuration = ExponeaConfiguration(
  // ... your other configuration parameters
  inAppMessagesOfflineEnabled: true,
);
```

For details, see [Catalog loading and delivery](https://documentation.bloomreach.com/engagement/docs/flutter-sdk-in-app-messages#catalog-loading-and-delivery).

## Update from 3.x.x to 4.x.x

Version 4.0.0 adds Swift Package Manager support on iOS. It also migrates the Android part of the plugin to built-in Kotlin, which Android Gradle Plugin (AGP) 9 introduced. The plugin no longer applies the Kotlin Gradle Plugin, so Flutter no longer warns that it does, and your app can build with built-in Kotlin enabled. AGP 10 makes built-in Kotlin mandatory.

### 1. Dart and Flutter version requirements

* **Flutter:** 3.44.0 or higher (`flutter upgrade`)
* **Dart:** 3.12.0 or higher (`sdk: '>=3.12.0 <4.0.0'`)
* **Flutter 3.47.0 or higher** if your app uses AGP 9 with built-in Kotlin enabled (`android.builtInKotlin=true` or no setting in `android/gradle.properties`). Flutter 3.44 to 3.46 supports AGP 9 only with `android.builtInKotlin=false`.

Apps on an older Flutter/Dart toolchain must upgrade before updating the SDK, or stay on version 3.x.

### 2. Swift Package Manager

Flutter 3.44 and later use Swift Package Manager by default, and the SDK now installs the native iOS SDK through it. Keep Swift Package Manager turned on. You no longer need to run `pod install` for the SDK.

After you update the SDK, run `flutter clean` and build the iOS app, for example with `flutter build ios` or `flutter run`. Flutter adds the SDK to your Xcode project as a Swift package and removes the `exponea` and `ExponeaSDK` pods from `ios/Podfile.lock`. The Flutter build warning `The following plugins do not support Swift Package Manager for ios: exponea` no longer appears.

If your app turned off Swift Package Manager, Flutter keeps installing the SDK through CocoaPods. CocoaPods is a temporary fallback. A future major version of the SDK will remove CocoaPods support, after Flutter stops allowing you to turn off Swift Package Manager. Plan to move your app to Swift Package Manager.

Native iOS SDK versions after 5.1.0 aren't published to CocoaPods trunk. Add the following line to the `Runner` target in `ios/Podfile`, then run `pod install` in the `ios` directory:

```ruby
pod 'ExponeaSDK', :git => 'https://github.com/exponea/exponea-ios-sdk.git', :tag => '5.3.0'
```

The tag must be the `ExponeaSDK` version that the Flutter SDK uses. Don't add this line with Swift Package Manager on, because Flutter then already adds `ExponeaSDK` through the Swift package. If you turn Swift Package Manager on again, remove the line and run `pod install`. For details, see [CocoaPods setup](https://documentation.bloomreach.com/engagement/docs/flutter-sdk-setup#cocoapods).

### 3. Notification extensions

If you use rich push notifications, move `ExponeaSDK-Notifications` in your extension targets from CocoaPods to Swift Package Manager:

1. Remove `pod 'ExponeaSDK-Notifications'` from the extension targets in `ios/Podfile`, and remove those targets from the `Podfile` if they contain no other pods. Run `pod install`.
2. Add the `exponea-ios-sdk` package to your Xcode project with the exact version of `ExponeaSDK` that the Flutter SDK uses, and add the `ExponeaSDK-Notifications` library to each extension target. See [Rich push notifications](https://documentation.bloomreach.com/engagement/docs/flutter-sdk-push-ios#rich-push-notifications) for the steps.

If your app turned Swift Package Manager off, keep `ExponeaSDK-Notifications` in `ios/Podfile`, and install it from the GitHub repository with the same tag as `ExponeaSDK`:

```ruby
pod 'ExponeaSDK-Notifications', :git => 'https://github.com/exponea/exponea-ios-sdk.git', :tag => '5.3.0'
```

### 4. iOS plugin class and registry key

The Objective-C class `ExponeaPlugin` on iOS is removed. Flutter now registers the plugin through `SwiftExponeaPlugin`, and the generated `GeneratedPluginRegistrant` picks up the change automatically. Change your code only if you registered the plugin manually from Objective-C, for example with `[ExponeaPlugin registerWithRegistrar:...]`. In that case, call `[SwiftExponeaPlugin registerWithRegistrar:...]` instead. `ExponeaFlutterAppDelegate` and the `SwiftExponeaPlugin` static methods don't change.

The plugin's key in the Flutter plugin registry also changes from `ExponeaPlugin` to `SwiftExponeaPlugin`. If your native code looks up the plugin by that key, change the string to `SwiftExponeaPlugin`. For example, change `hasPlugin("ExponeaPlugin")`, `registrar(forPlugin: "ExponeaPlugin")`, or `valuePublished(byPlugin: "ExponeaPlugin")`. The error code `ExponeaPlugin` in `PlatformException` doesn't change.

### 5. Kotlin Gradle Plugin on AGP 8 or with built-in Kotlin disabled

The plugin no longer brings its own Kotlin Gradle Plugin (KGP). On AGP 8, or on AGP 9 with `android.builtInKotlin=false`, Flutter applies KGP to the plugin, so your app must declare KGP, usually in `android/settings.gradle.kts`.

Use at least the KGP version that your Flutter version requires. For example:

* Flutter 3.44 requires KGP 2.0.0 or higher.
* Flutter 3.47 requires KGP 2.2.20 or higher.
* Flutter 3.50 requires KGP 2.4.10 or higher.

If the version is too low, Flutter stops the build with an error that names the minimum.

```kotlin
plugins {
    // ...
    // Use a KGP version that your Flutter version supports.
    id("org.jetbrains.kotlin.android") version "2.4.20" apply false
}
```

Apps created from the Flutter template already declare it. No other code changes are required.

To migrate your own app to built-in Kotlin, follow Flutter's [built-in Kotlin migration guide for app developers](https://docs.flutter.dev/release/breaking-changes/migrate-to-built-in-kotlin/for-app-developers).

## Update to version 3.0.0 or higher

Version 3.0.0 adds **Stream ({user.dh}) integration** and **JWT authentication** for the Tracking API Security feature, and adopts the UIScene lifecycle. Apple introduced a UIScene adoption warning in iOS 26 and will enforce it as a hard requirement in iOS 27.

### 1. Dart and Flutter version requirements

* **Flutter:** 3.38.0 or higher (`flutter upgrade`)
* **Dart:** 3.10.0 or higher (`sdk: '>=3.10.0 <4.0.0'`)

Apps on an older Flutter/Dart toolchain must upgrade before updating the SDK. Refer to the [Flutter upgrade guide](https://docs.flutter.dev/release/upgrade) and [Dart 3 migration guide](https://dart.dev/resources/dart-3-migration) if needed.

### 2. UIScene lifecycle adoption

Follow Flutter's [UISceneDelegate adoption guide](https://docs.flutter.dev/release/breaking-changes/uiscenedelegate) to update your iOS app:

- Extend `ExponeaFlutterAppDelegate` — push notification delegate setup is automatic unless you override `application(_:didFinishLaunchingWithOptions:)`. If you override it, call `configurePushNotificationDelegate()` at the start of your override, before `super`. If you use a custom `AppDelegate` that doesn't extend `ExponeaFlutterAppDelegate`, call `SwiftExponeaPlugin.setUserNotificationCenterDelegate(_:)` at the start of `application(_:didFinishLaunchingWithOptions:)` instead.
- Add `FlutterImplicitEngineDelegate` conformance to your `AppDelegate` and move `GeneratedPluginRegistrant.register` to `didInitializeImplicitFlutterEngine`.
- Remove any `GeneratedPluginRegistrant.register(with: self)` call from `application(_:didFinishLaunchingWithOptions:)`.
- Add a `UIApplicationSceneManifest` entry to your `Info.plist` with `UISceneDelegateClassName` set to `FlutterSceneDelegate`.

For Universal Links only: if you use `ExponeaFlutterAppDelegate`, no further SDK-specific changes are required — the SDK tracks Universal Links under the UIScene lifecycle automatically via `FlutterSceneLifeCycleDelegate`. If you use a fully custom `AppDelegate` / `SceneDelegate` that doesn't extend `ExponeaFlutterAppDelegate` or forward Flutter scene lifecycle events, refer to the [Universal Links documentation](https://documentation.bloomreach.com/engagement/docs/flutter-sdk-links) for manual forwarding instructions.

### 3. New configuration and auth APIs (optional migration)

Existing **Project** integrations continue to work without code changes. Legacy flat configuration fields (`projectToken`, `authorizationToken`, `baseUrl`, `projectMapping`) still work but emit deprecation warnings.

To adopt the new API surface (recommended for new Stream integrations):

| Legacy | Preferred |
| ------ | --------- |
| Flat `projectToken` / `authorizationToken` / `baseUrl` | `integrationConfig: ProjectIntegrationConfig(...)` |
| `projectMapping` | `integrationRouteMap` with `ProjectIntegrationConfig` |
| `ExponeaConfigurationChange` in `anonymize()` | `IntegrationConfigurationChange` |
| `Customer` only in `identifyCustomer()` | `CustomerIdentity` for Stream mode with JWT |

For **Stream mode**, see [Configuration](https://documentation.bloomreach.com/engagement/docs/flutter-sdk-configuration#integration-modes), [SDK auth token authorization](https://documentation.bloomreach.com/engagement/docs/flutter-sdk-authorization#sdk-auth-token-authorization), and [Initialize with customer identity](https://documentation.bloomreach.com/engagement/docs/flutter-sdk-setup#initialize-with-customer-identity).

## Update to version 2.3.0 or higher

SDK versions 2.3.0 and higher support multiple mobile applications within a single {user.mkg} project.

This update introduces two major changes:

### 1. **Application ID configuration**

Each mobile application integrated with the SDK can now have its own unique `applicationId`. This identifier distinguishes between different applications within the same project.

**When to configure Application ID:**

- **Multiple mobile apps:** You must specify a unique `applicationId` for each app in the SDK configuration. The value must match the Application ID configured in {user.mkg} under **Project Settings > Campaigns > Channels > Push Notifications.**
- **Single mobile app:** If you use only one mobile application, you don't need to set `applicationId`. The SDK uses the default value `default-application` automatically.

Learn more about [Configuration for Flutter SDK](https://documentation.bloomreach.com/engagement/docs/flutter-sdk-configuration) and [Initial setup for Flutter SDK](https://documentation.bloomreach.com/engagement/docs/flutter-sdk-setup#configure-application-id).

## Update from version 1.x.x to 2.x.x

Updating the Exponea Flutter SDK to version 2.X.X from 1.X.X requires making some changes related to in-app messages Action Stream implementations.

The inAppMessageActionStream was changed and simplified, so you have to migrate your implementation of in-app message action and close handling. This migration requires changing decision logic based on parameters coming from the stream.

Your implementation may have been similar to the following example:

```dart
const overrideDefaultBehavior = false;
const trackActions = false;
final subscription = _plugin.inAppMessageActionStream(overrideDefaultBehavior: overrideDefaultBehavior, trackActions: trackActions).listen((inAppMessageAction) {
  if (inAppMessageAction.button != null) {  
      _plugin.trackInAppMessageClick(inAppMessageAction.message, inAppMessageAction.button);
  } else {
      _plugin.trackInAppMessageClose(inAppMessageAction.message, interaction: inAppMessageAction.interaction);
  }
});
```

To update to version 2 of the SDK, you must recognize the inAppMessageAction event by its `type` parameter and refactor your code as follows:

```dart
const overrideDefaultBehavior = false;
const trackActions = false;
final subscription = _plugin.inAppMessageActionStream(overrideDefaultBehavior: overrideDefaultBehavior, trackActions: trackActions).listen((inAppMessageAction) {
  if (<your-special-condition>) {
    switch(inAppMessageAction.type) {
      case InAppMessageActionType.click:
        _plugin.trackInAppMessageClick(inAppMessageAction.message!, inAppMessageAction.button!);
        break;
      case InAppMessageActionType.close:
        _plugin.trackInAppMessageClose(inAppMessageAction.message!, button: inAppMessageAction.button, interaction: inAppMessageAction.interaction ?? true);
        break;
      case InAppMessageActionType.error:
        // Here goes your code
        break;
      case InAppMessageActionType.show:
        // Here goes your code
        break;
    }
  }
});
```

A benefit of the new behavior is that the method inAppMessageCloseAction can be called with a non-null button parameter. This happens when a user clicks on the Cancel button and enables you to determine which button has been clicked by reading the button text.

### inAppMessageAction scheme change

inAppMessageActionStream also emits Show and Error events. You can distinguish events by introduced `type` parameter in `inAppMessageAction`.
As not all values are reported for each type, `interaction` and `InAppMessage` in scheme become nullable.

## Update from version 0.x.x to 1.x.x

Updating the Exponea Flutter SDK to version 1 and higher requires making some changes related to Firebase push notifications.

### Changes regarding FirebaseMessagingService

We decided not to include the implementation of FirebaseMessagingService in our SDK since we want to keep it as small as possible and avoid including libraries that are not essential for its functionality. The SDK no longer has a dependency on the firebase library. You will need to make the following changes:

1. You must implement `FirebaseMessagingService` on your Android application side.
2. Call `ExponeaPlugin.handleRemoteMessage` when a message is received.
3. Call `ExponeaPlugin.handleNewGmsToken` when a token is obtained.
4. Register this service in your `AndroidManifest.xml`.

```kotlin
import android.app.NotificationManager
import android.content.Context
import com.exponea.ExponeaPlugin
import com.google.firebase.messaging.FirebaseMessagingService
import com.google.firebase.messaging.RemoteMessage

class MessageService : FirebaseMessagingService() {
    private val notificationManager by lazy {
        getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
    }

    override fun onMessageReceived(message: RemoteMessage) {
        super.onMessageReceived(message)
        ExponeaPlugin.handleRemoteMessage(applicationContext, message.data, notificationManager)
    }

    override fun onNewToken(token: String) {
        super.onNewToken(token)
        ExponeaPlugin.handleNewGmsToken(applicationContext, token)
    }
}
```

```xml
...
<application>  
     <service android:name=".MessageService" android:exported="false" >  
         <intent-filter> 
             <action android:name="com.google.firebase.MESSAGING_EVENT" />  
         </intent-filter> 
     </service>
</application>
 ...
```
