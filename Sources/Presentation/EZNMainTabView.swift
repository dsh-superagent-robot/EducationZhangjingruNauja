// Architecture: EventDrivenState
// Layer: Presentation

import SwiftUI

struct EZNMainTabView: View {
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @EnvironmentObject private var eznMembership: EZNMembershipStore
    @StateObject private var eznContentPlayer = EZNContentPlayer()
    @State private var eznSelection = 0
    @State private var eznHomePath = NavigationPath()
    @State private var eznSchedulePath = NavigationPath()
    @State private var eznLearningPath = NavigationPath()
    @State private var eznProfilePath = NavigationPath()

    private var eznIsRoot: Bool {
        switch eznSelection {
        case 0: return eznHomePath.isEmpty
        case 1: return eznSchedulePath.isEmpty
        case 2: return eznLearningPath.isEmpty
        default: return eznProfilePath.isEmpty
        }
    }

    var body: some View {
        ZStack {
            eznTabContent(0) {
                NavigationStack(path: $eznHomePath) {
                    EZNHomeScreen(eznSelectTab: { eznSelection = $0 })
                        .navigationDestination(for: EZNAppRoute.self) { EZNRouteView(eznRoute: $0) }
                }
            }
            eznTabContent(1) {
                NavigationStack(path: $eznSchedulePath) {
                    EZNScheduleScreen()
                        .navigationDestination(for: EZNAppRoute.self) { EZNRouteView(eznRoute: $0) }
                }
            }
            eznTabContent(2) {
                NavigationStack(path: $eznLearningPath) {
                    EZNLearningScreen()
                        .navigationDestination(for: EZNAppRoute.self) { EZNRouteView(eznRoute: $0) }
                }
            }
            eznTabContent(3) {
                NavigationStack(path: $eznProfilePath) {
                    EZNProfileScreen(eznSelectTab: { eznSelection = $0 })
                        .navigationDestination(for: EZNAppRoute.self) { EZNRouteView(eznRoute: $0) }
                }
            }
        }
        .environmentObject(eznContentPlayer)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if eznIsRoot {
                EZNTabBar(eznSelection: $eznSelection)
                    .background(Color.white.ignoresSafeArea(edges: .bottom))
            }
        }
        .background(EZNTheme.tabBar)
        .onOpenURL { eznRoute in
            eznHandleDeepLink(eznRoute)
        }
        .task {
            if let eznLaunchRoute = UserDefaults.standard.string(forKey: "eznLaunchRoute"),
               let eznURL = URL(string: eznLaunchRoute) {
                eznHandleDeepLink(eznURL)
            }
        }
    }

    private func eznHandleDeepLink(_ eznURL: URL) {
        guard let eznHost = eznURL.host?.lowercased() else { return }
        switch eznHost {
        case "home": eznSelection = 0
        case "schedule": eznSelection = 1
        case "learning": eznSelection = 2
        case "profile": eznSelection = 3
        case "paywall": eznMembership.eznIsPaywallPresented = true
        case "content": eznPushRoute(.eznContent)
        case "points": eznPushRoute(.eznPoints)
        case "store": eznPushRoute(.eznPointsStore)
        case "tasks": eznPushRoute(.eznTaskCenter)
        case "coupons": eznPushRoute(.eznCoupons)
        case "assets": eznPushRoute(.eznAssetsClassHour)
        case "orders": eznPushRoute(.eznOrders(""))
        case "lottery": eznPushRoute(.eznLottery)
        case "trial": eznPushRoute(.eznTrial)
        case "about": eznPushRoute(.eznAbout)
        case "teachers": eznPushRoute(.eznTeachers)
        case "addresses": eznPushRoute(.eznAddresses)
        case "feedback": eznPushRoute(.eznFeedback)
        case "city": eznPushRoute(.eznCityPicker)
        case "makeup": eznPushRoute(.eznAssetsMakeup)
        case "assessment": eznPushRoute(.eznAssetsAssessment)
        case "redemption": eznPushRoute(.eznRedemption)
        case "follows": eznPushRoute(.eznFollows)
        case "taskhistory": eznPushRoute(.eznTaskHistory)
        case "student":
            if let eznCode = eznQueryValue(eznURL, "code") { eznPushRoute(.eznStudentForm(eznCode)) }
        case "course":
            if let eznCode = eznQueryValue(eznURL, "code") { eznPushRoute(.eznCourse(eznCode)) }
        case "unit":
            if let eznCode = eznQueryValue(eznURL, "code") { eznPushRoute(.eznUnit(eznCode)) }
        case "lesson":
            if let eznCode = eznQueryValue(eznURL, "code") { eznPushRoute(.eznLesson(eznCode)) }
        case "homework":
            if let eznCode = eznQueryValue(eznURL, "code") { eznPushRoute(.eznHomework(eznCode)) }
        case "report":
            if let eznCode = eznQueryValue(eznURL, "code") { eznPushRoute(.eznLearningReport(eznCode)) }
        case "package":
            if let eznCode = eznQueryValue(eznURL, "code") { eznPushRoute(.eznClassPackage(eznCode)) }
        case "product":
            if let eznCode = eznQueryValue(eznURL, "code") { eznPushRoute(.eznPointsProduct(eznCode)) }
        case "replay":
            if let eznCode = eznQueryValue(eznURL, "code") { eznPushRoute(.eznReplay(eznCode)) }
        case "book":
            if let eznCode = eznQueryValue(eznURL, "code") { eznPushRoute(.eznContentBook(eznCode)) }
        case "bookvip": eznPushRoute(.eznContentBook("BK-03"))
        case "replayvip": eznPushRoute(.eznReplay("CLS-001"))
        default: break
        }
    }

    private func eznQueryValue(_ eznURL: URL, _ eznName: String) -> String? {
        guard let eznComponents = URLComponents(url: eznURL, resolvingAgainstBaseURL: false) else { return nil }
        return eznComponents.queryItems?.first { $0.name == eznName }?.value
    }

    private func eznPushRoute(_ eznRoute: EZNAppRoute) {
        eznSelection = 0
        eznHomePath = NavigationPath()
        eznHomePath.append(eznRoute)
    }

    @ViewBuilder
    private func eznTabContent<Content: View>(_ eznIndex: Int, @ViewBuilder eznContent: () -> Content) -> some View {
        eznContent()
            .opacity(eznSelection == eznIndex ? 1 : 0)
            .allowsHitTesting(eznSelection == eznIndex)
            .accessibilityHidden(eznSelection != eznIndex)
            .zIndex(eznSelection == eznIndex ? 1 : 0)
    }
}

