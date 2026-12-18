// Architecture: EventDrivenState
// Layer: Data

import Foundation

enum EZNAppRemoteConfig {
    static var eznHost: String {
        (Bundle.main.object(forInfoDictionaryKey: "EZNServiceHost") as? String) ?? "47.237.122.240"
    }

    static var eznFeedbackPort: Int {
        (Bundle.main.object(forInfoDictionaryKey: "EZNFeedbackPort") as? NSNumber)?.intValue ?? 8090
    }

    static var eznOssSTSPort: Int {
        (Bundle.main.object(forInfoDictionaryKey: "EZNOssSTSPort") as? NSNumber)?.intValue ?? 8097
    }

    static var eznOssBucket: String {
        (Bundle.main.object(forInfoDictionaryKey: "EZNOssBucket") as? String) ?? ""
    }

    static var eznOssEndpoint: String {
        (Bundle.main.object(forInfoDictionaryKey: "EZNOssEndpoint") as? String) ?? ""
    }

    static var eznOssCheckKey: String {
        (Bundle.main.object(forInfoDictionaryKey: "EZNOssCheckKey") as? String) ?? ""
    }

    static var eznBundleID: String {
        Bundle.main.bundleIdentifier ?? "com.speaking.quiz.comet"
    }

    static var eznVersion: String {
        (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String) ?? "1.0.0"
    }

    static var eznFeedbackURL: URL? {
        URL(string: "http://\(eznHost):\(eznFeedbackPort)/storekit/feedback/chat")
    }

    static var eznOssSTSURL: URL? {
        URL(string: "http://\(eznHost):\(eznOssSTSPort)/aliyun/security/token")
    }
}
