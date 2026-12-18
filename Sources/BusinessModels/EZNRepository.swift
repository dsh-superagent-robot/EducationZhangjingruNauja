// Architecture: EventDrivenState
// Layer: Domain

import Foundation

protocol EZNRepository: Sendable {
    func eznLoad() async throws -> EZNSnapshot
    func eznCommit(_ eznCandidate: EZNSnapshot, eznExpected eznRevision: Int) async throws -> EZNSnapshot
}