struct EZNTabBar: View {
    @Binding var eznSelection: Int

    private let eznItems: [(String, String, String)] = [
        ("house", "house.fill", "首页"),
        ("calendar", "calendar", "课表"),
        ("sparkles", "sparkles", "学习"),
        ("person", "person.fill", "我的")
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(eznItems.enumerated()), id: \.offset) { eznIndex, eznItem in
                Button {
                    if eznSelection != eznIndex {
                        eznSelection = eznIndex
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: eznSelection == eznIndex ? eznItem.1 : eznItem.0)
                            .font(.system(size: 20, weight: eznSelection == eznIndex ? .semibold : .regular))
                        Text(eznItem.2)
                            .font(.system(size: 10, weight: eznSelection == eznIndex ? .semibold : .regular))
                    }
                    .foregroundStyle(eznSelection == eznIndex ? EZNTheme.primary : EZNTheme.textSecondary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(eznItem.2)
                .accessibilityAddTraits(eznSelection == eznIndex ? .isSelected : [])
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 4)
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .overlay(alignment: .top) {
            Rectangle().fill(EZNTheme.divider).frame(height: 0.5)
        }
    }
}

struct EZNRouteView: View {
    let eznRoute: EZNAppRoute
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @Environment(\.dismiss) private var eznDismiss

