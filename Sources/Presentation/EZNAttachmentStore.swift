// Architecture: EventDrivenState
// Layer: Presentation

import Foundation
import UIKit
import ImageIO

enum EZNAttachmentStore {
    static func eznDirectory() -> URL {
        let eznBase = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        let eznFolder = eznBase.appendingPathComponent("EZNAttachments", isDirectory: true)
        try? FileManager.default.createDirectory(at: eznFolder, withIntermediateDirectories: true)
        return eznFolder
    }

    /// 保存原图与列表缩略图。输出像素与倍率均为显式设置。
    static func eznSaveImage(_ eznData: Data, eznPrefix: String) throws -> String {
        guard let eznImage = UIImage(data: eznData) else {
            throw EZNAppError.eznInvalidInput("无法读取所选图片")
        }
        let eznMaxPixel: CGFloat = 1600
        let eznSize = eznImage.size
        let eznScale = min(1, eznMaxPixel / max(eznSize.width, eznSize.height))
        let eznTarget = CGSize(width: max(1, floor(eznSize.width * eznScale)), height: max(1, floor(eznSize.height * eznScale)))
        let eznFormat = UIGraphicsImageRendererFormat()
        eznFormat.scale = 1
        eznFormat.opaque = true
        let eznRenderer = UIGraphicsImageRenderer(size: eznTarget, format: eznFormat)
        let eznRendered = eznRenderer.image { _ in
            eznImage.draw(in: CGRect(origin: .zero, size: eznTarget))
        }
        guard let eznJpeg = eznRendered.jpegData(compressionQuality: 0.86) else {
            throw EZNAppError.eznInvalidInput("图片编码失败")
        }
        let eznName = "\(eznPrefix)-\(UUID().uuidString).jpg"
        let eznUrl = eznDirectory().appendingPathComponent(eznName)
        try eznJpeg.write(to: eznUrl, options: .atomic)

        if let eznSource = CGImageSourceCreateWithData(eznData as CFData, nil) {
            let eznOptions: [CFString: Any] = [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceThumbnailMaxPixelSize: 360
            ]
            if let eznThumb = CGImageSourceCreateThumbnailAtIndex(eznSource, 0, eznOptions as CFDictionary) {
                let eznThumbUrl = eznDirectory().appendingPathComponent("thumb-\(eznName)")
                if let eznDestination = CGImageDestinationCreateWithURL(eznThumbUrl as CFURL, "public.jpeg" as CFString, 1, nil) {
                    CGImageDestinationAddImage(eznDestination, eznThumb, [kCGImageDestinationLossyCompressionQuality: 0.75] as CFDictionary)
                    CGImageDestinationFinalize(eznDestination)
                }
            }
        }
        return eznName
    }

    static func eznSaveVideo(_ eznData: Data) throws -> String {
        let eznName = "video-\(UUID().uuidString).mov"
        let eznUrl = eznDirectory().appendingPathComponent(eznName)
        try eznData.write(to: eznUrl, options: .atomic)
        return eznName
    }

    static func eznURL(_ eznName: String) -> URL {
        eznDirectory().appendingPathComponent(eznName)
    }

    static func eznThumbnail(_ eznName: String) -> UIImage? {
        let eznThumbUrl = eznDirectory().appendingPathComponent("thumb-\(eznName)")
        if let eznImage = UIImage(contentsOfFile: eznThumbUrl.path) { return eznImage }
        return UIImage(contentsOfFile: eznURL(eznName).path)
    }

    static func eznImage(_ eznName: String) -> UIImage? {
        UIImage(contentsOfFile: eznURL(eznName).path)
    }

    static func eznDelete(_ eznName: String) {
        try? FileManager.default.removeItem(at: eznURL(eznName))
        try? FileManager.default.removeItem(at: eznDirectory().appendingPathComponent("thumb-\(eznName)"))
    }

    static func eznFiles(from eznString: String) -> [String] {
        eznString.components(separatedBy: ",").filter { !$0.isEmpty }
    }
}
