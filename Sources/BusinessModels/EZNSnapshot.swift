// Architecture: EventDrivenState
// Layer: Domain

import Foundation

struct EZNSnapshot: Codable, Equatable, Sendable {
    var eznRevision: Int
    var eznRecords: [EZNRecord]
    var eznEvents: [EZNDomainEvent] = []

    private enum CodingKeys: String, CodingKey {
        case eznRevision = "revision"
        case eznRecords = "records"
        case eznEvents = "events"
    }

    func eznRecord(_ eznCode: String, _ eznKind: EZNRecordKind) -> EZNRecord? {
        eznRecords.first { $0.kind == eznKind && $0.code == eznCode }
    }

    func eznAll(_ eznKind: EZNRecordKind) -> [EZNRecord] {
        eznRecords.filter { $0.kind == eznKind }
    }
}
