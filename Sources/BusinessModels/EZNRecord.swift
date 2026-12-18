// Architecture: EventDrivenState
// Layer: Domain

import Foundation

/// 业务记录种类。记录统一通过事件追加与重建，具体语义由种类、状态和元数据表达。
enum EZNRecordKind: String, Codable, CaseIterable, Sendable {
    case student
    case course
    case unit
    case lesson
    case classroom
    case teacher
    case homeworkItem
    case learningReport
    case order
    case classPackage
    case pointProduct
    case pointLedger
    case coupon
    case task
    case referral
    case address
    case lessonAccount
    case lessonLedger
    case makeupLedger
    case assessmentLedger
    case assessmentInfo
    case contentBook
    case contentSong
    case lotteryRecord
    case notification
    case classWish
    case trialBooking
}

struct EZNRecord: Codable, Equatable, Identifiable, Sendable {
    let id: UUID
    var kind: EZNRecordKind
    var code: String
    var title: String
    var subtitle: String
    var detail: String
    var status: String
    var number: Double
    var secondaryNumber: Double
    var date: Date?
    var endDate: Date?
    var tags: [String]
    var metadata: [String: String]

    init(
        id: UUID = UUID(),
        kind: EZNRecordKind,
        code: String,
        title: String,
        subtitle: String = "",
        detail: String = "",
        status: String = "",
        number: Double = 0,
        secondaryNumber: Double = 0,
        date: Date? = nil,
        endDate: Date? = nil,
        tags: [String] = [],
        metadata: [String: String] = [:]
    ) {
        self.id = id
        self.kind = kind
        self.code = code
        self.title = title
        self.subtitle = subtitle
        self.detail = detail
        self.status = status
        self.number = number
        self.secondaryNumber = secondaryNumber
        self.date = date
        self.endDate = endDate
        self.tags = tags
        self.metadata = metadata
    }

    private enum CodingKeys: String, CodingKey {
        case id, kind, code, title, subtitle, detail, status, number, secondaryNumber, date, endDate, tags, metadata
    }

    /// 用于稳定关联的元数据读取。
    func eznValue(_ key: String) -> String? {
        metadata[key]
    }

    /// 展示用 SF Symbol 名称，兼容早期数据中的旧图标名。
    var eznIconName: String {
        let eznRaw = metadata["icon"] ?? "gift"
        return eznRaw == "books" ? "books.vertical.fill" : eznRaw
    }
}
