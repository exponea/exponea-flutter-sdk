---
title: In-app messages for Flutter SDK
slug: flutter-sdk-in-app-messages
category:
  uri: /branches/2/categories/guides/Developers
parent:
  uri: flutter-sdk-in-app-personalization
content:
  excerpt: >-
    Display native in-app messages based on definitions set up in Marketing
    using the Flutter SDK
---

The SDK enables you to display native in-app messages in your app based on definitions set up in {user.mkg}. 

In-app messages work out-of-the-box once the SDK is installed and configured (see [Initial setup for Flutter SDK](https://documentation.bloomreach.com/engagement/docs/flutter-sdk-setup)) in your app; no development work is required. However, you can customize the behavior to meet your specific requirements.

> 📘
>
> Refer to the [In-app messages](https://documentation.bloomreach.com/engagement/docs/in-app-messages) user guide for instructions on how to create in-app messages in the {user.mkg} web app.

> 📘
>
> Also see [In-app messages FAQ](https://support.bloomreach.com/hc/en-us/articles/18152718785437-In-App-Messages-FAQ) at {user.br} Support Help Center.

## Tracking

The SDK automatically tracks `banner` events for in-app messages with the following values for the `action` event property:

- `show`
  In-app message displayed to user.
- `click`
  User clicked on action button inside in-app message. The event also contains the corresponding `text` and `link` properties.
- `close`
  User clicked on close button inside in-app message.
- `error`
  Displaying in-app message failed. The event contains an `error` property with an error message.

> ❗️
>
> The behavior of in-app message tracking may be affected by the tracking consent feature, which in enabled mode requires explicit consent for tracking. Refer to the [Tracking consent for Flutter SDK](https://documentation.bloomreach.com/engagement/docs/flutter-sdk-tracking-consent) documentation for details.


## Customization

### Customize in-app message actions

You can override the SDK's default behavior in response to an in-app message action (click button or close message) by setting up a listener for `inAppMessageAction` using `ExponeaPlugin.inAppMessageActionStream({bool overrideDefaultBehavior = false, bool trackActions = true})`.

If the `overrideDefaultBehavior` parameter is `true`, the SDK will not perform the default in-app action (for example, resolving a deep link).

If the `trackActions` parameter is `false`, the SDK will not track click and close in-app message events automatically. The SDK will hold the last `inAppMessageAction` and call the listener as soon as it's registered. We recommend setting up the listener as early as possible.

```dart
// If overrideDefaultBehavior is set to true, default in-app action will not be performed ( e.g. deep link )
const overrideDefaultBehavior = false;
// If trackActions is set to false, click and close in-app events will not be tracked automatically
const trackActions = true;
final subscription = _plugin.inAppMessageActionStream(overrideDefaultBehavior: overrideDefaultBehavior, trackActions: trackActions).listen((inAppMessageAction) {
  print(inAppMessageAction);
});
```

You can cancel the subscription by calling `subscription.cancel()` when it is no longer needed. The SDK will revert to its default behavior (performing the default in-app action and tracking click and close in-app message events).

If you set `trackActions` to **false** but you still want to track click and close events under some circumstances, you can use the methods `trackInAppMessageClick` or `trackInAppMessageClose` in the action method:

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
        _plugin.trackInAppMessageClose(inAppMessageAction.message!, interaction: inAppMessageAction.interaction ?? true);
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

The `trackInAppMessageClose` method will track a 'close' event with the 'interaction' property set to `true` by default. You can use the method's optional parameter `interaction` to override this value.

> ❗️
>
> The behaviour of `trackInAppMessageClick` and `trackInAppMessageClose` may be affected by the tracking consent feature, which in enabled mode requires explicit consent for tracking. Refer to the [Tracking consent for Flutter SDK](https://documentation.bloomreach.com/engagement/docs/flutter-sdk-tracking-consent) documentation for details.

## Troubleshooting

This section provides helpful pointers for troubleshooting in-app message issues.

> 👍 Set verbose log level
> The SDK logs a lot of information in at `verbose` level while loading in-app messages. When troubleshooting in-app message issues, ensure to set the SDK's log level to `verbose` (see [Initial setup for Flutter SDK](https://documentation.bloomreach.com/engagement/docs/flutter-sdk-setup#log-level)).

### Catalog loading and delivery

By default, the SDK loads the in-app message catalog from the mobile bundle (`bundle-android.json` on Android, `bundle-ios.json` on iOS). Catalog entries contain only what the SDK needs to select a message: trigger, date filter, frequency, priority, delay, and timeout. They have no content and aren't filtered by audience, so the catalog lists all in-app messages in the project.

When an event matches a message, the SDK requests the message's personalized content from the `inappmessages` endpoint, with the message ID in `message_ids`. The server applies the audience filter and A/B test at that moment. If the server returns no message, the current customer isn't eligible, and the SDK tries the next matching message.

The SDK keeps loaded content in memory only until the next load of in-app messages, a call to `ExponeaPlugin.anonymize` or `ExponeaPlugin.stopIntegration`, or an app restart. The SDK shows a message only if its content and images are ready within 10 seconds of the triggering event.

Without a network connection, the SDK can't request content, so it doesn't show a message whose content isn't loaded yet. Earlier SDK versions downloaded all in-app messages with their content and could show them without a network connection. To keep that behavior, set [`inAppMessagesOfflineEnabled`](https://documentation.bloomreach.com/engagement/docs/flutter-sdk-configuration) to `true`:

```dart
final configuration = ExponeaConfiguration(
  // ... your other configuration parameters
  inAppMessagesOfflineEnabled: true,
);
```

In both modes, if the cache is older than 30 minutes, the SDK reloads in-app messages before it shows one. If the reload fails, for example without a network connection, the SDK shows no message for that event. Offline display works only for 30 minutes after the last successful load.

If the bundle is unreachable or doesn't provide the catalog, the SDK uses the full fetch (`inappmessages?compatibility=3` without `message_ids`). This request returns all in-app messages targeted at the current customer, with their content. The SDK always uses the full fetch when `inAppMessagesOfflineEnabled` is `true`.

To diagnose catalog behavior, look for `Fetching in-app messages with content` and `is not served to the customer` in the [logs](#log-messages).

### In-app message not displayed

When troubleshooting why an in-app message did not display on your device, always first make sure that the in-app message was preloaded to the device, then troubleshoot message display.

#### Troubleshoot in-app messages preloading issues

- The SDK requests in-app messages from the {user.mkg} platform any time one of the following occurs:
  - `ExponeaPlugin.identifyCustomer` is called
  - `ExponeaPlugin.anonymize` is called
  - Any event (except push notification clicked or opened, or session ends) is tracked **and** the in-app messages cache is older than 30 minutes
- The SDK then receives a response from the {user.mkg} platform and stores the messages in a local cache:
  - By default, the response is the [catalog](#catalog-loading-and-delivery): all in-app messages in the project, without content. The SDK requests a message's content when an event triggers the message.
  - If `inAppMessagesOfflineEnabled` is `true` or the catalog isn't available, the response contains all in-app messages targeted at the current customer, with their content.
- If you create or modify an in-app message in {user.mkg}, typically any changes you made are reflected in the SDK after 30 minutes due to the SDK caching in-app messages. Call `ExponeaPlugin.identifyCustomer` or `ExponeaPlugin.anonymize` to trigger reloading so changes are reflected immediately.
- Analyze the [log messages](#log-messages) to determine whether the SDK requested and received in-app messages and preloaded your message.
- If the SDK requested and received in-app messages but didn't preload your message:
  - The local cache may be outdated. Wait for or trigger the next preload.
  - With the full fetch, the current customer may not match the message's audience. Verify the message's audience in {user.mkg}.
- The catalog lists every message regardless of audience. If the current customer doesn't match the message's audience, the SDK logs `is not served to the customer` when an event triggers the message. Verify the message's audience in {user.mkg}.

> ❗️
>
> Invoking `ExponeaPlugin.anonymize` triggers fetching in-app messages immediately but `ExponeaPlugin.identifyCustomer` needs to be flushed to the backend successfully first. This is because the backend must know the customer so it can assign the in-app messages with matching audience. If you have set the flush mode in [Data flushing for Flutter SDK](https://documentation.bloomreach.com/engagement/docs/flutter-sdk-data-flushing#flushing-modes) to anything other than `FlushMode.immediate`, you must call `ExponeaPlugin.flushData()` to finalize the `identifyCustomer` process and trigger an in-app messages fetch.

#### Troubleshoot in-app message display issues

If your app is successfully requesting and receiving in-app messages but they are not displayed, consider the following:

- In-app messages are triggered when an event is tracked based on conditions set up in {user.mkg}. Once a message passes those filters, the SDK will try to present the message.

- The SDK hooks into the application lifecycle.
  - On iOS, the message will be presented in the top-most `presentedViewController` (except for slide-in messages that use `UIWindow` directly).
  - On Android, the message will be presented in a new Activity (except for slide-in messages which are directly injected into the currently running Activity).

- It's possible that your application decides to present another UIViewController (iOS) or start a new Activity (Android) right at the same time, creating a race condition. In this case, the message might be displayed and immediately dismissed because its parent leaves the screen. Keep this in mind if the [logs](#log-messages) tell you your message was displayed but you don't see it.

- In-app messages configured to show on `App load` are displayed when a `session_start` event is tracked. If you close and quickly reopen the app, it's possible that the session did not time out and the message won't be displayed. If you use manual session tracking, the message won't be displayed unless you track a `session_start` event yourself.

- When an event triggers a reload of in-app messages (for example, because the cache is older than 30 minutes), the reload must finish within 3 seconds of the event. Otherwise, the SDK doesn't show a message for that event. This applies to both the catalog and the full fetch.

- The SDK can show an in-app message only after it loads the message, including its images. How the SDK gets the content depends on `inAppMessagesOfflineEnabled`:
  - By default, the SDK requests the content when an event triggers the message. The content and images must be ready within 10 seconds of the event. On a slow connection, this may not happen, and the SDK doesn't show the message. For details, see [Catalog loading and delivery](#catalog-loading-and-delivery).
  - If `inAppMessagesOfflineEnabled` is `true`, the content comes from the local cache. The SDK loads the cache together with the messages' images and fonts. Without a network connection, the SDK can show messages only for 30 minutes after the last successful load.

- If a message isn't loaded in time, the SDK doesn't show it for that event. Once the message is loaded, the SDK shows it the next time it tracks the trigger event. For example, if a `session_start` event triggers an in-app message but loading the message times out, the SDK shows the message the next time it tracks a `session_start` event.

- Image downloads are limited to 10 seconds per image. If an in-app message contains a large image that cannot be downloaded within this time limit, the in-app message will not be displayed. For an HTML in-app message that contains multiple images, this restriction applies per image, but failure of any image download will prevent this HTML in-app message from being displayed.

### In-app message shows incorrect image

- To reduce the number of API calls and fetching time of in-app messages, the SDK caches the images contained in messages. Once the SDK downloads an image, an image with the same URL may not be downloaded again. If a message contains a new image with the same URL as a previously used image, the previous image is displayed since it was already cached. For this reason, we recommend always using different URLs for different images.

### In-app message actions not tracked

- If you have implemented a custom listener for `inAppMessageAction`, the SDK only tracks actions automatically if `trackActions` is `true`. If `trackActions` is `false`, you must manually track the actions. Refer to [Customize in-app message actions](#customize-in-app-message-actions) above for details.

### Log messages

While troubleshooting in-app message issues, you can follow the process of requesting, receiving, preloading, and displaying in-app messages through the information logged by the SDK at verbose log level.

Please refer to the [Android](https://documentation.bloomreach.com/engagement/docs/android-sdk-in-app-messages#log-messages) and [iOS](https://documentation.bloomreach.com/engagement/docs/ios-sdk-in-app-messages#log-messages) documentation for the relevant log messages for each platform.
