---
title: Release notes for Flutter SDK
slug: flutter-sdk-release-notes
category:
  uri: /branches/2/categories/guides/Developers
parent:
  uri: flutter-sdk
content:
  excerpt: Exponea Flutter SDK release notes
---

> 📘
>
> Refer to the [Flutter SDK version update guide](https://documentation.bloomreach.com/engagement/docs/flutter-sdk-version-update) for details on updating to the next major version.

## Release Notes for 4.1.0
#### December 18, 2026
* Changed:
  * Loads in-app messages from a catalog without content by default. The SDK requests a message's content only when an event triggers the message, which reduces the data downloaded up front.
  * Stops showing a message whose content isn't loaded yet when there's no network connection. To keep the previous behavior, set `inAppMessagesOfflineEnabled` to `true`. For details, see the [Flutter SDK version update guide](https://documentation.bloomreach.com/engagement/docs/flutter-sdk-version-update#update-to-version-410-or-higher).
  * Updates the native Android SDK to version 5.6.0. For details, see the [Android SDK release notes](https://documentation.bloomreach.com/engagement/docs/android-sdk-release-notes).
  * Updates the native iOS SDK to version 5.3.0. For details, see the [iOS SDK release notes](https://documentation.bloomreach.com/engagement/docs/ios-sdk-release-notes).
* Added:
  * Adds the `inAppMessagesOfflineEnabled` configuration parameter (default `false`). When it's `true`, the SDK loads all in-app messages for the current customer with their content up front. It can then show them without a network connection for up to 30 minutes after the last successful load. For details, see [Configuration for Flutter SDK](https://documentation.bloomreach.com/engagement/docs/flutter-sdk-configuration).
  * Documents how the SDK loads and delivers in-app messages from the catalog, including troubleshooting tips. For details, see [Catalog loading and delivery](https://documentation.bloomreach.com/engagement/docs/flutter-sdk-in-app-messages#catalog-loading-and-delivery).
  * Documents how to track Universal Links that launch an iOS app when the `FlutterViewController` is embedded in a Container View. The SDK doesn't track these links automatically, so apps with this setup need to add the tracking to their scene delegate. For details, see [App Links and Universal Links](https://documentation.bloomreach.com/engagement/docs/flutter-sdk-links#ios).
  * Adds an **In-app messages offline mode** switch to the example app.
* Fixed:
  * Fixes tracking of Universal Links that launch the example app on iOS.


## Release Notes for 4.0.0
#### December 07, 2026
* Changed:
  * Raises the minimum Flutter version to 3.44.0 and the minimum Dart SDK version to 3.12.0.
  * Requires apps on Android Gradle Plugin 8, or with `android.builtInKotlin=false`, to declare the Kotlin Gradle Plugin. Apps created from the Flutter template already declare it.
  * Requires rich push notification extensions on iOS to add `ExponeaSDK-Notifications` through Swift Package Manager, at the same version as `ExponeaSDK`. This doesn't apply if the app turned off Swift Package Manager.
  * Removes the Objective-C `ExponeaPlugin` class on iOS and changes the plugin's key in the Flutter plugin registry to `SwiftExponeaPlugin`.
  * Stops exporting `ExponeaPushReceiver` on Android, so other apps can no longer send push click broadcasts to it.
  * Updates the native iOS SDK to version 5.2.0. The native Android SDK stays at version 5.5.0.
  * For the steps to update from version 3.x.x to 4.x.x, see the [Flutter SDK version update guide](https://documentation.bloomreach.com/engagement/docs/flutter-sdk-version-update#update-from-3xx-to-4xx).
* Added:
  * Adds Swift Package Manager support on iOS, which Flutter 3.44 and later use by default. Keeps CocoaPods as a fallback for apps that turned off Swift Package Manager.
  * Migrates the Android plugin to built-in Kotlin. The plugin no longer applies the Kotlin Gradle Plugin, so apps on Android Gradle Plugin 9 can build with built-in Kotlin enabled.


## Release Notes for 3.1.0
#### November 19, 2026
* Added:
  * Adds the runtime in-app content block controller (`ExponeaPlugin().inAppContentBlocksController`) to prefetch content blocks, check their availability, and invalidate cached content.
  * Adds `AGENTS.md` instruction files to the repository to guide AI coding agents that work with the SDK source code.
* Updated:
  * Updates the native Android SDK to version 5.5.0.
  * Updates the native iOS SDK to version 5.1.0.
  * Updates the documentation about planned Swift Package Manager support on iOS and built-in Kotlin support on Android.
  * Documents how to keep `ExponeaSDK-Notifications` in sync with the `ExponeaSDK` version.
  * Redesigns the example app.
* Fixed:
  * Fixes in-app content block carousels on iOS blocking the main thread, ignoring the `filterContentBlocks` and `sortContentBlocks` callbacks, and stopping auto-rotation when multiple carousels appear on the same screen.


## Release Notes for 3.0.0
#### September 08, 2026
* Added:
  * Adds Stream (Data hub) integration and JWT authentication for Tracking API Security.
  * Adopts the UIScene lifecycle on iOS for Universal Links and push notification handling, ensuring compatibility with for iOS 26+ and iOS 27.
  * Updates setup documentation for Android Auto Backup and SDK SharedPreferences.
  * Updates the native Android SDK to version 5.3.1.
  * Updates the native iOS SDK to version 4.3.0.
  * Raises the minimum Flutter version to 3.38.0 and Dart SDK to 3.10.0.
  * Raises the minimum supported iOS version to 15.0 for Xcode 27 compatibility.
* Fixed:
  * Fixes `flushData()` to await native flush completion and propagate errors on both platforms.
  * Fixes In-App Content Block placeholder and carousel rendering by switching to native views with optimized platform caches.
* Updated:
  * Updates the Example App Android build toolchain for Flutter 3.47.2 compatibility.


## Release Notes for 2.7.0
#### June 25, 2026
* Added:
  * Adds the `regenerateDeviceIdOnAnonymize` configuration parameter to generate a new `device_id` when calling `anonymize()`.
  * Updates the native Android SDK to version 5.2.1.
  * Updates the native iOS SDK to version 4.2.0.
  * Deprecates the top-level `requirePushAuthorization` configuration parameter in favor of `ios.requirePushAuthorization`.
  * Updates the documentation related to `notification_state` event tracking and push notification configuration.
* Fixed:
  * Fixes an `anonymize()` crash and iOS push-callback loss after Flutter engine restart and updates setup documentation to recommend calling `configure()` on every Flutter engine attach.
  * Fixes the `willPresent` notification presentation options to show a banner, persist in the notification center, and play sound.  


## Release Notes for 2.6.1
#### May 11, 2026
* Fixed:
  * Fixes published package size by excluding residual build artifacts.

## Release Notes for 2.6.0
#### May 11, 2026
* Added:
  * Updates the documentation workflow configuration and fixes documentation across all pages.
  * Updates the native Android SDK to version 5.1.0.
  * Updates the native iOS SDK to version 4.1.0.
* Fixed:
  * Removes unused imports, fields, and methods flagged by the analyzer.
  * Cleans up the publish artifact by adding `.pubignore` and removing unintended yarn files.

## Release Notes for 2.5.0
#### March 19, 2026
* Added:
  * Adds stopIntegration and clearLocalCustomerData methods.
  * Updates documentation page titles for improved searchability and navigation.
  * Updates documentation related to notification_state event tracking.
  * Updates native Android SDK to version 4.10.0.
  * Updates native iOS SDK to version 3.11.0.
  * Updates Example App's universal and app links to new domain.
* Fixed:
  * Fixes duplicate tracking for banner click/close events and adds the missing campaign delivered event in the Example App.

## Release Notes for 2.4.1
#### January 5, 2026
* Updates configuration documentation:
  * Corrects `authorization` reference to `authorizationToken`.
  * Corrects `baseURL` reference to `baseUrl`.
  * Adds missing reference to `allowDefaultCustomerProperties`.
  * Adds missing reference to `manualSessionAutoClose`.
* Updates Example App's application and bundle ID and Firebase Cloud Messaging (FCM)/Huawei Mobile Services (HMS) integration configuration.

## Release Notes for 2.4.0
#### November 27, 2025
* Added:
  * Documents [Flutter SDK version update guide](https://documentation.bloomreach.com/engagement/docs/flutter-sdk-version-update#update-to-version-230-or-higher) (major push notification updates): `notification_state` event as a new token tracking method, Application ID configuration, and migration requirements for the Multiple mobile apps feature.
  * Updates native Android SDK to version 4.8.0.
  * Updates native iOS SDK to version 3.9.0.
* Fixed:
  * Fixes in-app content blocks preventing vertical scrolling on iOS.

## Release Notes for 2.3.0
#### November 03, 2025
* Added:
  * Adds support for Multiple mobile apps/devices feature. 
  * Replaces age with timestamp in specific requests. 
  * Updates native Android SDK to version 4.7.0. 
  * Updates native iOS SDK to version 3.8.2. 
  * Expands the integration section with a checklist to help users navigate between multiple steps in the documentation. 
  * Makes SwiftExponeaPlugin.continueUserActivity public.

## Release Notes for 2.2.0
#### October 2, 2025
* Added:
  * Replaces AppCenter with Sentry for internal telemetry usage
  * Updates native Android SDK to version 4.5.0.
  * Updates native iOS SDK to version 3.7.0.
  * Adds minor documentation improvements.
* Fixed:
  * Fixes Xcode 26 build issues related to 'performAndWait' method.
  * Fixes support of example app running on newer Flutter versions.

## Release Notes for 2.1.0
#### June 4, 2025
* Added:
  * Adds support for multiple In-App Content Blocks in the same placeholder through InAppContentBlockCarousel. The SDK will loop through the content blocks one at a time in order of the configured Priority.
  * Adds support for AppInboxDetailView and AppInboxListView as widgets for integrating App Inbox into Flutter apps.
  * Adds requirePushAuthorization, allowWebCookies, and appInboxDetailImageInset Android-specific parameters to the configuration.
  * Adds rich styling support for native in-app messages.
  * Adds Segmentation API feature support
  * Updates native Android SDK to version 4.4.0.
  * Updates native iOS SDK to version 3.5.1.
  * Adds minor documentation improvements.
  * Increases the minimum supported Android API level to 24.
* Fixed:
  * Fixes an issue where, in certain scenarios, the app would crash while parsing In-App message during manual tracking.
  * Fixes and updates some links in the documentation.

## Release Notes for 2.0.0
#### December 13, 2024
* Added:
  * Updates native Android SDK to version 4.0.1.
  * Updates native iOS SDK to version 3.0.1.
  * Updates the default session timeout to 60 seconds.
  * Adds a manualSessionAutoClose configuration parameter to override automatic session end tracking for open sessions when sessionStart is called multiple times.
  * Adds compatibility with Android Gradle Plugin 8.
  * Adds identification of Cancel button clicks in in-app message close events and inclusion of the button label in the tracked event.
  * Adds minor documentation improvements.
* Fixed:
  * Fixes an issue on iOS where an empty App Inbox caused click events to be passed to the underlying app.
  * Fixes an issue where, in certain scenarios, the app would crash while parsing Recommendations .

## Release Notes for 1.7.0
#### August 07, 2024
* Added:
  * Introduces improved SDK documentation at documentation.bloomreach.com.
  * Updates native Android SDK to version 3.16.0.
  * Updates native iOS SDK to version 2.28.0.
  * Extends the SDK API with:
    * In-app content block callback and tracking methods
    * In-app message callbacks and tracking methods
    * A method to track payment events
    * Methods related to handling and tracking push notifications
* Fixed:
  * Fixes incorrectly mapped parameters in trackAppInboxClick.
  * Fixes incorrect links and other minor issues in the documentation.

## Release Notes for 1.6.0
#### March 08, 2024
* Features
  * Added In-app messages callback handler to define your customised message action handling
  * Android PUSH notification permission request support
  * Documentation extended with PUSH notification payload structure description, PUSH handling and more
  * Anonymize feature has been described with more details in documentation


## Release Notes for 1.5.0
#### January 29, 2024
* Features
  * In-app content block feature has been added into SDK
  * Dart SDK version increased to 2.17.0
  * Flutter minimal version increased to 3.0.0
* Bug Fixes
  * Fixed: Bad handling of native errors to Flutter ones causes crash
  * Fixed: Wrong data types for App Inbox params showIcon and enabled


## Release Notes for 1.4.2
#### October 11, 2023
* Bug Fixes
  * Fixed: requireNotConfigured() used in isRead and other methods


## Release Notes for 1.4.1
#### August 15, 2023
* Bug Fixes
  * Fixed: Mapping of is_read vs isRead and create_time vs createTime
  * Fixed: Registration of App Inbox button for iOS part


## Release Notes for 1.4.0
#### April 28, 2023
* Features
  * Native SDK updated - Android to 3.5.0
  * Support section added to main Readme

## Release Notes for 1.3.1
#### March 15, 2023
* Bug Fixes
  * Fixed: Parsing pushAccentColor with support of ARGB format
  * Fixed: Handles empty/null push notification data correctly


## Release Notes for 1.3.0
#### March 03, 2023
* Features
  * Added App Inbox feature with PUSH and HTML - Inbox message type support
  * Added support for Customer token authorization


## Release Notes for 1.2.0
#### February 02, 2023
* Features
  * Native SDK updated - Android to 3.2.1 and iOS to 2.13.1
  * Added Configuration flag to be able to disable tracking of default properties along with customer properties
  * Guiding documentation added for Push notification update after certain circumstances
  * Added documentation notes about tracking consent according to DSGVO/GDPR
* Bug Fixes
  * Fixed: Update minimal iOS supported version in doc


## Release Notes for 1.1.0
#### September 02, 2022
* Features
  * Added a support of HTML InApp messages
  * Shows a warn log for developer if old SDK version is used
* Bug Fixes
  * Fixed: Version upgrade guide is linked from README and Release Notes documentations
  * Fixed: License established to MIT
  * Fixed: Duplicated push open action track is not called on app cold start

## Release Notes for 1.0.0
#### March 23, 2022
* Features
  * Flutter SDK upgraded to 2.10
  * Native Android SDK updated to 3.0.3 - [Android SDK Release notes](https://github.com/exponea/exponea-android-sdk/blob/3.0.3/Documentation/RELEASE_NOTES.md)
  * Native iOS SDK updated to 2.11.3 - [iOS SDK Release notes](https://documentation.bloomreach.com/engagement/docs/ios-sdk-release-notes#release-notes-for-2113)

## Release Notes for 0.2.1
#### August 12, 2021
* Fixes
    * Package usage in README.md

## Release Notes for 0.2.0
#### August 12, 2021
* Features
    * Universal links and app links

## Release Notes for 0.1.1
#### July 21, 2021
* Features
    * Telemetry
    * Push notifications for iOS
    * Documentation

## Release Notes for 0.1.0
#### July 8, 2021
* Features
    * Initial release with base functionality of the mobile SDKs - tracking, in-app messages, fetching
    * Push notifications for Android
