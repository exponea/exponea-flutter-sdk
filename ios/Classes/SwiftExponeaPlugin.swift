import Flutter
import UIKit
import ExponeaSDK
import UserNotifications
import Foundation
import WebKit

private let channelName = "com.exponea"
private let openedPushStreamName = "\(channelName)/opened_push"
private let receivedPushStreamName = "\(channelName)/received_push"
private let inAppMessagesStreamName = "\(channelName)/in_app_messages"
private let segmentationDataStreamName = "\(channelName)/segmentation_data"
private let sdkAuthStreamName = "\(channelName)/sdk_auth"

enum METHOD_NAME: String {
    case methodConfigure = "configure"
    case methodIsConfigured = "isConfigured"
    case methodGetCustomerCookie = "getCustomerCookie"
    case methodIdentifyCustomer = "identifyCustomer"
    case methodSetSdkAuthToken = "setSdkAuthToken"
    case methodAnonymize = "anonymize"
    case methodGetDefaultProperties = "getDefaultProperties"
    case methodSetDefaultProperties = "setDefaultProperties"
    case methodFlush = "flush"
    case methodGetFlushMode = "getFlushMode"
    case methodSetFlushMode = "setFlushMode"
    case methodGetFlushPeriod = "getFlushPeriod"
    case methodSetFlushPeriod = "setFlushPeriod"
    case methodTrackEvent = "trackEvent"
    case methodTrackSessionStart = "trackSessionStart"
    case methodTrackSessionEnd = "trackSessionEnd"
    case methodFetchConsents = "fetchConsents"
    case methodFetchRecommendations = "fetchRecommendations"
    case methodGetLogLevel = "getLogLevel"
    case methodSetLogLevel = "setLogLevel"
    case methodCheckPushSetup = "checkPushSetup"
    case methodRequestPushAuthorization = "requestPushAuthorization"
    case setAppInboxProvider = "setAppInboxProvider"
    case trackAppInboxOpened = "trackAppInboxOpened"
    case trackAppInboxOpenedWithoutTrackingConsent = "trackAppInboxOpenedWithoutTrackingConsent"
    case trackAppInboxClick = "trackAppInboxClick"
    case trackAppInboxClickWithoutTrackingConsent = "trackAppInboxClickWithoutTrackingConsent"
    case markAppInboxAsRead = "markAppInboxAsRead"
    case fetchAppInbox = "fetchAppInbox"
    case fetchAppInboxItem = "fetchAppInboxItem"
    case trackInAppContentBlockClick = "trackInAppContentBlockClick"
    case trackInAppContentBlockClickWithoutTrackingConsent = "trackInAppContentBlockClickWithoutTrackingConsent"
    case trackInAppContentBlockClose = "trackInAppContentBlockClose"
    case trackInAppContentBlockCloseWithoutTrackingConsent = "trackInAppContentBlockCloseWithoutTrackingConsent"
    case trackInAppContentBlockShown = "trackInAppContentBlockShown"
    case trackInAppContentBlockShownWithoutTrackingConsent = "trackInAppContentBlockShownWithoutTrackingConsent"
    case trackInAppContentBlockError = "trackInAppContentBlockError"
    case trackInAppContentBlockErrorWithoutTrackingConsent = "trackInAppContentBlockErrorWithoutTrackingConsent"
    case setInAppMessageActionHandler = "setInAppMessageActionHandler"
    case trackInAppMessageClick = "trackInAppMessageClick"
    case trackInAppMessageClickWithoutTrackingConsent = "trackInAppMessageClickWithoutTrackingConsent"
    case trackInAppMessageClose = "trackInAppMessageClose"
    case trackInAppMessageCloseWithoutTrackingConsent = "trackInAppMessageCloseWithoutTrackingConsent"
    case trackPaymentEvent = "trackPaymentEvent"
    case trackPushToken = "trackPushToken"
    case handlePushToken = "handlePushToken"
    case trackClickedPush = "trackClickedPush"
    case trackClickedPushWithoutTrackingConsent = "trackClickedPushWithoutTrackingConsent"
    case trackDeliveredPush = "trackDeliveredPush"
    case trackDeliveredPushWithoutTrackingConsent = "trackDeliveredPushWithoutTrackingConsent"
    case isBloomreachNotification = "isBloomreachNotification"
    case handleCampaignClick = "handleCampaignClick"
    case handlePushNotificationOpened = "handlePushNotificationOpened"
    case handlePushNotificationOpenedWithoutTrackingConsent = "handlePushNotificationOpenedWithoutTrackingConsent"
    case getSegments = "getSegments"
    case registerSegmentationDataStream = "registerSegmentationDataStream"
    case unregisterSegmentationDataStream = "unregisterSegmentationDataStream"
    case methodStopIntegration = "stopIntegration"
    case methodClearLocalCustomerData = "clearLocalCustomerData"
    case methodInAppContentBlocksControllerPrefetch = "inAppContentBlocksControllerPrefetch"
    case methodInAppContentBlocksControllerAvailability = "inAppContentBlocksControllerAvailability"
    case methodInAppContentBlocksControllerInvalidate = "inAppContentBlocksControllerInvalidate"
}


private let defaultFlushPeriod = 5 * 60 // 5 minutes

private let errorCode = "ExponeaPlugin"

// This protocol is queried using reflection by native iOS SDK to see if it's run by Flutter SDK
@objc(IsExponeaFlutterSDK)
protocol IsExponeaFlutterSDK {
}

@objc(ExponeaFlutterVersion)
public class ExponeaFlutterVersion: NSObject, ExponeaVersionProvider {
    required public override init() { }
    public func getVersion() -> String {
        "3.1.0"
    }
}

public class FluffViewFactory: NSObject, FlutterPlatformViewFactory {
    public func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
        FluffView(frame: frame, viewId: viewId)
    }
}

public class FluffView: NSObject, FlutterPlatformView {
    public func view() -> UIView {ExponeaSDK.Exponea.shared.getAppInboxButton()
    }
    
    let frame: CGRect
    let viewId: Int64
    
    init(frame: CGRect, viewId: Int64) {
        self.frame = frame
        self.viewId = viewId
    }
}

public class FlutterInAppContentBlockPlaceholderFactory: NSObject, FlutterPlatformViewFactory {
    private var messenger: FlutterBinaryMessenger
    
    init(messenger: FlutterBinaryMessenger) {
        self.messenger = messenger
        super.init()
    }
    
    public func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
        guard let data = args as? NSDictionary,
              let placeholderId: String = try? data.getRequiredSafely(property: "placeholderId"),
              let overrideDefaultBehavior: Bool = try? data.getRequiredSafely(property: "overrideDefaultBehavior") else {
            ExponeaSDK.Exponea.logger.log(.error, message: "Unable to parse placeholder identifier.")
            return FlutterInAppContentBlockPlaceholder(
                frame: frame,
                viewIdentifier: viewId,
                placeholderIdentifier: "",
                overrideDefaultBehavior: false,
                inAppContentBlockPlaceholderView: nil,
                binaryMessenger: messenger)
        }
        let inAppContentBlockPlaceholder = StaticInAppContentBlockView(placeholder: placeholderId, deferredLoad: true)
        return FlutterInAppContentBlockPlaceholder(
            frame: frame,
            viewIdentifier: viewId,
            placeholderIdentifier: placeholderId,
            overrideDefaultBehavior: overrideDefaultBehavior,
            inAppContentBlockPlaceholderView: inAppContentBlockPlaceholder,
            binaryMessenger: messenger)
    }
    
    public func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
        return FlutterStandardMessageCodec.sharedInstance()
    }
}

public class FlutterInAppContentBlockPlaceholder: NSObject, FlutterPlatformView {
    
    private let channelName = "com.exponea/InAppContentBlockPlaceholder"
    private let methodOnInAppContentBlockEvent = "onInAppContentBlockEvent"
    
    private let inAppContentBlockPlaceholder: StaticInAppContentBlockView?
    private let placeholderId: String
    private let overrideDefaultBehavior: Bool
    private var channel: FlutterMethodChannel?
    
    init(
        frame: CGRect,
        viewIdentifier viewId: Int64,
        placeholderIdentifier placeholderId: String,
        overrideDefaultBehavior: Bool,
        inAppContentBlockPlaceholderView inAppContentBlockPlaceholder: StaticInAppContentBlockView?,
        binaryMessenger messenger: FlutterBinaryMessenger?
    ) {
        self.inAppContentBlockPlaceholder = inAppContentBlockPlaceholder
        self.placeholderId = placeholderId
        self.overrideDefaultBehavior = overrideDefaultBehavior
        super.init()
        
        if let inAppContentBlockPlaceholder,
            let messenger {
            channel = FlutterMethodChannel(name: "\(channelName)/\(viewId)", binaryMessenger: messenger)
            guard let channel else { return }
            
            let origBehaviour = inAppContentBlockPlaceholder.behaviourCallback
            inAppContentBlockPlaceholder.behaviourCallback = CustomInAppContentBlockCallback(originalBehaviour: origBehaviour, overrideOriginalBehaviour: overrideDefaultBehavior, channel: channel)
            inAppContentBlockPlaceholder.heightCompletion = { [weak self] height in
                self?.sendHeightUpdate(height)
            }
            inAppContentBlockPlaceholder.reload()
        }
    }
    
