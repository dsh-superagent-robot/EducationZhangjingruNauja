// Architecture: EventDrivenState
// Layer: Data

import Foundation

struct EZNFeedbackService: Sendable {
    func eznSendFeedback(eznContent: String, eznImageFiles: [String]) async throws {
        var eznFinalContent = eznContent.eznTrimmed
        if !eznImageFiles.isEmpty {
            var eznTags: [String] = []
            for eznFile in eznImageFiles {
                guard let eznData = try? Data(contentsOf: EZNAttachmentStore.eznURL(eznFile)) else {
                    throw EZNAppError.eznExternalUnavailable("无法读取所选图片")
                }
                let eznUrl = try await EZNOSSManager.eznShared.eznUpload(
                    eznData: eznData,
                    eznObjectKey: nil,
                    eznPrefix: "/feedback/image"
                )
                eznTags.append("<img src=\"\(eznUrl)\">")
            }
            eznFinalContent += "\n" + eznTags.joined(separator: "\n")
        }
        guard let eznUrl = EZNAppRemoteConfig.eznFeedbackURL else {
            throw EZNAppError.eznExternalUnavailable("反馈服务地址配置无效")
        }
        let eznGuid = EZNAnonymousIdentity.eznGuid
        let eznBody: [String: Any] = [
            "guid": eznGuid,
            "bid": EZNAppRemoteConfig.eznBundleID,
            "version": EZNAppRemoteConfig.eznVersion,
            "content": eznFinalContent,
            "senderType": 1
        ]
        var eznRequest = URLRequest(url: eznUrl)
        eznRequest.httpMethod = "POST"
        eznRequest.timeoutInterval = 20
        eznRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        eznRequest.setValue("application/json", forHTTPHeaderField: "Accept")
        eznRequest.httpBody = try JSONSerialization.data(withJSONObject: eznBody)
        let (eznData, eznResponse) = try await URLSession.shared.data(for: eznRequest)
        guard let eznHTTP = eznResponse as? HTTPURLResponse, (200..<300).contains(eznHTTP.statusCode) else {
            throw EZNAppError.eznExternalUnavailable("反馈提交失败，请稍后重试")
        }
        let eznJSON = try? JSONSerialization.jsonObject(with: eznData) as? [String: Any]
        guard let eznJSON else {
            throw EZNAppError.eznExternalUnavailable("反馈服务返回异常")
        }
        let eznCode = (eznJSON["code"] as? NSNumber)?.intValue ?? -1
        let eznDataObject = eznJSON["data"] as? [String: Any]
        let eznID = (eznDataObject?["id"] as? NSNumber)?.doubleValue
        guard eznCode == 0, let eznID, eznID.isFinite else {
            throw EZNAppError.eznExternalUnavailable("反馈提交失败：\(eznJSON["message"] as? String ?? "服务暂不可用")")
        }
    }
}

enum EZNAnonymousIdentity {
    private static let eznKey = "ezn.anonymous.guid"

    static var eznGuid: String {
        if let eznExisting = UserDefaults.standard.string(forKey: eznKey), !eznExisting.isEmpty {
            return eznExisting
        }
        let eznValue = UUID().uuidString
        UserDefaults.standard.set(eznValue, forKey: eznKey)
        return eznValue
    }
}
