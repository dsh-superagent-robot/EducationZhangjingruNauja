// Architecture: EventDrivenState
// Layer: Domain

import Foundation

enum EZNChange: Codable, Equatable, Sendable {
    case eznSave(EZNRecord)
    case eznDelete(UUID)
    case eznSeed([EZNRecord])

    private enum CodingKeys: String, CodingKey {
        case eznSave = "save"
        case eznDelete = "delete"
        case eznSeed = "seed"
    }

    private enum ContentKeys: String, CodingKey {
        case record, records, id
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if container.contains(.eznSave) {
            let content = try container.nestedContainer(keyedBy: ContentKeys.self, forKey: .eznSave)
            self = .eznSave(try content.decode(EZNRecord.self, forKey: .record))
        } else if container.contains(.eznDelete) {
            let content = try container.nestedContainer(keyedBy: ContentKeys.self, forKey: .eznDelete)
            self = .eznDelete(try content.decode(UUID.self, forKey: .id))
        } else {
            let content = try container.nestedContainer(keyedBy: ContentKeys.self, forKey: .eznSeed)
            self = .eznSeed(try content.decode([EZNRecord].self, forKey: .records))
        }
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .eznSave(let record):
            var content = container.nestedContainer(keyedBy: ContentKeys.self, forKey: .eznSave)
            try content.encode(record, forKey: .record)
        case .eznDelete(let id):
            var content = container.nestedContainer(keyedBy: ContentKeys.self, forKey: .eznDelete)
            try content.encode(id, forKey: .id)
        case .eznSeed(let records):
            var content = container.nestedContainer(keyedBy: ContentKeys.self, forKey: .eznSeed)
            try content.encode(records, forKey: .records)
        }
    }
}
