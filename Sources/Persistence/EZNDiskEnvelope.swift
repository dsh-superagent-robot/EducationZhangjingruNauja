// Architecture: EventDrivenState
// Layer: Data

import Foundation

struct EZNDiskEnvelope: Codable, Sendable {
    let eznSchemaVersion: Int
    let eznSnapshot: EZNSnapshot

    private enum CodingKeys: String, CodingKey {
        case eznSchemaVersion = "schemaVersion"
        case eznSnapshot = "snapshot"
    }
}