    private func sendHeightUpdate(_ height: Int) {
        let payload: [String: Any] = [
            "eventType": "onHeightUpdate",
            "placeholderId": placeholderId,
            "height": height
        ]
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.channel?.invokeMethod(self.methodOnInAppContentBlockEvent, arguments: payload)
        }
    }
    
    public func view() -> UIView {
        return inAppContentBlockPlaceholder ?? UIView()
    }
}

public class CustomInAppContentBlockCallback: InAppContentBlockCallbackType {

    private let originalBehaviour: InAppContentBlockCallbackType
    private let overrideOriginalBehaviour: Bool
    
    private let channel: FlutterMethodChannel
    private let methodOnInAppContentBlockEvent = "onInAppContentBlockEvent"
    
    init(originalBehaviour: InAppContentBlockCallbackType, overrideOriginalBehaviour: Bool, channel: FlutterMethodChannel) {
        self.originalBehaviour = originalBehaviour
        self.overrideOriginalBehaviour = overrideOriginalBehaviour
        self.channel = channel
    }
    
    public func onMessageShown(placeholderId: String, contentBlock: ExponeaSDK.InAppContentBlockResponse) {
        if !overrideOriginalBehaviour {
            originalBehaviour.onMessageShown(placeholderId: placeholderId, contentBlock: contentBlock)
        }
        let payload: [String: Any?] = [
            "eventType": "onMessageShown",
            "placeholderId": placeholderId,
            "contentBlock": try? String(data: JSONEncoder().encode(contentBlock), encoding: .utf8),
        ]
        invokeMethod(method: methodOnInAppContentBlockEvent, arguments: payload)
    }
    
    public func onNoMessageFound(placeholderId: String) {
        if !overrideOriginalBehaviour {
            originalBehaviour.onNoMessageFound(placeholderId: placeholderId)
        }
        let payload: [String: Any?] = [
            "eventType": "onNoMessageFound",
            "placeholderId": placeholderId
        ]
        invokeMethod(method: methodOnInAppContentBlockEvent, arguments: payload)
    }
    
    public func onError(placeholderId: String, contentBlock: ExponeaSDK.InAppContentBlockResponse?, errorMessage: String) {
        if !overrideOriginalBehaviour {
            originalBehaviour.onError(placeholderId: placeholderId, contentBlock: contentBlock, errorMessage: errorMessage)
        }
        let payload: [String: Any?] = [
            "eventType": "onError",
            "placeholderId": placeholderId,
            "contentBlock": try? String(data: JSONEncoder().encode(contentBlock), encoding: .utf8),
            "errorMessage": errorMessage
        ]
        invokeMethod(method: methodOnInAppContentBlockEvent, arguments: payload)
    }
    
    public func onCloseClicked(placeholderId: String, contentBlock: ExponeaSDK.InAppContentBlockResponse) {
        if !overrideOriginalBehaviour {
            originalBehaviour.onCloseClicked(placeholderId: placeholderId, contentBlock: contentBlock)
        }
        let payload: [String: Any?] = [
            "eventType": "onCloseClicked",
            "placeholderId": placeholderId,
            "contentBlock": try? String(data: JSONEncoder().encode(contentBlock), encoding: .utf8),
        ]
        invokeMethod(method: methodOnInAppContentBlockEvent, arguments: payload)
    }
    
    public func onActionClicked(placeholderId: String, contentBlock: ExponeaSDK.InAppContentBlockResponse, action: ExponeaSDK.InAppContentBlockAction) {
        if !overrideOriginalBehaviour {
            originalBehaviour.onActionClicked(placeholderId: placeholderId, contentBlock: contentBlock, action: action)
        }
        let payload: [String: Any?] = [
            "eventType": "onActionClicked",
            "placeholderId": placeholderId,
            "contentBlock": try? String(data: JSONEncoder().encode(contentBlock), encoding: .utf8),
            "action": try? InAppContentBlockActionCoder.encode(action)
        ]
        invokeMethod(method: methodOnInAppContentBlockEvent, arguments: payload)
    }

    public func onActionClickedSafari(placeholderId: String, contentBlock: ExponeaSDK.InAppContentBlockResponse, action: ExponeaSDK.InAppContentBlockAction) {
        onActionClicked(placeholderId: placeholderId, contentBlock: contentBlock, action: action)
    }

    private func invokeMethod(method: String, arguments: [String: Any?]) {
        DispatchQueue.main.async {
            guard EngineDeliveryGuard.isSafeToDeliver() else { return }
            self.channel.invokeMethod(method, arguments: arguments)
        }
    }
}