    var body: some View {
        eznDestination
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        eznDismiss()
                    } label: {
                        HStack(spacing: 2) {
                            Image(systemName: "chevron.left")
                            Text("返回")
                        }
                        .font(.system(size: 14))
                        .foregroundStyle(EZNTheme.primary)
                        .contentShape(Rectangle())
                    }
                }
            }
    }

    @ViewBuilder
    private var eznDestination: some View {
        switch eznRoute {
        case .eznPolicy(let eznKind): EZNPolicyScreen(eznKind: eznKind)
        case .eznAbout: EZNAboutScreen()
        case .eznClassSelection(let eznCode): EZNClassSelectionScreen(eznCourseCode: eznCode)
        case .eznWishClass(let eznCode): EZNWishClassScreen(eznCourseCode: eznCode)
        case .eznCourses: EZNCoursesScreen()
        case .eznCourse(let eznCode): EZNCourseDetailScreen(eznCourseCode: eznCode)
        case .eznUnit(let eznCode): EZNUnitDetailScreen(eznUnitCode: eznCode)
        case .eznLesson(let eznCode): EZNLessonDetailScreen(eznLessonCode: eznCode)
        case .eznHomework(let eznCode): EZNHomeworkScreen(eznClassroomCode: eznCode)
        case .eznHomeworkDetail(let eznCode): EZNHomeworkDetailScreen(eznHomeworkCode: eznCode)
        case .eznLearningReport(let eznCode): EZNLearningReportDetailScreen(eznReportCode: eznCode)
        case .eznTeachers: EZNTeachersScreen()
        case .eznFollows: EZNFollowsScreen()
        case .eznOrders(let eznType): EZNOrdersScreen(eznInitialType: eznType)
        case .eznOrder(let eznCode): EZNOrderDetailScreen(eznOrderCode: eznCode)
        case .eznClassPackage(let eznCode): EZNClassPackageScreen(eznPackageCode: eznCode)
        case .eznAssetsClassHour: EZNClassHourScreen()
        case .eznAssetsMakeup: EZNAssetsMakeupScreen()
        case .eznMakeupRules: EZNMakeupRulesScreen()
        case .eznAssetsAssessment: EZNAssetsAssessmentScreen()
        case .eznAssessmentRules: EZNAssessmentRulesScreen()
        case .eznPoints: EZNPointsScreen()
        case .eznPointsLedger: EZNPointsLedgerScreen()
        case .eznPointsStore: EZNPointsStoreScreen()
        case .eznPointsProduct(let eznCode): EZNPointsProductScreen(eznProductCode: eznCode)
        case .eznPointsRules: EZNPointsRulesScreen()
        case .eznCoupons: EZNCouponsScreen()
        case .eznRedemption: EZNRedemptionScreen()
        case .eznTaskCenter: EZNTaskCenterScreen()
        case .eznTaskHistory: EZNTaskHistoryScreen()
        case .eznTaskRules: EZNTaskRulesScreen()
        case .eznTaskUpload(let eznCode): EZNTaskUploadScreen(eznTaskCode: eznCode)
        case .eznReferrals: EZNReferralsScreen()
        case .eznPoster(let eznCode):
            EZNPosterScreen(eznTask: eznStore.eznRecords.first { $0.kind == .task && $0.code == eznCode } ?? EZNRecord(
                kind: .task,
                code: eznCode,
                title: "邀请好友一起学",
                detail: "邀请好友注册或试听，双方均可获得积分奖励。",
                status: "active",
                metadata: ["shareStatus": "shared", "reward": "300"]
            ))
        case .eznAddresses: EZNAddressesScreen()
        case .eznAddressForm(let eznCode): EZNAddressFormScreen(eznAddressCode: eznCode)
        case .eznFeedback: EZNFeedbackScreen()
        case .eznFeedbackForm(let eznType): EZNFeedbackFormScreen(eznCategory: eznType)
        case .eznContent: EZNContentHomeScreen()
        case .eznContentCategory(let eznType): EZNContentCategoryScreen(eznCategory: eznType)
        case .eznContentBook(let eznCode): EZNContentBookScreen(eznBookCode: eznCode)
        case .eznLottery: EZNLotteryScreen()
        case .eznLotteryRecords: EZNLotteryRecordsScreen()
        case .eznTrial: EZNTrialLandingScreen()
        case .eznCityPicker: EZNClusterCityScreen()
        case .eznReplay(let eznCode): EZNReplayScreen(eznClassroomCode: eznCode)
        case .eznStudentForm(let eznCode): EZNStudentFormScreen(eznStudentCode: eznCode)
        }
    }
}
