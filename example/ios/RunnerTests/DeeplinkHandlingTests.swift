import Flutter
import XCTest

@testable import Runner

/// Inbound link handling in the example host: custom-scheme campaign tracking and
/// single delivery of each link to Dart.
final class DeeplinkHandlingTests: XCTestCase {
  private var tracked: [URL] = []
  private var trackedLaunchActivities: [URL] = []
  private var sent: [String] = []
  private var bridge: DeeplinkBridge!
  private var originalTracker: ((URL) -> Void)!
  private var originalLaunchTracker: ((NSUserActivity) -> Void)!

  override func setUp() {
    super.setUp()
    tracked = []
    trackedLaunchActivities = []
    sent = []
    bridge = DeeplinkBridge()
    bridge.send = { [unowned self] in self.sent.append($0) }
    originalTracker = ExampleDeeplinkHostPlugin.trackCampaignClick
    ExampleDeeplinkHostPlugin.trackCampaignClick = { [unowned self] in self.tracked.append($0) }
    originalLaunchTracker = ExampleSceneDelegate.trackUniversalLink
    ExampleSceneDelegate.trackUniversalLink = { [unowned self] activity in
      if let url = activity.webpageURL {
        self.trackedLaunchActivities.append(url)
      }
    }
  }

  override func tearDown() {
    ExampleDeeplinkHostPlugin.trackCampaignClick = originalTracker
    ExampleSceneDelegate.trackUniversalLink = originalLaunchTracker
    super.tearDown()
  }

  private func browsingActivity(_ url: URL) -> NSUserActivity {
    let activity = NSUserActivity(activityType: NSUserActivityTypeBrowsingWeb)
    activity.webpageURL = url
    return activity
  }

  // These check types only: creating a FlutterViewController starts an engine and re-runs the test
  // host's `didInitializeImplicitFlutterEngine`, which re-registers every plugin.
  private final class FlutterViewControllerSubclass: FlutterViewController {}

  private func pluginSeesConnectionOptions(
    root: UIViewController.Type?,
    children: [UIViewController.Type] = [],
    supportsMultipleScenes: Bool = false
  ) -> Bool {
    ExampleSceneDelegate.pluginSeesConnectionOptions(
      rootViewControllerType: root,
      childViewControllerTypes: children,
      supportsMultipleScenes: supportsMultipleScenes
    )
  }

  func testPluginSeesConnectionOptionsForRootFlutterViewController() {
    XCTAssertTrue(pluginSeesConnectionOptions(root: FlutterViewController.self))
    XCTAssertTrue(pluginSeesConnectionOptions(root: FlutterViewControllerSubclass.self))
    XCTAssertTrue(
      pluginSeesConnectionOptions(root: FlutterViewController.self, supportsMultipleScenes: true)
    )
  }

  func testPluginSeesConnectionOptionsForContainerChildOnlyWithSingleScene() {
    for container in [UINavigationController.self, UITabBarController.self] {
      XCTAssertTrue(
        pluginSeesConnectionOptions(root: container, children: [FlutterViewController.self])
      )
      XCTAssertTrue(
        pluginSeesConnectionOptions(root: container, children: [FlutterViewControllerSubclass.self])
      )
      XCTAssertFalse(
        pluginSeesConnectionOptions(
          root: container,
          children: [FlutterViewController.self],
          supportsMultipleScenes: true
        )
      )
      XCTAssertFalse(pluginSeesConnectionOptions(root: container, children: [UIViewController.self]))
    }
  }

  func testPluginDoesNotSeeConnectionOptionsWithoutFlutterViewControllerYet() {
    // An embed segue adds its child only when the container's view loads, after the scene connects.
    XCTAssertFalse(pluginSeesConnectionOptions(root: ExampleRootViewController.self))
    XCTAssertFalse(pluginSeesConnectionOptions(root: nil))
  }

  func testLaunchUniversalLinkIsTrackedWhenPluginDoesNotSeeConnectionOptions() {
    let url = URL(string: "https://mobile-sdk-example-apps.web.app/exponea/flush?xnpe_cmp=abc")!

    ExampleSceneDelegate.handleLaunchUserActivities(
      [browsingActivity(url)],
      pluginSeesConnectionOptions: false,
      bridge: bridge
    )

    XCTAssertEqual(trackedLaunchActivities, [url])
    XCTAssertTrue(tracked.isEmpty)
    XCTAssertEqual(bridge.takeInitialLink(), url.absoluteString)
  }