public class SwiftExponeaPlugin: NSObject, FlutterPlugin {

    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: channelName, binaryMessenger: registrar.messenger())
        let instance = SwiftExponeaPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)

        let openedPushEventChannel = FlutterEventChannel(name: openedPushStreamName, binaryMessenger: registrar.messenger())
        openedPushEventChannel.setStreamHandler(OpenedPushStreamHandler.newInstance())

        let receivedPushEventChannel = FlutterEventChannel(name: receivedPushStreamName, binaryMessenger: registrar.messenger())
        receivedPushEventChannel.setStreamHandler(ReceivedPushStreamHandler.newInstance())
        
        let inAppMessagesChannel = FlutterEventChannel(name: inAppMessagesStreamName, binaryMessenger: registrar.messenger())
        inAppMessagesChannel.setStreamHandler(InAppMessageActionStreamHandler.currentInstance)

        let segmentationDataChannel = FlutterEventChannel(name: segmentationDataStreamName, binaryMessenger: registrar.messenger())
        segmentationDataChannel.setStreamHandler(SegmentationDataStreamHandler.newInstance())

        let sdkAuthEventChannel = FlutterEventChannel(name: sdkAuthStreamName, binaryMessenger: registrar.messenger())
        sdkAuthEventChannel.setStreamHandler(SdkAuthStreamHandler.newInstance())

        registrar.register(FluffViewFactory(), withId: "FluffView")
        registrar.register(FlutterInAppContentBlockPlaceholderFactory(messenger: registrar.messenger()), withId: "InAppContentBlockPlaceholder")
        registrar.register(FlutterAppInboxDetailViewFactory(), withId: "AppInboxDetailView")
        registrar.register(FlutterAppInboxListViewFactory(messenger: registrar.messenger()), withId: "AppInboxListView")
        registrar.register(FlutterInAppContentBlockCarouselFactory(messenger: registrar.messenger()), withId: "InAppContentBlockCarousel")
        // Intentionally kept for apps that have not migrated to UIScene; Flutter recommends plugins
        // remain registered as application delegates even when adopting scene lifecycle.
        registrar.addApplicationDelegate(instance)
        registrar.addSceneDelegate(instance)
    }

    lazy var exponeaInstance: ExponeaType = ExponeaSDK.Exponea.shared
    var segmentationDataCallbacks: [FlutterSegmentationDataCallback] = []

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let method = METHOD_NAME(rawValue: call.method) else {
            let error = FlutterError(code: errorCode, message: "\(call.method) is not supported by iOS", details: nil)
            result(error)
            return
        }
        switch method {
        case .methodConfigure:
            configure(call.arguments, with: result)
        case .methodIsConfigured:
            isConfigured(with: result)
        case .methodGetCustomerCookie:
            getCustomerCookie(with: result)
        case .methodIdentifyCustomer:
            identifyCustomer(call.arguments, with: result)
        case .methodSetSdkAuthToken:
            setSdkAuthToken(call.arguments, with: result)
        case .methodAnonymize:
            anonymize(call.arguments, with: result)
        case .methodGetDefaultProperties:
            getDefaultProperties(with: result)
        case .methodSetDefaultProperties:
            setDefaultProperties(call.arguments, with: result)
        case .methodFlush:
            flush(with: result)
        case .methodGetFlushMode:
            getFlushMode(with: result)
        case .methodSetFlushMode:
            setFlushMode(call.arguments, with: result)
        case .methodGetFlushPeriod:
            getFlushPeriod(with: result)
        case .methodSetFlushPeriod:
            setFlushPeriod(call.arguments, with: result)
        case .methodTrackEvent:
            trackEvent(call.arguments, with: result)
        case .methodTrackSessionStart:
            trackSessionStart(call.arguments, with: result)
        case .methodTrackSessionEnd:
            trackSessionEnd(call.arguments, with: result)
        case .methodFetchConsents:
            fetchConsents(with: result)
        case .methodFetchRecommendations:
            fetchRecommendations(call.arguments, with: result)
        case .methodGetLogLevel:
            getLogLevel(with: result)
        case .methodSetLogLevel:
            setLogLevel(call.arguments, with: result)
        case .methodCheckPushSetup:
            checkPushSetup(with: result)
        case .methodRequestPushAuthorization:
            requestPushAuthorization(with: result)
        case .setAppInboxProvider:
            setupAppInbox(call.arguments, with: result)
        case .trackAppInboxOpened:
            trackAppInboxOpened(call.arguments, with: result)
        case .trackAppInboxOpenedWithoutTrackingConsent:
            trackAppInboxOpenedWithoutTrackingConsent(call.arguments, with: result)
        case .trackAppInboxClick:
            trackAppInboxClick(call.arguments, with: result)
        case .trackAppInboxClickWithoutTrackingConsent:
            trackAppInboxClickWithoutTrackingConsent(call.arguments, with: result)
        case .markAppInboxAsRead:
            markAppInboxAsRead(call.arguments, with: result)
        case .fetchAppInbox:
            fetchAppInbox(with: result)
        case .fetchAppInboxItem:
            fetchAppInboxItem(call.arguments, with: result)
        case .trackInAppContentBlockClick:
            trackInAppContentBlockClick(call.arguments, with: result)
        case .trackInAppContentBlockClickWithoutTrackingConsent:
            trackInAppContentBlockClickWithoutTrackingConsent(call.arguments, with: result)
        case .trackInAppContentBlockClose:
            trackInAppContentBlockClose(call.arguments, with: result)
        case .trackInAppContentBlockCloseWithoutTrackingConsent:
            trackInAppContentBlockCloseWithoutTrackingConsent(call.arguments, with: result)
        case .trackInAppContentBlockShown:
            trackInAppContentBlockShown(call.arguments, with: result)
        case .trackInAppContentBlockShownWithoutTrackingConsent:
            trackInAppContentBlockShownWithoutTrackingConsent(call.arguments, with: result)
        case .trackInAppContentBlockError:
            trackInAppContentBlockError(call.arguments, with: result)
        case .trackInAppContentBlockErrorWithoutTrackingConsent:
            trackInAppContentBlockErrorWithoutTrackingConsent(call.arguments, with: result)
        case .setInAppMessageActionHandler:
            setInAppMessageActionHandler(call.arguments, with: result)
        case .trackInAppMessageClick:
            trackInAppMessageClick(call.arguments, with: result)
        case .trackInAppMessageClickWithoutTrackingConsent:
            trackInAppMessageClickWithoutTrackingConsent(call.arguments, with: result)
        case .trackInAppMessageClose:
            trackInAppMessageClose(call.arguments, with: result)
        case .trackInAppMessageCloseWithoutTrackingConsent:
            trackInAppMessageCloseWithoutTrackingConsent(call.arguments, with: result)
        case .trackPaymentEvent:
            trackPaymentEvent(call.arguments, with: result)
        case .trackPushToken:
            trackPushToken(call.arguments, with: result)
        case .handlePushToken:
            handlePushToken(call.arguments, with: result)
        case .trackClickedPush:
            trackClickedPush(call.arguments, with: result)
        case .trackClickedPushWithoutTrackingConsent:
            trackClickedPushWithoutTrackingConsent(call.arguments, with: result)
        case .trackDeliveredPush:
            trackDeliveredPush(call.arguments, with: result)
        case .trackDeliveredPushWithoutTrackingConsent:
            trackDeliveredPushWithoutTrackingConsent(call.arguments, with: result)
        case .isBloomreachNotification:
            isBloomreachNotification(call.arguments, with: result)
        case .handleCampaignClick:
            handleCampaignClick(call.arguments, with: result)
        case .handlePushNotificationOpened:
            handlePushNotificationOpened(call.arguments, with: result)
        case .handlePushNotificationOpenedWithoutTrackingConsent:
            handlePushNotificationOpenedWithoutTrackingConsent(call.arguments, with: result)
        case .getSegments:
            getSegments(call.arguments, with: result)
        case .registerSegmentationDataStream:
            registerSegmentationDataStream(call.arguments, with: result)
        case .unregisterSegmentationDataStream:
            unregisterSegmentationDataStream(call.arguments, with: result)
        case .methodStopIntegration:
            stopIntegration(with: result)
        case .methodClearLocalCustomerData:
            clearLocalCustomerData(call.arguments, with: result)
        case .methodInAppContentBlocksControllerPrefetch:
            RuntimeInAppContentBlockControllerBridge.prefetch(
                controller: exponeaInstance.inAppContentBlocksController,
                arguments: call.arguments,
                result: result
            )
        case .methodInAppContentBlocksControllerAvailability:
            RuntimeInAppContentBlockControllerBridge.availability(
                controller: exponeaInstance.inAppContentBlocksController,
                arguments: call.arguments,
                result: result
            )
        case .methodInAppContentBlocksControllerInvalidate:
            RuntimeInAppContentBlockControllerBridge.invalidate(
                controller: exponeaInstance.inAppContentBlocksController,
                arguments: call.arguments,
                result: result
            )
        }
    }
    
    private func trackAppInboxOpened(_ args: Any?, with result: @escaping FlutterResult) {
        guard requireConfigured(with: result) else { return }
        do {
            guard let data = args as? NSDictionary,
                  let messageId: String = try data.getRequiredSafely(property: "id") else {
                result(FlutterError(
                    code: errorCode,
                    message: "AppInbox message data are invalid. See logs", details: "no ID"
                ))
                return
            }
            // we need to fetch native MessageItem; method needs syncToken and customerIds to be fetched
            exponeaInstance.fetchAppInboxItem(messageId) { nativeMessageResult in
                switch nativeMessageResult {
                case .success(let nativeMessage):
                    self.exponeaInstance.trackAppInboxOpened(message: nativeMessage)
                    result(nil)
                case .failure(let error):
                    let error = FlutterError(code: errorCode, message: error.localizedDescription, details: nil)
                    result(error)
                }
            }
        } catch {
            let error = FlutterError(code: errorCode, message: error.localizedDescription, details: nil)
            result(error)
        }
    }
    
    private func trackAppInboxOpenedWithoutTrackingConsent(_ args: Any?, with result: @escaping FlutterResult) {
        guard requireConfigured(with: result) else { return }
        do {
            guard let data = args as? NSDictionary,
                  let messageId: String = try data.getRequiredSafely(property: "id") else {
                result(FlutterError(
                    code: errorCode,
                    message: "AppInbox message data are invalid. See logs", details: "no ID"
                ))
                return
            }
            // we need to fetch native MessageItem; method needs syncToken and customerIds to be fetched
            exponeaInstance.fetchAppInboxItem(messageId) { nativeMessageResult in
                switch nativeMessageResult {
                case .success(let nativeMessage):
                    self.exponeaInstance.trackAppInboxOpenedWithoutTrackingConsent(message: nativeMessage)
                    result(nil)
                case .failure(let error):
                    let error = FlutterError(code: errorCode, message: error.localizedDescription, details: nil)
                    result(error)
                }
            }
        } catch {
            let error = FlutterError(code: errorCode, message: error.localizedDescription, details: nil)
            result(error)
        }
    }
    
    private func trackAppInboxClick(_ args: Any?, with result: @escaping FlutterResult) {
        guard requireConfigured(with: result) else { return }
        do {
            guard let data = args as? NSDictionary,
                  let messageData: NSDictionary = try? data.getRequiredSafely(property: "message"),
                  let messageId: String = try messageData.getRequiredSafely(property: "id"),
                  let actionData: NSDictionary = try? data.getRequiredSafely(property: "action") else {
                result(FlutterError(
                    code: errorCode,
                    message: "AppInbox message data are invalid. See logs", details: "no message or action"
                ))
                return
            }
            // we need to fetch native MessageItem; method needs syncToken and customerIds to be fetched
            exponeaInstance.fetchAppInboxItem(messageId) { nativeMessageResult in
                switch nativeMessageResult {
                case .success(let nativeMessage):
                    do {
                        let action = MessageItemAction(
                            action: try actionData.getOptionalSafely(property: "action"),
                            title: try actionData.getOptionalSafely(property: "title"),
                            url: try actionData.getOptionalSafely(property: "url")
                        )
                        self.exponeaInstance.trackAppInboxClick(action: action, message: nativeMessage)
                        result(nil)
                    } catch {
                        let error = FlutterError(code: errorCode, message: error.localizedDescription, details: nil)
                        result(error)
                    }
                case .failure(let error):
                    let error = FlutterError(code: errorCode, message: error.localizedDescription, details: nil)
                    result(error)
                }
            }
        } catch {
            let error = FlutterError(code: errorCode, message: error.localizedDescription, details: nil)
            result(error)
        }
    }
    
    private func trackAppInboxClickWithoutTrackingConsent(_ args: Any?, with result: @escaping FlutterResult) {
        guard requireConfigured(with: result) else { return }
        do {
            guard let data = args as? NSDictionary,
                  let messageData: NSDictionary = try? data.getRequiredSafely(property: "message"),
                  let messageId: String = try messageData.getRequiredSafely(property: "id"),
                  let actionData: NSDictionary = try? data.getRequiredSafely(property: "action") else {
                result(FlutterError(
                    code: errorCode,
                    message: "AppInbox message data are invalid. See logs", details: "no message or action"
                ))
                return
            }
            // we need to fetch native MessageItem; method needs syncToken and customerIds to be fetched
            exponeaInstance.fetchAppInboxItem(messageId) { nativeMessageResult in
                switch nativeMessageResult {
                case .success(let nativeMessage):
                    do {
                        let action = MessageItemAction(
                            action: try actionData.getOptionalSafely(property: "action"),
                            title: try actionData.getOptionalSafely(property: "title"),
                            url: try actionData.getOptionalSafely(property: "url")
                        )
                        self.exponeaInstance.trackAppInboxClickWithoutTrackingConsent(action: action, message: nativeMessage)
                        result(nil)
                    } catch {
                        let error = FlutterError(code: errorCode, message: error.localizedDescription, details: nil)
                        result(error)
                    }
                case .failure(let error):
                    let error = FlutterError(code: errorCode, message: error.localizedDescription, details: nil)
                    result(error)
                }
            }
        } catch {
            let error = FlutterError(code: errorCode, message: error.localizedDescription, details: nil)
            result(error)
        }
    }
    
    private func markAppInboxAsRead(_ args: Any?, with result: @escaping FlutterResult) {
        guard requireConfigured(with: result) else { return }
        do {
            guard let data = args as? NSDictionary,
                  let messageId: String = try data.getRequiredSafely(property: "id") else {
                result(FlutterError(
                    code: errorCode,
                    message: "AppInbox message data are invalid. See logs", details: "no ID"
                ))
                return
            }
            exponeaInstance.fetchAppInboxItem(messageId) { nativeMessageResult in
                switch nativeMessageResult {
                case .success(let nativeMessage):
                    // we need to fetch native MessageItem; method needs syncToken and customerIds to be fetched
                    self.exponeaInstance.markAppInboxAsRead(nativeMessage) { marked in
                        result(marked)
                    }
                case .failure(let error):
                    let error = FlutterError(code: errorCode, message: error.localizedDescription, details: nil)
                    result(error)
                }
            }
        } catch {
            let error = FlutterError(code: errorCode, message: error.localizedDescription, details: nil)
            result(error)
        }
    }
    
    private func fetchAppInbox(with result: @escaping FlutterResult) {
        guard requireConfigured(with: result) else { return }
        exponeaInstance.fetchAppInbox { fetchResult in
            switch fetchResult {
            case .success(let response):
                do {
                    let outData: [[String: Any?]] = try response.map({ item in
                        try AppInboxCoder.encode(item)
                    })
                    result(outData)
                } catch {
                    let error = FlutterError(code: errorCode, message: error.localizedDescription, details: nil)
                    result(error)
                }
            case .failure(let error):
                let error = FlutterError(code: errorCode, message: error.localizedDescription, details: nil)
                result(error)
            }
        }
    }
    
    private func fetchAppInboxItem(_ args: Any?, with result: @escaping FlutterResult) {
        guard requireConfigured(with: result) else { return }
        guard let messageId = args as? String else {
            result(FlutterError(
                code: errorCode,
                message: "AppInbox message ID is invalid. See logs", details: "no ID"
            ))
            return
        }
        exponeaInstance.fetchAppInboxItem(messageId) { fetchResult in
            switch fetchResult {
            case .success(let message):
                do {
                    result(try AppInboxCoder.encode(message))
                } catch {
                    let error = FlutterError(code: errorCode, message: error.localizedDescription, details: nil)
                    result(error)
                }
            case .failure(let error):
                let error = FlutterError(code: errorCode, message: error.localizedDescription, details: nil)
                result(error)
            }
        }
    }
    
    private func trackInAppContentBlockClick(_ args: Any?, with result: @escaping FlutterResult) {
        guard requireConfigured(with: result) else { return }
        guard let data = args as? NSDictionary,
              let placeholderId: String = try? data.getRequiredSafely(property: "placeholderId"),
              let contentBlocString: String = try? data.getRequiredSafely(property: "contentBlock"),
              let contentBlockData: Data = contentBlocString.data(using: .utf8),
              let message: InAppContentBlockResponse = try? JSONDecoder().decode(InAppContentBlockResponse.self, from: contentBlockData),
              let actionData: [String : Any?] = try? data.getRequiredSafely(property: "action"),
              let action: InAppContentBlockAction = try? InAppContentBlockActionCoder.decode(actionData)
        else {
            result(FlutterError(
                code: errorCode,
                message: "In-app content block data are invalid. See logs", details: "no placeholderId, contentBlock or action"
            ))
            return
        }
        exponeaInstance.trackInAppContentBlockClick(placeholderId: placeholderId, action: action, message: message)
    }
    
    private func trackInAppContentBlockClickWithoutTrackingConsent(_ args: Any?, with result: @escaping FlutterResult) {
        guard requireConfigured(with: result) else { return }
        guard let data = args as? NSDictionary,
              let placeholderId: String = try? data.getRequiredSafely(property: "placeholderId"),
              let contentBlocString: String = try? data.getRequiredSafely(property: "contentBlock"),
              let contentBlockData: Data = contentBlocString.data(using: .utf8),
              let message: InAppContentBlockResponse = try? JSONDecoder().decode(InAppContentBlockResponse.self, from: contentBlockData),
              let actionData: [String : Any?] = try? data.getRequiredSafely(property: "action"),
              let action: InAppContentBlockAction = try? InAppContentBlockActionCoder.decode(actionData)
        else {
            result(FlutterError(
                code: errorCode,
                message: "In-app content block data are invalid. See logs", details: "no placeholderId, contentBlock or action"
            ))
            return
        }
        exponeaInstance.trackInAppContentBlockClickWithoutTrackingConsent(placeholderId: placeholderId, action: action, message: message)
    }
    
    private func trackInAppContentBlockClose(_ args: Any?, with result: @escaping FlutterResult) {
        guard requireConfigured(with: result) else { return }
        guard let data = args as? NSDictionary,
              let placeholderId: String = try? data.getRequiredSafely(property: "placeholderId"),
              let contentBlocString: String = try? data.getRequiredSafely(property: "contentBlock"),
              let contentBlockData: Data = contentBlocString.data(using: .utf8),
              let message: InAppContentBlockResponse = try? JSONDecoder().decode(InAppContentBlockResponse.self, from: contentBlockData)
        else {
            result(FlutterError(
                code: errorCode,
                message: "In-app content block data are invalid. See logs", details: "no placeholderId or contentBlock"
            ))
            return
        }
        exponeaInstance.trackInAppContentBlockClose(placeholderId: placeholderId, message: message)
    }
    
    private func trackInAppContentBlockCloseWithoutTrackingConsent(_ args: Any?, with result: @escaping FlutterResult) {
        guard requireConfigured(with: result) else { return }
        guard let data = args as? NSDictionary,
              let placeholderId: String = try? data.getRequiredSafely(property: "placeholderId"),
              let contentBlocString: String = try? data.getRequiredSafely(property: "contentBlock"),
              let contentBlockData: Data = contentBlocString.data(using: .utf8),
              let message: InAppContentBlockResponse = try? JSONDecoder().decode(InAppContentBlockResponse.self, from: contentBlockData)
        else {
            result(FlutterError(
                code: errorCode,
                message: "In-app content block data are invalid. See logs", details: "no placeholderId or contentBlock"
            ))
            return
        }
        exponeaInstance.trackInAppContentBlockCloseWithoutTrackingConsent(placeholderId: placeholderId, message: message)
    }
    
    private func trackInAppContentBlockShown(_ args: Any?, with result: @escaping FlutterResult) {
        guard requireConfigured(with: result) else { return }
        guard let data = args as? NSDictionary,
              let placeholderId: String = try? data.getRequiredSafely(property: "placeholderId"),
              let contentBlocString: String = try? data.getRequiredSafely(property: "contentBlock"),
              let contentBlockData: Data = contentBlocString.data(using: .utf8),
              let message: InAppContentBlockResponse = try? JSONDecoder().decode(InAppContentBlockResponse.self, from: contentBlockData)
        else {
            result(FlutterError(
                code: errorCode,
                message: "In-app content block data are invalid. See logs", details: "no placeholderId or contentBlock"
            ))
            return
        }
        exponeaInstance.trackInAppContentBlockShown(placeholderId: placeholderId, message: message)
       
    }
    
    private func trackInAppContentBlockShownWithoutTrackingConsent(_ args: Any?, with result: @escaping FlutterResult) {
        guard requireConfigured(with: result) else { return }
        guard let data = args as? NSDictionary,
              let placeholderId: String = try? data.getRequiredSafely(property: "placeholderId"),
              let contentBlocString: String = try? data.getRequiredSafely(property: "contentBlock"),
              let contentBlockData: Data = contentBlocString.data(using: .utf8),
              let message: InAppContentBlockResponse = try? JSONDecoder().decode(InAppContentBlockResponse.self, from: contentBlockData)
        else {
            result(FlutterError(
                code: errorCode,
                message: "In-app content block data are invalid. See logs", details: "no placeholderId or contentBlock"
            ))
            return
        }
        exponeaInstance.trackInAppContentBlockShownWithoutTrackingConsent(placeholderId: placeholderId, message: message)
    }
    
    private func trackInAppContentBlockError(_ args: Any?, with result: @escaping FlutterResult) {
        guard requireConfigured(with: result) else { return }
        guard let data = args as? NSDictionary,
              let placeholderId: String = try? data.getRequiredSafely(property: "placeholderId"),
              let contentBlocString: String = try? data.getRequiredSafely(property: "contentBlock"),
              let contentBlockData: Data = contentBlocString.data(using: .utf8),
              let message: InAppContentBlockResponse = try? JSONDecoder().decode(InAppContentBlockResponse.self, from: contentBlockData),
              let errorMessage: String = try? data.getRequiredSafely(property: "errorMessage")
        else {
            result(FlutterError(
                code: errorCode,
                message: "In-app content block data are invalid. See logs", details: "no placeholderId, contentBlock or errorMessage"
            ))
            return
        }
        exponeaInstance.trackInAppContentBlockError(placeholderId: placeholderId, message: message, errorMessage: errorMessage)
    }
    
    private func trackInAppContentBlockErrorWithoutTrackingConsent(_ args: Any?, with result: @escaping FlutterResult) {
        guard requireConfigured(with: result) else { return }
        guard let data = args as? NSDictionary,
              let placeholderId: String = try? data.getRequiredSafely(property: "placeholderId"),
              let contentBlocString: String = try? data.getRequiredSafely(property: "contentBlock"),
              let contentBlockData: Data = contentBlocString.data(using: .utf8),
              let message: InAppContentBlockResponse = try? JSONDecoder().decode(InAppContentBlockResponse.self, from: contentBlockData),
              let errorMessage: String = try? data.getRequiredSafely(property: "errorMessage")
        else {
            result(FlutterError(
                code: errorCode,
                message: "In-app content block data are invalid. See logs", details: "no placeholderId, contentBlock or errorMessage"
            ))
            return
        }
        exponeaInstance.trackInAppContentBlockErrorWithoutTrackingConsent(placeholderId: placeholderId, message: message, errorMessage: errorMessage)
    }
    
    private func setInAppMessageActionHandler(_ args: Any?, with result: FlutterResult) {
        guard requireConfigured(with: result) else { return }
        do {
            guard let params = args as? NSDictionary,
                  let overrideDefaultBehavior: Bool = try params.getRequiredSafely(property: "overrideDefaultBehavior"),
                  let trackActions: Bool = try params.getRequiredSafely(property: "trackActions") else {
                result(FlutterError(
                    code: errorCode,
                    message: "Requiered function params missing", details: "no overrideDefaultBehavior or trackActions"
                ))
                return
            }
            InAppMessageActionStreamHandler.currentInstance.overrideDefaultBehavior = overrideDefaultBehavior
            InAppMessageActionStreamHandler.currentInstance.trackActions = trackActions
        } catch {
            let error = FlutterError(code: errorCode, message: error.localizedDescription, details: nil)
            result(error)
        }
    }
    
    private func trackInAppMessageClick(_ args: Any?, with result: FlutterResult) {
        guard requireConfigured(with: result) else { return }
        guard let data = args as? NSDictionary,
              let messageData: [String : Any?] = try? data.getRequiredSafely(property: "message"),
              let message: InAppMessage = try? InAppMessageCoder.decode(messageData),
              let buttonData: NSDictionary = try? data.getRequiredSafely(property: "button"),
              let buttonText: String = try? buttonData.getRequiredSafely(property: "text"),
              let buttonUrl: String = try? buttonData.getRequiredSafely(property: "url") else {
            result(FlutterError(
                code: errorCode,
                message: "In-app message data are invalid. See logs. See logs", details: "no message or button"
            ))
            return
        }
        exponeaInstance.trackInAppMessageClick(message: message, buttonText: buttonText, buttonLink: buttonUrl)
        result(nil)
    }

    private func trackInAppMessageClickWithoutTrackingConsent(_ args: Any?, with result: FlutterResult) {
        guard requireConfigured(with: result) else { return }
        guard let data = args as? NSDictionary,
              let messageData: [String : Any?] = try? data.getRequiredSafely(property: "message"),
              let message: InAppMessage = try? InAppMessageCoder.decode(messageData),
              let buttonData: NSDictionary = try? data.getRequiredSafely(property: "button"),
              let buttonText: String = try? buttonData.getRequiredSafely(property: "text"),
              let buttonUrl: String = try? buttonData.getRequiredSafely(property: "url") else {
            result(FlutterError(
                code: errorCode,
                message: "In-app message data are invalid. See logs. See logs", details: "no message or button"
            ))
            return
        }
        exponeaInstance.trackInAppMessageClickWithoutTrackingConsent(message: message, buttonText: buttonText, buttonLink: buttonUrl)
        result(nil)
    }

    private func trackInAppMessageClose(_ args: Any?, with result: FlutterResult) {
        guard requireConfigured(with: result) else { return }
        guard let data = args as? NSDictionary,
              let messageData: [String : Any?] = try? data.getRequiredSafely(property: "message"),
              let message: InAppMessage = try? InAppMessageCoder.decode(messageData),
              let interaction: Bool = try? data.getRequiredSafely(property: "interaction") else {
            result(FlutterError(
                code: errorCode,
                message: "In-app message data are invalid. See logs. See logs", details: "no message"
            ))
            return
        }
        var buttonText: String? = nil
        let buttonData: NSDictionary? = try? data.getOptionalSafely(property: "button")
        if let buttonData {
             buttonText = try? buttonData.getRequiredSafely(property: "text")
        }
        exponeaInstance.trackInAppMessageClose(message: message, buttonText: buttonText, isUserInteraction: interaction)
        result(nil)
    }

    private func trackInAppMessageCloseWithoutTrackingConsent(_ args: Any?, with result: FlutterResult) {
        guard requireConfigured(with: result) else { return }
        guard let data = args as? NSDictionary,
              let messageData: [String : Any?] = try? data.getRequiredSafely(property: "message"),
              let message: InAppMessage = try? InAppMessageCoder.decode(messageData),
              let interaction: Bool = try? data.getRequiredSafely(property: "interaction") else {
            result(FlutterError(
                code: errorCode,
                message: "In-app message data are invalid. See logs. See logs", details: "no message"
            ))
            return
        }
        var buttonText: String? = nil
        let buttonData: NSDictionary? = try? data.getOptionalSafely(property: "button")
        if let buttonData {
             buttonText = try? buttonData.getRequiredSafely(property: "text")
        }
        exponeaInstance.trackInAppMessageCloseClickWithoutTrackingConsent(message: message, buttonText: buttonText, isUserInteraction: interaction)
        result(nil)
    }

    private func trackPaymentEvent(_ args: Any?, with result: FlutterResult) {
        guard requireConfigured(with: result) else { return }
        guard let data = args as? NSDictionary,
              let purchasedItemData: [String : Any?] = try? data.getRequiredSafely(property: "purchasedItem"),
              let purchasedItemProperties = try? PurchasedItemCoder.mapProperties(purchasedItemData) else {
            result(FlutterError(
                code: errorCode,
                message: "Purchased item data are invalid. See logs. See logs", details: "no purchased item"
            ))
            return
        }
        let timestamp: Double? = try? data.getOptionalSafely(property: "timestamp")
        exponeaInstance.trackPayment(properties: purchasedItemProperties, timestamp: timestamp)
        result(nil)
    }

    private func trackPushToken(_ args: Any?, with result: FlutterResult) {
        guard requireConfigured(with: result) else { return }
        guard let token = args as? String else {
            result(FlutterError(
                code: errorCode,
                message: "Token data are invalid. See logs", details: "no token"
            ))
            return
        }
        exponeaInstance.trackPushToken(token)
        result(nil)
    }

    private func handlePushToken(_ args: Any?, with result: FlutterResult) {
        guard requireConfigured(with: result) else { return }
        guard let token = args as? String else {
            result(FlutterError(
                code: errorCode,
                message: "Token data are invalid. See logs", details: "no token"
            ))
            return
        }
        exponeaInstance.handlePushNotificationToken(token: token)
        result(nil)
    }

    private func trackClickedPush(_ args: Any?, with result: FlutterResult) {
        guard requireConfigured(with: result) else { return }
        guard let data = args as? [String : Any?] else {
            result(FlutterError(
                code: errorCode,
                message: "Push notification data are invalid. See logs.", details: "no data"
            ))
            return
        }
        exponeaInstance.trackPushOpened(with: data)
        result(nil)
    }

    private func trackClickedPushWithoutTrackingConsent(_ args: Any?, with result: FlutterResult) {
        guard requireConfigured(with: result) else { return }
        guard let data = args as? [String : Any?] else {
            result(FlutterError(
                code: errorCode,
                message: "Push notification data are invalid. See logs.", details: "no data"
            ))
            return
        }
        exponeaInstance.trackPushOpenedWithoutTrackingConsent(with: data)
        result(nil)
    }

    private func trackDeliveredPush(_ args: Any?, with result: FlutterResult) {
        guard requireConfigured(with: result) else { return }
        guard let data = args as? [String : Any?] else {
            result(FlutterError(
                code: errorCode,
                message: "Push notification data are invalid. See logs.", details: "no data"
            ))
            return
        }
        exponeaInstance.trackPushReceived(userInfo: data)
        result(nil)
    }

    private func trackDeliveredPushWithoutTrackingConsent(_ args: Any?, with result: FlutterResult) {
        guard requireConfigured(with: result) else { return }
        guard let data = args as? [String : Any?] else {
            result(FlutterError(
                code: errorCode,
                message: "Push notification data are invalid. See logs.", details: "no data"
            ))
            return
        }
        exponeaInstance.trackPushReceivedWithoutTrackingConsent(userInfo: data)
        result(nil)
    }

    private func isBloomreachNotification(_ args: Any?, with result: FlutterResult) {
        guard requireConfigured(with: result) else { return }
        guard let data = args as? [String : Any?] else {
            result(FlutterError(
                code: errorCode,
                message: "Push notification data are invalid. See logs.", details: "no data"
            ))
            return
        }
        result(Exponea.isExponeaNotification(userInfo: data))
    }

    private func handleCampaignClick(_ args: Any?, with result: FlutterResult) {
        guard let data = args as? String,
              let url = URL(string: data) else {
            result(FlutterError(
                code: errorCode,
                message: "Incorrect URL", details: "Incorrect URL"
            ))
            return
        }
        exponeaInstance.trackCampaignClick(url: url, timestamp: Date().timeIntervalSince1970)
        result(nil)
    }

    private func handlePushNotificationOpened(_ args: Any?, with result: FlutterResult) {
        guard requireConfigured(with: result) else { return }
        guard let data = args as? [String : Any?],
              let userInfo = data["attributes"] as? [String: Any] else {
            result(FlutterError(
                code: errorCode,
                message: "Push notification data are invalid. See logs.", details: "no data"
            ))
            return
        }
        let identifier = data["url"] as? String
        exponeaInstance.handlePushNotificationOpened(userInfo: userInfo, actionIdentifier: identifier)
        result(nil)
    }

    private func handlePushNotificationOpenedWithoutTrackingConsent(_ args: Any?, with result: FlutterResult) {
        guard requireConfigured(with: result) else { return }
        guard let data = args as? [String : Any?],
              let userInfo = data["attributes"] as? [String: Any] else {
            result(FlutterError(
                code: errorCode,
                message: "Push notification data are invalid. See logs.", details: "no data"
            ))
            return
        }
        let identifier = data["url"] as? String
        exponeaInstance.handlePushNotificationOpenedWithoutTrackingConsent(userInfo: userInfo, actionIdentifier: identifier)
        result(nil)
    }
    
    private func getSegments(_ args: Any?, with result: @escaping FlutterResult) {
        guard requireConfigured(with: result) else { return }
        guard let params = args as? [String: Any],
              let exposingCategory = params["exposingCategory"] as? String,
              let force = params["force"] as? Bool else {
            result(FlutterError(code: errorCode, message: "Invalid arguments for getSegments", details: nil))
            return
        }
        Exponea.shared.getSegments(force: force, category: .init(type: exposingCategory, data: [])) { segments in
            result(segments.map { return ["id" : $0.id, "segmentation_id" : $0.segmentationId] })
        }

    }
    
    private func registerSegmentationDataStream(_ args: Any?, with result: FlutterResult) {
        guard requireConfigured(with: result) else { return }
        guard let params = args as? [String: Any],
              let exposingCategory = params["exposingCategory"] as? String,
              let includeFirstLoad = params["includeFirstLoad"] as? Bool else {
            result(FlutterError(code: errorCode, message: "Invalid arguments for registerSegmentationDataStream", details: nil))
            return
        }
        let segmentationDataCallback: FlutterSegmentationDataCallback = .init(
            category: .init(type: exposingCategory, data: []),
            includeFirstLoad: includeFirstLoad
        ) { callbackInstance, segments in
            SegmentationDataStreamHandler.handle(
                segmentationData: SegmentationData(
                    instanceId: callbackInstance.instanceId,
                    data: segments
                )
            )
        }
        
        SegmentationManager.shared.addCallback(callbackData: segmentationDataCallback.nativeCallback)
        segmentationDataCallbacks.append(segmentationDataCallback)
        result(segmentationDataCallback.instanceId)

    }
    
    private func unregisterSegmentationDataStream(_ args: Any?, with result: FlutterResult) {
        guard let params = args as? [String: Any],
              let instanceId = params["instanceId"] as? String else {
            result(FlutterError(code: errorCode, message: "Invalid arguments for unregisterSegmentationDataStream", details: nil))
            return
        }
        // Unregistering after the SDK has been stopped (e.g. stream teardown triggered by
        // disposing widgets after stopIntegration) is a no-op rather than an error.
        guard exponeaInstance.isConfigured else {
            segmentationDataCallbacks.removeAll { $0.instanceId == instanceId }
            result(nil)
            return
        }

        if let callbackToRemove = segmentationDataCallbacks.first(where: { $0.instanceId == instanceId }) {
            SegmentationManager.shared.removeCallback(callbackData: callbackToRemove.nativeCallback)
            segmentationDataCallbacks.removeAll { $0.instanceId == instanceId }
            result(nil)
        } else {
            result(FlutterError(code: errorCode, message: "Segmentation data stream with instanceId \(instanceId) not found", details: nil))
        }

    }

    private func setupAppInbox(_ args: Any?, with result: FlutterResult) {
        guard let configMap = args as? NSDictionary,
              let appInboxStyle = try? AppInboxStyleParser(configMap).parse() else {
            result(FlutterError(code: errorCode, message: "Unable to parse AppInboxStyle data", details: nil))
            return
        }
        exponeaInstance.appInboxProvider = StyledAppInboxProvider(appInboxStyle)
        result(nil)
    }

    private func configure(_ args: Any?, with result: FlutterResult) {
        guard !exponeaInstance.isConfigured else {
            // SDK is already running (engine reattach). Rebind the push-notification delegate
            // to this new plugin instance so that push-opened callbacks reach the current
            // engine's stream handlers. pushNotificationsDelegate is a weak reference inside
            // ExponeaSDK, so the previous plugin instance has been deallocated and the property
            // is nil at this point. inAppMessagesDelegate uses a process-level singleton
            // (InAppMessageActionStreamHandler.currentInstance) and does not need rebinding.
            exponeaInstance.pushNotificationsDelegate = self
            result(false)
            return
        }
        do {
            let data = args as! [String:Any?]
            let parser = ConfigurationParser()
            let config = try parser.parseConfig(data)
            let customerIdentity = parser.parseCustomerIdentity(
                data["customerIdentity"] as? [String: Any?]
            )

            if customerIdentity != nil || config.regenerateDeviceIdOnAnonymize == true {
                let nativeConfiguration = try parser.parseConfiguration(config, data: data)
                exponeaInstance.configure(with: nativeConfiguration, authContext: customerIdentity)
                exponeaInstance.flushingMode = .immediate
            } else {
                exponeaInstance.configure(
                    config.integrationConfig,
                    pushNotificationTracking: config.pushNotificationTracking,
                    automaticSessionTracking: config.automaticSessionTracking,
                    defaultProperties: config.defaultProperties,
                    inAppContentBlocksPlaceholders: config.inAppContentBlockPlaceholdersAutoLoad,
                    flushingSetup: config.flushingSetup,
                    allowDefaultCustomerProperties: config.allowDefaultCustomerProperties,
                    advancedAuthEnabled: config.advancedAuthEnabled,
                    manualSessionAutoClose: config.manualSessionAutoClose,
                    applicationID: config.applicationId
                )
            }

            if (!exponeaInstance.isConfigured) {
                result(FlutterError(code: errorCode, message: ExponeaError.configurationError.errorDescription, details: nil))
            } else {
                exponeaInstance.pushNotificationsDelegate = self
                exponeaInstance.inAppMessagesDelegate = InAppMessageActionStreamHandler.currentInstance
                registerSdkAuthErrorHandler()
                result(true)
            }
        } catch {
            let error = FlutterError(code: errorCode, message: error.localizedDescription, details: nil)
            result(error)
        }
    }

    private func isConfigured(with result: FlutterResult) {
        result(exponeaInstance.isConfigured)
    }

    private func getCustomerCookie(with result: FlutterResult) {
        guard requireConfigured(with: result) else { return }
        result(exponeaInstance.customerCookie)
    }

    private func identifyCustomer(_ args: Any?, with result: FlutterResult) {
        guard requireConfigured(with: result) else { return }
        do {
            let data = args as! [String:Any?]
            let parser = ConfigurationParser()
            let identity: ExponeaSDK.CustomerIdentity
            let properties: [String: JSONConvertible]

            if data["customerIds"] != nil {
                guard let parsedIdentity = parser.parseCustomerIdentity(data) else {
                    throw ExponeaDataError.invalidValue(for: "customerIds")
                }
                identity = parsedIdentity
                properties = try parser.parseIdentifyProperties(data["properties"])
            } else {
                let customer = try ExponeaCustomer(data)
                identity = ExponeaSDK.CustomerIdentity(
                    customerIds: customer.ids,
                    jwtToken: nil
                )
                properties = customer.properties
            }

            exponeaInstance.identifyCustomer(
                context: identity,
                properties: properties,
                timestamp: nil
            )
            result(nil)
        } catch {
            let error = FlutterError(code: errorCode, message: error.localizedDescription, details: nil)
            result(error)
        }
    }

    private func setSdkAuthToken(_ args: Any?, with result: FlutterResult) {
        guard requireConfigured(with: result) else { return }
        let data = args as! [String: Any?]
        guard let token = data["token"] as? String else {
            result(FlutterError(
                code: errorCode,
                message: "setSdkAuthToken requires a non-null token.",
                details: nil
            ))
            return
        }
        exponeaInstance.setSdkAuthToken(token)
        result(nil)
    }

    private func registerSdkAuthErrorHandler() {
        exponeaInstance.setJwtErrorHandler { context in
            let customerIds = (context.customerIds ?? [:]).reduce(into: [String: String]()) { result, item in
                result[String(describing: item.key)] = item.value
            }
            let error = SdkAuthError(
                errorCode: SdkAuthErrorReasonMapper.map(context.reason),
                customerIds: customerIds
            )
            _ = SdkAuthStreamHandler.handle(error: error)
        }
    }

    private func anonymize(_ args: Any?, with result: @escaping FlutterResult) {
        guard requireConfigured(with: result) else { return }
        do {
            let data = args as! [String:Any?]
            let parser = ConfigurationParser()
            let change = try parser.parseConfigurationChangePayload(data)
            switch change {
            case .legacy(let configChange):
                if let project = configChange.project {
                    Exponea.shared.anonymize(
                        exponeaIntegrationType: project,
                        exponeaProjectMapping: configChange.mapping
                    ) { result(nil) }
                } else {
                    exponeaInstance.anonymize(completion: { result(nil) })
                }
            case .integration(let integrationConfig, let integrationRouteMap):
                Exponea.shared.anonymize(
                    exponeaIntegrationType: integrationConfig,
                    exponeaProjectMapping: integrationRouteMap
                ) { result(nil) }
            }
        } catch {
            let error = FlutterError(code: errorCode, message: error.localizedDescription, details: nil)
            result(error)
        }
    }

    private func getDefaultProperties(with result: FlutterResult) {
        guard requireConfigured(with: result) else { return }
        result(exponeaInstance.defaultProperties)
    }

    private func setDefaultProperties(_ args: Any?, with result: FlutterResult) {
        guard requireConfigured(with: result) else { return }
        do {
            let data = args as! [String:Any?]
            let props = try JsonDataParser.parse(dictionary: data)
            exponeaInstance.defaultProperties = props
            result(nil)
        } catch {
            let error = FlutterError(code: errorCode, message: error.localizedDescription, details: nil)
            result(error)
        }
    }

    private func flush(with result: @escaping FlutterResult) {
        guard requireConfigured(with: result) else { return }
        Self.awaitFlushCompletion(
            flushOperation: { [weak self] completion in
                guard let self = self else {
                    completion(.error(NSError(
                        domain: "ExponeaPlugin",
                        code: 0,
                        userInfo: [NSLocalizedDescriptionKey: "Plugin deallocated during flush retry."]
                    )))
                    return
                }
                self.exponeaInstance.flushData(completion: completion)
            },
            attemptsRemaining: Self.flushInProgressMaxRetries,
            retryDelay: Self.flushInProgressRetryDelay,
            onComplete: { flushResult in
                DispatchQueue.main.async {
                    switch flushResult {
                    case .success:
                        result(nil)
                    case .flushAlreadyInProgress:
                        result(FlutterError(
                            code: errorCode,
                            message: "Flush already in progress; retry budget exhausted.",
                            details: nil
                        ))
                    case .noInternetConnection:
                        result(FlutterError(
                            code: errorCode,
                            message: "No internet connection while flushing.",
                            details: nil
                        ))
                    case .error(let error):
                        result(FlutterError(
                            code: errorCode,
                            message: error.localizedDescription,
                            details: nil
                        ))
                    }
                }
            }
        )
    }

    internal static let flushInProgressMaxRetries: Int = 20
    internal static let flushInProgressRetryDelay: DispatchTimeInterval = .milliseconds(100)

    internal static func awaitFlushCompletion(
        flushOperation: @escaping (@escaping (FlushResult) -> Void) -> Void,
        attemptsRemaining: Int,
        retryDelay: DispatchTimeInterval,
        onComplete: @escaping (FlushResult) -> Void
    ) {
        flushOperation { flushResult in
            if case .flushAlreadyInProgress = flushResult, attemptsRemaining > 0 {
                DispatchQueue.main.asyncAfter(deadline: .now() + retryDelay) {
                    awaitFlushCompletion(
                        flushOperation: flushOperation,
                        attemptsRemaining: attemptsRemaining - 1,
                        retryDelay: retryDelay,
                        onComplete: onComplete
                    )
                }
                return
            }
            onComplete(flushResult)
        }
    }

    private func getFlushMode(with result: FlutterResult) {
        guard requireConfigured(with: result) else { return }
        let encoder = FlushModeEncoder()
        let mode = encoder.encode(exponeaInstance.flushingMode)
        result(mode)
    }

    private func setFlushMode(_ args: Any?, with result: FlutterResult) {
        guard requireConfigured(with: result) else { return }
        let encoder = FlushModeEncoder()
        do {
            let data = args as! String
            let mode = try encoder.decode(data)
            exponeaInstance.flushingMode = mode
            result(nil)
        } catch {
            let error = FlutterError(code: errorCode, message: error.localizedDescription, details: nil)
            result(error)
        }
    }

    private func getFlushPeriod(with result: FlutterResult) {
        guard requireConfigured(with: result) else { return }
        switch exponeaInstance.flushingMode {
        case .periodic(let period):
            result(period)
        default:
            let error = FlutterError(code: errorCode, message: ExponeaError.flushModeNotPeriodic.localizedDescription, details: nil)
            result(error)
        }
    }

    private func setFlushPeriod(_ args: Any?, with result: FlutterResult) {
        guard requireConfigured(with: result) else { return }
        let period = args as! Int
        switch exponeaInstance.flushingMode {
        case .periodic:
            exponeaInstance.flushingMode = .periodic(period)
            result(nil)
        default:
            let error = FlutterError(code: errorCode, message: ExponeaError.flushModeNotPeriodic.localizedDescription, details: nil)
            result(error)
        }
    }

    private func trackEvent(_ args: Any?, with result: FlutterResult) {
        guard requireConfigured(with: result) else { return }
        do {
            let data = args as! [String:Any?]
            let event = try ExponeaEvent(data)
            exponeaInstance.trackEvent(properties: event.properties, timestamp: event.timestamp, eventType: event.name)
            result(nil)
        } catch {
            let error = FlutterError(code: errorCode, message: error.localizedDescription, details: nil)
            result(error)
        }
    }

    private func trackSessionStart(_ args: Any?, with result: FlutterResult) {
        guard requireConfigured(with: result) else { return }
        let timestamp = args as? Double
        guard timestamp == nil else {
            let error = FlutterError(code: errorCode, message: ExponeaError.notAvailableForPlatform(name: "Setting session start timestamp").localizedDescription, details: nil)
            result(error)
            return
        }
        exponeaInstance.trackSessionStart()
        result(nil)
    }

    private func trackSessionEnd(_ args: Any?, with result: FlutterResult) {
        guard requireConfigured(with: result) else { return }
        let timestamp = args as? Double
        guard timestamp == nil else {
            let error = FlutterError(code: errorCode, message: ExponeaError.notAvailableForPlatform(name: "Setting session start timestamp").localizedDescription, details: nil)
            result(error)
            return
        }
        exponeaInstance.trackSessionEnd()
        result(nil)
    }

    private func fetchConsents(with result: @escaping FlutterResult) {
        guard requireConfigured(with: result) else { return }
        exponeaInstance.fetchConsents { fetchResult in
            switch fetchResult {
            case .success(let response):
                let outData = response.consents.map { ConsentEncoder.encode($0) }
                result(outData)
            case .failure(let error):
                let error = FlutterError(code: errorCode, message: error.localizedDescription, details: nil)
                result(error)
            }
        }
    }

    private func fetchRecommendations(_ args: Any?, with result: @escaping FlutterResult) {
        guard requireConfigured(with: result) else { return }
        do {
            let data = args as! [String:Any?]
            let options = try RecommendationOptionsEncoder.decode(data)
            exponeaInstance.fetchRecommendation(
                with: options,
                completion: {(fetchResult: Result<RecommendationResponse<AllRecommendationData>>) in
                    switch fetchResult {
                    case .success(let response):
                        guard let responseValue = response.value else {
                            let error = FlutterError(code: errorCode, message: ExponeaError.fetchError(description: "Empty result.").localizedDescription, details: nil)
                            result(error)
                            return
                        }
                        do {
                            let outData = try responseValue.map{ try $0.userData.formattedData() }
                            result(outData)
                        } catch {
                            let error = FlutterError(code: errorCode, message: error.localizedDescription, details: nil)
                            result(error)
                        }
                    case .failure(let error):
                        let error = FlutterError(code: errorCode, message: error.localizedDescription, details: nil)
                        result(error)
                    }
                }
            )
        } catch {
            let error = FlutterError(code: errorCode, message: error.localizedDescription, details: nil)
            result(error)
        }
    }

    private func getLogLevel(with result: FlutterResult) {
        guard requireConfigured(with: result) else { return }
        let encoder = LogLevelEncoder()
        let logLevel = encoder.encode(ExponeaSDK.Exponea.logger.logLevel)
        result(logLevel)
    }

    private func setLogLevel(_ args: Any?, with result: FlutterResult) {
        guard requireConfigured(with: result) else { return }
        let encoder = LogLevelEncoder()
        do {
            let data = args as! String
            let logLevel = try encoder.decode(data)
            ExponeaSDK.Exponea.logger.logLevel = logLevel
            result(nil)
        } catch {
            let error = FlutterError(code: "2", message: error.localizedDescription, details: nil)
            result(error)
        }
    }

    private func checkPushSetup(with result: FlutterResult) {
        guard requireNotConfigured(with: result) else { return }
        exponeaInstance.checkPushSetup = true
        result(nil)
    }

    private func requestPushAuthorization(with result: @escaping FlutterResult) {
        guard requireConfigured(with: result) else { return }

        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            DispatchQueue.main.async {
                switch settings.authorizationStatus {
                case .authorized, .provisional:
                    // Preserve original success behavior: register + true
                    UIApplication.shared.registerForRemoteNotifications()
                    result(true)

                case .notDetermined:
                    // Preserve original request flow for first-time prompt
                    center.requestAuthorization(options: [.badge, .alert, .sound]) { granted, _ in
                        DispatchQueue.main.async {
                            if granted {
                                UIApplication.shared.registerForRemoteNotifications()
                            }
                            result(granted)
                        }
                    }

                case .denied:
                    // Preserve original "not granted" behavior
                    result(false)

                case .ephemeral:
                    // Keep bool API semantics aligned with "authorized now"
                    UIApplication.shared.registerForRemoteNotifications()
                    result(true)

                @unknown default:
                    result(false)
                }
            }
        }
    }

    private func requireNotConfigured(with result: FlutterResult) -> Bool {
        guard !exponeaInstance.isConfigured else {
            let error = FlutterError(code: "2", message: ExponeaError.alreadyConfigured.localizedDescription, details: nil)
            result(error)
            return false
        }
        return true
    }

    private func requireConfigured(with result: FlutterResult) -> Bool {
        guard exponeaInstance.isConfigured else {
            let error = FlutterError(code: errorCode, message: ExponeaError.notConfigured.localizedDescription, details: nil)
            result(error)
            return false
        }
        return true
    }

    private func stopIntegration(with result: @escaping FlutterResult) {
        guard requireConfigured(with: result) else { return }
        exponeaInstance.stopIntegration(completion: { result(nil) })
    }

    private func clearLocalCustomerData(_ args: Any?, with result: FlutterResult) {
        guard requireNotConfigured(with: result) else { return }
        do{
            let data = args as? NSDictionary
            let appGroup: String = try data?.getOptionalSafely(property: "appGroup") ?? Constants.General.userDefaultsSuite
            exponeaInstance.clearLocalCustomerData(appGroup: appGroup)
            result(nil)
        } catch {
            let error = FlutterError(code: errorCode, message: "Clear local customer data failed", details: nil)
            result(error)
        }
    }
}

