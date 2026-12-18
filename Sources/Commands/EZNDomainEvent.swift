// Architecture: EventDrivenState
// Layer: Domain

import Foundation

struct EZNDomainEvent: Codable, Equatable, Sendable {
    let eznId: UUID
    let eznChange: EZNChange
    let eznCreatedAt: Date

    init(eznId: UUID = UUID(), eznChange: EZNChange, eznCreatedAt: Date = Date()) {
        self.eznId = eznId
        self.eznChange = eznChange
        self.eznCreatedAt = eznCreatedAt
    }

    private enum CodingKeys: String, CodingKey {
        case eznId = "id"
        case eznChange = "change"
        case eznCreatedAt = "createdAt"
    }
}