  func testLaunchUniversalLinkIsLeftToPluginWhenPluginSeesConnectionOptions() {
    let url = URL(string: "https://mobile-sdk-example-apps.web.app/exponea/flush")!

    ExampleSceneDelegate.handleLaunchUserActivities(
      [browsingActivity(url)],
      pluginSeesConnectionOptions: true,
      bridge: bridge
    )

    XCTAssertTrue(trackedLaunchActivities.isEmpty)
    XCTAssertTrue(tracked.isEmpty)
    XCTAssertEqual(bridge.takeInitialLink(), url.absoluteString)
  }

  func testOnlyOneLaunchUniversalLinkIsHandled() {
    let first = URL(string: "https://mobile-sdk-example-apps.web.app/exponea/flush?xnpe_cmp=a")!
    let second = URL(string: "https://mobile-sdk-example-apps.web.app/exponea/flush?xnpe_cmp=b")!

    ExampleSceneDelegate.handleLaunchUserActivities(
      [browsingActivity(first), browsingActivity(second)],
      pluginSeesConnectionOptions: false,
      bridge: bridge
    )

    XCTAssertEqual(trackedLaunchActivities.count, 1)
    XCTAssertEqual(bridge.takeInitialLink(), trackedLaunchActivities.first?.absoluteString)
  }

  func testLaunchActivityThatIsNotWebBrowsingIsIgnored() {
    let activity = NSUserActivity(activityType: "com.exponea.sdk.example.handoff")
    activity.webpageURL = URL(string: "https://mobile-sdk-example-apps.web.app/exponea/flush")!

    ExampleSceneDelegate.handleLaunchUserActivities(
      [activity],
      pluginSeesConnectionOptions: false,
      bridge: bridge
    )

    XCTAssertTrue(trackedLaunchActivities.isEmpty)
    XCTAssertNil(bridge.takeInitialLink())
  }

  func testNonBrowsingActivityDoesNotHideLaunchUniversalLink() {
    let handoff = NSUserActivity(activityType: "com.exponea.sdk.example.handoff")
    let url = URL(string: "https://mobile-sdk-example-apps.web.app/exponea/flush")!

    ExampleSceneDelegate.handleLaunchUserActivities(
      [handoff, browsingActivity(url)],
      pluginSeesConnectionOptions: false,
      bridge: bridge
    )

    XCTAssertEqual(trackedLaunchActivities, [url])
    XCTAssertEqual(bridge.takeInitialLink(), url.absoluteString)
  }

  /// Returns `rootViewController` without installing its view, so no view controller loads.
  private final class StubRootWindow: UIWindow {
    var stubRootViewController: UIViewController?

    override var rootViewController: UIViewController? {
      get { stubRootViewController }
      set { stubRootViewController = newValue }
    }
  }

  private func sceneDelegate(root: UIViewController?) -> ExampleSceneDelegate {
    let delegate = ExampleSceneDelegate()
    let window = StubRootWindow(frame: .zero)
    window.rootViewController = root
    delegate.window = window
    return delegate
  }

  func testSceneConnectionTracksLaunchLinkWhenRootEmbedsFlutterViewController() {
    let url = URL(string: "https://mobile-sdk-example-apps.web.app/exponea/flush?xnpe_cmp=abc")!
    let delegate = sceneDelegate(root: ExampleRootViewController())

    delegate.handleConnectionLinks(
      urlContexts: [],
      userActivities: [browsingActivity(url)],
      bridge: bridge
    )

    XCTAssertEqual(trackedLaunchActivities, [url])
    XCTAssertTrue(tracked.isEmpty)
    XCTAssertEqual(bridge.takeInitialLink(), url.absoluteString)
  }

  /// The test host's own `FlutterViewController`, which `Main.storyboard` embeds in
  /// `ExampleRootViewController`. A new one would start another engine (storyboard initializer) or
  /// crash (`init(engine:)` with an engine that was never run).
  private func hostFlutterViewController() throws -> FlutterViewController {
    let roots = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap(\.windows)
      .compactMap(\.rootViewController)
    let candidates = roots + roots.flatMap(\.children)
    return try XCTUnwrap(candidates.compactMap { $0 as? FlutterViewController }.first)
  }

