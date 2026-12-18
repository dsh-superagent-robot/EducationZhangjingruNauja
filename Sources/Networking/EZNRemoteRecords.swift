// Architecture: EventDrivenState
// Layer: Data

import Foundation

/// 可注入的远端读取适配器。网络是可选数据来源，本地事件存储始终是展示状态来源。
struct EZNRemoteRecords: Sendable {
    let eznSession: URLSession

    func eznFetch(eznFrom eznEndpoint: URL) async throws -> [EZNRecord] {
        guard eznEndpoint.scheme?.lowercased() == "https" else {
            throw URLError(.unsupportedURL)
        }
        let (eznBytes, eznResponse) = try await eznSession.bytes(from: eznEndpoint)
        guard let eznHTTP = eznResponse as? HTTPURLResponse, eznHTTP.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        var eznData = Data()
        for try await eznByte in eznBytes {
            guard eznData.count < 2 * 1_024 * 1_024 else { throw URLError(.dataLengthExceedsMaximum) }
            eznData.append(eznByte)
        }
        let eznRecords = try JSONDecoder().decode([EZNRecord].self, from: eznData)
        try EZNEditRules.eznValidate(EZNSnapshot(eznRevision: 0, eznRecords: eznRecords, eznEvents: []))
        return eznRecords
    }
}
