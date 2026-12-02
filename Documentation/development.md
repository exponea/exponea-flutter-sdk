---
title: Development for Flutter SDK
slug: flutter-sdk-development
category:
  uri: /branches/2/categories/guides/Developers
parent:
  uri: flutter-sdk
content:
  excerpt: Work with the Flutter SDK source code.
---

## SDK development guide

The project consists of Flutter code in the `/lib` folder, a native Android module in `/android`, and a native iOS module in `/ios`. To see SDK functionality in action, we provide an [Example app for Flutter SDK](https://documentation.bloomreach.com/engagement/docs/flutter-sdk-example-app) you can find in `/example`.

### Flutter

* We use [flutter_test](https://api.flutter.dev/flutter/flutter_test/flutter_test-library.html) to run unit tests. Use `flutter test` to run unit tests.

### Android

The Android native module is written in Kotlin, since that's also used for our native [Android SDK](https://documentation.bloomreach.com/engagement/docs/android-sdk).

* We use [JUnit4](https://junit.org/junit4/) to run unit tests. The tests are hosted by the example app: run `./gradlew :app:testGmsDebugUnitTest` in `example/android` (after `flutter pub get` in `example`).

### iOS

The iOS native module is written in Swift, since that's also used for our native [iOS SDK](https://documentation.bloomreach.com/engagement/docs/ios-sdk).

* The plugin sources are in `ios/exponea/Sources/exponea/`. The plugin supports two package managers. Both declare the same dependencies, so keep them in sync:
   * [Swift Package Manager](https://docs.flutter.dev/packages-and-plugins/swift-package-manager/for-plugin-authors) (default): `ios/exponea/Package.swift`.
   * [CocoaPods](https://cocoapods.org/) (fallback for apps that turned off Swift Package Manager): `ios/exponea.podspec`.
* The plugin has no standalone Xcode project. To develop it, use the example app: run `flutter build ios` (or `flutter run`) in `example`, then open `example/ios/Runner.xcworkspace`.
* The tests use [Quick](https://github.com/Quick/Quick) and [Nimble](https://github.com/Quick/Nimble). The example app's `RunnerTests` target hosts them and gets both through CocoaPods. To set them up:
   1. In `example`, run `flutter pub get`, then `flutter build ios --debug --no-codesign` (or `flutter run`). The build generates the Swift packages that the `Runner` target links.
   2. In `example/ios`, run `pod install`.
   * Then, run the tests in Xcode or with `xcodebuild test -workspace Runner.xcworkspace -scheme Runner -only-testing:RunnerTests`.