  func testSceneConnectionLeavesLaunchLinkToPluginWhenRootIsFlutterViewController() throws {
    let url = URL(string: "https://mobile-sdk-example-apps.web.app/exponea/flush?xnpe_cmp=abc")!
    let delegate = sceneDelegate(root: try hostFlutterViewController())

    delegate.handleConnectionLinks(
      urlContexts: [],
      userActivities: [browsingActivity(url)],
      bridge: bridge
    )

    XCTAssertTrue(trackedLaunchActivities.isEmpty)
    XCTAssertTrue(tracked.isEmpty)
    XCTAssertEqual(bridge.takeInitialLink(), url.absoluteString)
  }

  /// Returns `children` without adding them, so the host's `FlutterViewController` keeps its parent.
  private final class StubContainerViewController: UIViewController {
    var stubChildren: [UIViewController] = []

    override var children: [UIViewController] { stubChildren }
  }

  func testSceneConnectionLeavesLaunchLinkToPluginWhenContainerHoldsFlutterViewController() throws {
    let url = URL(string: "https://mobile-sdk-example-apps.web.app/exponea/flush?xnpe_cmp=abc")!
    let container = StubContainerViewController()
    container.stubChildren = [try hostFlutterViewController()]
    let delegate = sceneDelegate(root: container)

    delegate.handleConnectionLinks(
      urlContexts: [],
      userActivities: [browsingActivity(url)],
      supportsMultipleScenes: false,
      bridge: bridge
    )

    XCTAssertTrue(trackedLaunchActivities.isEmpty)
    XCTAssertEqual(bridge.takeInitialLink(), url.absoluteString)
  }

  func testSceneConnectionTracksLaunchLinkWhenContainerHoldsFlutterViewControllerInMultiScene() throws {
    let url = URL(string: "https://mobile-sdk-example-apps.web.app/exponea/flush?xnpe_cmp=abc")!
    let container = StubContainerViewController()
    container.stubChildren = [try hostFlutterViewController()]
    let delegate = sceneDelegate(root: container)

    delegate.handleConnectionLinks(
      urlContexts: [],
      userActivities: [browsingActivity(url)],
      supportsMultipleScenes: true,
      bridge: bridge
    )

    XCTAssertEqual(trackedLaunchActivities, [url])
    XCTAssertEqual(bridge.takeInitialLink(), url.absoluteString)
  }

  func testSceneConnectionTracksLaunchLinkWithoutWindow() {
    let url = URL(string: "https://mobile-sdk-example-apps.web.app/exponea/flush?xnpe_cmp=abc")!
    let delegate = ExampleSceneDelegate()

    delegate.handleConnectionLinks(
      urlContexts: [],
      userActivities: [browsingActivity(url)],
      bridge: bridge
    )

    XCTAssertEqual(trackedLaunchActivities, [url])
    XCTAssertEqual(bridge.takeInitialLink(), url.absoluteString)
  }

  func testCustomSchemeLinkIsTrackedAndForwarded() {
    let url = URL(string: "exponea://track?xnpe_cmp=abc")!
    _ = bridge.takeInitialLink()

    ExampleDeeplinkHostPlugin.handleIncomingURL(url, isUniversalLink: false, bridge: bridge)

    XCTAssertEqual(tracked, [url])
    XCTAssertEqual(sent, [url.absoluteString])
  }

  func testUniversalLinkIsForwardedButNotTrackedAgain() {
    let url = URL(string: "https://mobile-sdk-example-apps.web.app/exponea/flush")!
    _ = bridge.takeInitialLink()

    ExampleDeeplinkHostPlugin.handleIncomingURL(url, isUniversalLink: true, bridge: bridge)

    XCTAssertTrue(tracked.isEmpty)
    XCTAssertEqual(sent, [url.absoluteString])
  }

  func testColdStartLinkIsDeliveredOnlyThroughInitialLink() {
    bridge.ingestLink("exponea://flush")

    XCTAssertTrue(sent.isEmpty)
    XCTAssertEqual(bridge.takeInitialLink(), "exponea://flush")
    XCTAssertTrue(sent.isEmpty)
  }

  func testLinkAfterInitialFetchIsSentOnce() {
    XCTAssertNil(bridge.takeInitialLink())

    bridge.ingestLink("exponea://track")

    XCTAssertEqual(sent, ["exponea://track"])
  }
}
