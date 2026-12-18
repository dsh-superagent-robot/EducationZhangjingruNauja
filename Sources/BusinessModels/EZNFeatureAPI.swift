// Architecture: EventDrivenState
// Layer: Domain

import Foundation

protocol EZNFeatureAPI: Sendable {
    func eznLoad() async throws -> EZNSnapshot
    func eznChange(_ eznCommand: EZNChange) async throws -> EZNSnapshot
    func eznSeedIfNeeded(_ eznRecords: [EZNRecord]) async throws -> EZNSnapshot
}