extension SwiftExponeaPlugin: PushNotificationManagerDelegate {
    public func pushNotificationOpened(
        with action: ExponeaNotificationActionType,
        value: String?,
        extraData: [AnyHashable: Any]?
    ) {
        guard let jsonData = try? JSONSerialization.data(withJSONObject: extraData ?? [:], options: []),
              let rawData = try? JSONDecoder.snakeCase.decode(RawData.self, from: jsonData) else {
            ExponeaSDK.Exponea.logger.log(.error, message: "Unable to serialize opened push.")
            return
        }

        let openedPush = OpenedPush(
            action: PushAction.from(actionType: action),
            url: value,
            data: rawData.data
        )
        _ = OpenedPushStreamHandler.handle(push: openedPush)
    }

    public func silentPushNotificationReceived(extraData: [AnyHashable: Any]?) {
        guard let jsonData = try? JSONSerialization.data(withJSONObject: extraData ?? [:], options: []),
              let rawData = try? JSONDecoder.snakeCase.decode(RawData.self, from: jsonData) else {
            ExponeaSDK.Exponea.logger.log(.error, message: "Unable to serialize opened push.")
            return
        }

        let receivedPush = ReceivedPush(data: rawData.data)
        _ = ReceivedPushStreamHandler.handle(push: receivedPush)
    }

