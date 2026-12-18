// Architecture: EventDrivenState
// Layer: Application

import Foundation

enum EZNAssembly {
    static func eznMake(eznUrl: URL) throws -> any EZNFeatureAPI {
        try eznMake(eznRepository: EZNFileStorage(eznUrl: eznUrl))
    }

    static func eznMake(eznRepository: any EZNRepository) throws -> any EZNFeatureAPI {
        return EZNFeature(eznRepository: eznRepository)
    }

    static func eznRecordsUrl() throws -> URL {
        let eznSupport = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let eznIdentity = Bundle.main.bundleIdentifier ?? "EducationZhangjingruNauja"
        let eznFolder = eznSupport.appendingPathComponent(eznIdentity, isDirectory: true)
        try FileManager.default.createDirectory(at: eznFolder, withIntermediateDirectories: true)
        return eznFolder.appendingPathComponent("ezn-records.json")
    }
}
