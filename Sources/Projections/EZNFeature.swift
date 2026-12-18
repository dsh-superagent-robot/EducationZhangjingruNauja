// Architecture: EventDrivenState
// Layer: Domain

import Foundation

actor EZNFeature: EZNFeatureAPI {
    private let eznRepository: any EZNRepository

    init(eznRepository: any EZNRepository) {
        self.eznRepository = eznRepository
    }

    func eznLoad() async throws -> EZNSnapshot {
        let eznSaved = try await eznRepository.eznLoad()
        guard try EZNEventProjection.eznRebuild(eznSaved.eznEvents) == eznSaved.eznRecords else {
            throw EZNAppError.eznCorruptData
        }
        return eznSaved
    }

    func eznChange(_ eznCommand: EZNChange) async throws -> EZNSnapshot {
        let eznSaved = try await eznLoad()
        var eznNext = try EZNEditRules.eznApply(eznCommand, eznTo: eznSaved)
        eznNext.eznEvents.append(EZNDomainEvent(eznChange: eznCommand))
        return try await eznRepository.eznCommit(eznNext, eznExpected: eznSaved.eznRevision)
    }

    func eznSeedIfNeeded(_ eznRecords: [EZNRecord]) async throws -> EZNSnapshot {
        let eznSaved = try await eznLoad()
        guard eznSaved.eznRecords.isEmpty else { return eznSaved }
        return try await eznChange(.eznSeed(eznRecords))
    }
}