    @objc
    public static func setUserNotificationCenterDelegate(_ delegate: UNUserNotificationCenterDelegate) {
        UNUserNotificationCenter.current().delegate = delegate
    }

    @objc
    public static func handlePushNotificationToken(deviceToken: Data) {
        ExponeaSDK.Exponea.shared.handlePushNotificationToken(deviceToken: deviceToken)
    }

    @objc
    public static func handlePushNotificationOpened(userInfo: [AnyHashable: Any]) {
        ExponeaSDK.Exponea.shared.handlePushNotificationOpened(userInfo: userInfo)
    }

    @objc
    public static func handlePushNotificationOpened(response: UNNotificationResponse) {
        ExponeaSDK.Exponea.shared.handlePushNotificationOpened(response: response)
    }

    @objc
    public static func continueUserActivity(_ userActivity: NSUserActivity) {
        guard userActivity.activityType == NSUserActivityTypeBrowsingWeb,
            let incomingURL = userActivity.webpageURL
            else { return }
        ExponeaSDK.Exponea.shared.trackCampaignClick(url: incomingURL, timestamp: nil)
    }

    static func browsingWebUserActivity(from userActivities: Set<NSUserActivity>) -> NSUserActivity? {
        userActivities.first(where: {
            $0.activityType == NSUserActivityTypeBrowsingWeb && $0.webpageURL != nil
        })
    }
}

