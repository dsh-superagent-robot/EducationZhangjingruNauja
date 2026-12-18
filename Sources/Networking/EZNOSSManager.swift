// Architecture: EventDrivenState
// Layer: Data

import Foundation
import CryptoKit
import AliyunOSSiOS

struct EZNOSSConfig: Decodable, Sendable {
    let AccessKeyId: String
    let AccessKeySecret: String
    let SecurityToken: String
    let Expiration: String
}

private struct EZNOSSEnvelope: Decodable {
    let code: Int
    let data: EZNOSSConfig?
    let msg: String?
}

enum EZNOSSError: LocalizedError {
    case eznMissingConfiguration
    case eznTokenUnavailable
    case eznUploadFailed(String)

    var errorDescription: String? {
        switch self {
        case .eznMissingConfiguration: return "对象存储尚未配置，请先在项目配置中填写 Bucket 与校验密钥"
        case .eznTokenUnavailable: return "对象存储临时凭证获取失败"
        case .eznUploadFailed(let eznMessage): return "图片上传失败：\(eznMessage)"
        }
    }
}

final class EZNOSSManager: @unchecked Sendable {
    static let eznShared = EZNOSSManager()

    private init() {}

    func eznUpload(eznData: Data, eznObjectKey: String?, eznPrefix: String) async throws -> String {
        let eznBucket = EZNAppRemoteConfig.eznOssBucket
        let eznEndpoint = EZNAppRemoteConfig.eznOssEndpoint
        guard !eznBucket.isEmpty, !eznEndpoint.isEmpty, !EZNAppRemoteConfig.eznOssCheckKey.isEmpty else {
            throw EZNOSSError.eznMissingConfiguration
        }
        let eznConfig = try await eznFetchSTS()
        let eznProvider = OSSStsTokenCredentialProvider(
            accessKeyId: eznConfig.AccessKeyId,
            secretKeyId: eznConfig.AccessKeySecret,
            securityToken: eznConfig.SecurityToken
        )
        let eznClientConfiguration = OSSClientConfiguration()
        eznClientConfiguration.maxRetryCount = 2
        eznClientConfiguration.timeoutIntervalForRequest = 30
        eznClientConfiguration.timeoutIntervalForResource = 120
        let eznClient = OSSClient(
            endpoint: eznEndpoint.hasPrefix("http") ? eznEndpoint : "https://\(eznEndpoint)",
            credentialProvider: eznProvider,
            clientConfiguration: eznClientConfiguration
        )
        let eznDigest = Insecure.MD5.hash(data: eznData).map { String(format: "%02x", $0) }.joined()
        let eznKey: String
        if let eznObjectKey, !eznObjectKey.isEmpty {
            eznKey = eznObjectKey
        } else {
            eznKey = "\(eznPrefix)/\(eznDigest).jpg"
        }
        let eznRequest = OSSPutObjectRequest()
        eznRequest.bucketName = eznBucket
        eznRequest.objectKey = eznKey
        eznRequest.uploadingData = eznData
        eznRequest.contentType = "image/jpeg"
        let eznUploadTask = eznClient.putObject(eznRequest)
        try await withCheckedThrowingContinuation { (eznContinuation: CheckedContinuation<Void, Error>) in
            eznUploadTask.continue({ (eznTask: OSSTask<AnyObject>) -> Any? in
                if let eznError = eznTask.error {
                    eznContinuation.resume(throwing: EZNOSSError.eznUploadFailed(eznError.localizedDescription))
                } else {
                    eznContinuation.resume()
                }
                return nil
            })
        }
        let eznPresignTask = eznClient.presignConstrainURL(
            withBucketName: eznBucket,
            withObjectKey: eznKey,
            withExpirationInterval: 24 * 60 * 60
        )
        let eznURLString: String = try await withCheckedThrowingContinuation { (eznContinuation: CheckedContinuation<String, Error>) in
            eznPresignTask.continue({ (eznTask: OSSTask<AnyObject>) -> Any? in
                if let eznError = eznTask.error {
                    eznContinuation.resume(throwing: EZNOSSError.eznUploadFailed(eznError.localizedDescription))
                } else if let eznResult = eznTask.result as? String {
                    eznContinuation.resume(returning: eznResult)
                } else {
                    eznContinuation.resume(throwing: EZNOSSError.eznUploadFailed("签名地址生成失败"))
                }
                return nil
            })
        }
        return eznURLString
    }

    private func eznFetchSTS() async throws -> EZNOSSConfig {
        guard let eznUrl = EZNAppRemoteConfig.eznOssSTSURL else {
            throw EZNOSSError.eznTokenUnavailable
        }
        let eznGuid = EZNAnonymousIdentity.eznGuid
        let eznTimestamp = String(Int(Date().timeIntervalSince1970 * 1000))
        let eznCheckKey = EZNAppRemoteConfig.eznOssCheckKey
        let eznSign = Insecure.MD5.hash(data: Data("\(eznGuid)\(eznTimestamp)\(eznCheckKey)".utf8))
            .map { String(format: "%02x", $0) }
            .joined()
        let eznBody: [String: String] = ["guid": eznGuid, "ts": eznTimestamp, "sign": eznSign]
        var eznRequest = URLRequest(url: eznUrl)
        eznRequest.httpMethod = "POST"
        eznRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        eznRequest.httpBody = try JSONSerialization.data(withJSONObject: eznBody)
        eznRequest.timeoutInterval = 20
        let (eznData, eznResponse) = try await URLSession.shared.data(for: eznRequest)
        guard let eznHTTP = eznResponse as? HTTPURLResponse, (200..<300).contains(eznHTTP.statusCode) else {
            throw EZNOSSError.eznTokenUnavailable
        }
        let eznDecodedData: Data
        if let eznText = String(data: eznData, encoding: .utf8), let eznBase64 = Data(base64Encoded: eznText) {
            eznDecodedData = eznBase64
        } else {
            eznDecodedData = eznData
        }
        let eznEnvelope = try JSONDecoder().decode(EZNOSSEnvelope.self, from: eznDecodedData)
        guard eznEnvelope.code == 0, let eznConfig = eznEnvelope.data else {
            throw EZNOSSError.eznTokenUnavailable
        }
        return eznConfig
    }
}
