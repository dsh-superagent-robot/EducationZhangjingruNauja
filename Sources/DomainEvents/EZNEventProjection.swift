// Architecture: EventDrivenState
// Layer: Domain

import Foundation

enum EZNEventProjection {
    static func eznRebuild(_ eznEvents: [EZNDomainEvent]) throws -> [EZNRecord] {
        var eznState = EZNSnapshot(eznRevision: 0, eznRecords: [], eznEvents: [])
        for eznEvent in eznEvents {
            eznState = try EZNEditRules.eznApply(eznEvent.eznChange, eznTo: eznState)
        }
        return eznState.eznRecords
    }
}