extension SwiftExponeaPlugin: FlutterSceneLifeCycleDelegate {
    // Handles Universal Links delivered on cold launch via UIScene connection options.
    public func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions?
    ) -> Bool {
        if let userActivity = SwiftExponeaPlugin.browsingWebUserActivity(
            from: connectionOptions?.userActivities ?? []
        ) {
            SwiftExponeaPlugin.continueUserActivity(userActivity)
        }
        return false
    }

    // Handles Universal Links delivered on warm launch (app already running in background).
    // Returns false after tracking so Flutter can still run handleDeeplink and other plugins
    // can receive the activity (returning true would consume the event).
    public func scene(_ scene: UIScene, continue userActivity: NSUserActivity) -> Bool {
        guard userActivity.activityType == NSUserActivityTypeBrowsingWeb,
              userActivity.webpageURL != nil else {
            return false
        }
        SwiftExponeaPlugin.continueUserActivity(userActivity)
        return false
    }

    public func sceneDidDisconnect(_ scene: UIScene) {
        EngineDeliveryGuard.detachStreamHandlersFromEngine()
    }
}

extension PushAction {
    static func from(actionType: ExponeaNotificationActionType) -> PushAction {
        switch actionType {
        case .none: return .app
        case .openApp: return .app
        case .deeplink: return .deeplink
        case .browser: return .web
        case .selfCheck: return .app
        }
    }
}
