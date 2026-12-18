// Architecture: EventDrivenState
// Layer: Presentation

import Foundation

@MainActor
final class EZNAppSettings: ObservableObject {
    private enum EZNKey {
        static let privacy = "ezn.privacy.agreed"
        static let onboarding = "ezn.onboarding.completed"
        static let student = "ezn.student.selected"
        static let city = "ezn.city.selected"
        static let lastPopupDay = "ezn.popup.lastDay"
        static let lastPromo = "ezn.promo.lastShown"
    }

    private let eznDefaults: UserDefaults

    @Published var eznPrivacyAgreed: Bool {
        didSet { eznDefaults.set(eznPrivacyAgreed, forKey: EZNKey.privacy) }
    }
    @Published var eznOnboardingCompleted: Bool {
        didSet { eznDefaults.set(eznOnboardingCompleted, forKey: EZNKey.onboarding) }
    }
    @Published var eznSelectedStudentCode: String {
        didSet { eznDefaults.set(eznSelectedStudentCode, forKey: EZNKey.student) }
    }
    @Published var eznSelectedCity: String {
        didSet { eznDefaults.set(eznSelectedCity, forKey: EZNKey.city) }
    }
    @Published var eznLastPopupDay: String {
        didSet { eznDefaults.set(eznLastPopupDay, forKey: EZNKey.lastPopupDay) }
    }

    init(eznDefaults: UserDefaults = .standard) {
        self.eznDefaults = eznDefaults
        self.eznPrivacyAgreed = eznDefaults.bool(forKey: EZNKey.privacy)
        self.eznOnboardingCompleted = eznDefaults.bool(forKey: EZNKey.onboarding)
        self.eznSelectedStudentCode = eznDefaults.string(forKey: EZNKey.student) ?? "STU-001"
        self.eznSelectedCity = eznDefaults.string(forKey: EZNKey.city) ?? "北京市"
        self.eznLastPopupDay = eznDefaults.string(forKey: EZNKey.lastPopupDay) ?? ""
    }

    func eznResetOnboarding() {
        eznOnboardingCompleted = false
    }
}
