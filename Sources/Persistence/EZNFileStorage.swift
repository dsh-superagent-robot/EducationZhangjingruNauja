// Architecture: EventDrivenState
// Layer: Data

import Foundation

actor EZNFileStorage: EZNRepository {
    private let eznUrl: URL
    private var eznCached: EZNSnapshot?

    init(eznUrl: URL) {
        self.eznUrl = eznUrl
    }

    func eznLoad() throws -> EZNSnapshot {
        if let eznCached { return eznCached }
        guard FileManager.default.fileExists(atPath: eznUrl.path) else {
            let eznEmpty = EZNSnapshot(eznRevision: 0, eznRecords: [], eznEvents: [])
            eznCached = eznEmpty
            return eznEmpty
        }
        let eznData = try Data(contentsOf: eznUrl)
        let eznDecoder = JSONDecoder()
        eznDecoder.dateDecodingStrategy = .iso8601
        let eznEnvelope = try eznDecoder.decode(EZNDiskEnvelope.self, from: eznData)
        guard eznEnvelope.eznSchemaVersion == 1 else { throw EZNAppError.eznCorruptData }
        try EZNEditRules.eznValidate(eznEnvelope.eznSnapshot)
        eznCached = eznEnvelope.eznSnapshot
        return eznEnvelope.eznSnapshot
    }

    func eznCommit(_ eznCandidate: EZNSnapshot, eznExpected eznRevision: Int) throws -> EZNSnapshot {
        let eznSaved = try eznLoad()
        guard eznSaved.eznRevision == eznRevision, eznCandidate.eznRevision == eznRevision,
              eznRevision < Int.max else { throw EZNAppError.eznConflict }
        try EZNEditRules.eznValidate(eznCandidate)
        var eznNext = eznCandidate
        eznNext.eznRevision += 1
        let eznEncoder = JSONEncoder()
        eznEncoder.dateEncodingStrategy = .iso8601
        let eznPayload = try eznEncoder.encode(EZNDiskEnvelope(eznSchemaVersion: 1, eznSnapshot: eznNext))
        try FileManager.default.createDirectory(
            at: eznUrl.deletingLastPathComponent(), withIntermediateDirectories: true
        )
        try eznPayload.write(to: eznUrl, options: .atomic)
        eznCached = eznNext
        return eznNext
    }
}
