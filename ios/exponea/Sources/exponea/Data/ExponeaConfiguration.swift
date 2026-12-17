//
//  ExponeaConfiguration.swift
//  exponea
//
//  Created by Franky on 16/06/2021.
//

import Foundation
import ExponeaSDK

class ExponeaConfiguration {
    let integrationConfig: any IntegrationType
    let pushNotificationTracking: ExponeaSDK.Exponea.PushNotificationTracking
    let automaticSessionTracking: ExponeaSDK.Exponea.AutomaticSessionTracking
    let flushingSetup: ExponeaSDK.Exponea.FlushingSetup
    let defaultProperties: [String: JSONConvertible]?
    var allowDefaultCustomerProperties: Bool? = nil
    var advancedAuthEnabled: Bool? = nil
    var inAppContentBlockPlaceholdersAutoLoad: [String]? = nil
    var manualSessionAutoClose: Bool = true
    var regenerateDeviceIdOnAnonymize: Bool? = nil
    var inAppMessagesOfflineEnabled: Bool? = nil
    var applicationId: String? = nil

    /// True when a flag is turned on that the native SDK accepts only in its `Configuration` object,
    /// not as a parameter of `configure(_:pushNotificationTracking:...)`.
    var requiresNativeConfiguration: Bool {
        regenerateDeviceIdOnAnonymize == true || inAppMessagesOfflineEnabled == true
    }

    init(_ data: [String: Any?], parser: ConfigurationParser) throws {
        if let integrationConfigData: [String: Any?] = try data.getOptional("integrationConfig") {
            let routeMap = try parser.parseIntegrationRouteMap(from: data)
            self.integrationConfig = try parser.parseIntegrationConfig(
                integrationConfigData,
                integrationRouteMap: routeMap
            )
        } else {
            self.integrationConfig = try parser.parseProjectSettings(data)
        }

        self.pushNotificationTracking = try parser.parsePushNotificationTracking(data)
        self.automaticSessionTracking = try parser.parseSessionTracking(data)
        self.flushingSetup = try parser.parseFlushingSetup(data)
        self.defaultProperties = try parser.parseDefaultProperties(data)
        if let allowDefaultCustomerProperties = data["allowDefaultCustomerProperties"] as? Bool {
            self.allowDefaultCustomerProperties = allowDefaultCustomerProperties
        }
        if integrationConfig is Exponea.StreamSettings == false,
           let advancedAuthEnabled = data["advancedAuthEnabled"] as? Bool {
            self.advancedAuthEnabled = advancedAuthEnabled
        }
        if let inAppContentBlockPlaceholdersAutoLoad = data["inAppContentBlockPlaceholdersAutoLoad"] as? [String] {
            self.inAppContentBlockPlaceholdersAutoLoad = inAppContentBlockPlaceholdersAutoLoad
        }
        if let manualSessionAutoClose = data["manualSessionAutoClose"] as? Bool {
            self.manualSessionAutoClose = manualSessionAutoClose
        }
        if let regenerateDeviceIdOnAnonymize = data["regenerateDeviceIdOnAnonymize"] as? Bool {
            self.regenerateDeviceIdOnAnonymize = regenerateDeviceIdOnAnonymize
        }
        if let inAppMessagesOfflineEnabled = data["inAppMessagesOfflineEnabled"] as? Bool {
            self.inAppMessagesOfflineEnabled = inAppMessagesOfflineEnabled
        }
        if let applicationId = data["applicationId"] as? String {
            self.applicationId = applicationId
        }
    }
}
