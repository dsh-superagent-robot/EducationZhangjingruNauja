// Architecture: EventDrivenState
// Layer: Domain

import Foundation

enum EZNEditRules {
    static func eznValidate(_ eznSnapshot: EZNSnapshot) throws {
        guard eznSnapshot.eznRevision >= 0 else { throw EZNAppError.eznCorruptData }
        guard Set(eznSnapshot.eznRecords.map(\.id)).count == eznSnapshot.eznRecords.count else {
            throw EZNAppError.eznDuplicateID
        }
        var eznCodes = Set<String>()
        for eznRecord in eznSnapshot.eznRecords {
            let eznKey = "\(eznRecord.kind.rawValue)#\(eznRecord.code)"
            guard eznCodes.insert(eznKey).inserted else { throw EZNAppError.eznDuplicateCode }
        }
        guard eznSnapshot.eznRecords.allSatisfy({
            !$0.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }) else { throw EZNAppError.eznEmptyTitle }
    }

    static func eznApply(_ eznChange: EZNChange, eznTo eznSource: EZNSnapshot) throws -> EZNSnapshot {
        try eznValidate(eznSource)
        var eznNext = eznSource
        switch eznChange {
        case .eznSave(var eznRecord):
            eznRecord.title = eznRecord.title.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !eznRecord.title.isEmpty else { throw EZNAppError.eznEmptyTitle }
            if let eznIndex = eznNext.eznRecords.firstIndex(where: { $0.id == eznRecord.id }) {
                eznNext.eznRecords[eznIndex] = eznRecord
            } else if let eznSameCodeIndex = eznNext.eznRecords.firstIndex(where: {
                $0.kind == eznRecord.kind && $0.code == eznRecord.code
            }) {
                eznNext.eznRecords[eznSameCodeIndex] = eznRecord
            } else {
                eznNext.eznRecords.append(eznRecord)
            }
        case .eznDelete(let eznId):
            guard eznNext.eznRecords.contains(where: { $0.id == eznId }) else { throw EZNAppError.eznNotFound }
            eznNext.eznRecords.removeAll { $0.id == eznId }
        case .eznSeed(let eznSeeded):
            guard eznNext.eznRecords.isEmpty else { throw EZNAppError.eznConflict }
            eznNext.eznRecords = eznSeeded
        }
        return eznNext
    }
}
