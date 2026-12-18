// Architecture: EventDrivenState
// Layer: Application

import SwiftUI

@main
struct EducationZhangjingruNaujaApp: App {
    @StateObject private var eznSettings: EZNAppSettings
    @StateObject private var eznStore: EZNWorkspaceStore
    @StateObject private var eznMembership = EZNMembershipStore()

    init() {
        let eznSettings = EZNAppSettings()
        _eznSettings = StateObject(wrappedValue: eznSettings)
        _eznStore = StateObject(wrappedValue: EZNWorkspaceStore(eznSettings: eznSettings))
    }

    var body: some Scene {
        WindowGroup {
            EZNRootView()
                .environmentObject(eznSettings)
                .environmentObject(eznStore)
                .environmentObject(eznMembership)
                .preferredColorScheme(.light)
        }
    }
}
