// Architecture: EventDrivenState
// Layer: Presentation

import SwiftUI

struct EZNHomeScreen: View {
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @EnvironmentObject private var eznSettings: EZNAppSettings
    @EnvironmentObject private var eznMembership: EZNMembershipStore
    let eznSelectTab: (Int) -> Void

    @State private var eznBannerIndex = 0
    @State private var eznShowStudents = false
    @State private var eznShowMessage = true
    @State private var eznShowNotification = false
    @State private var eznShowTrialOffer = false
    @State private var eznShowCouponOffer = false
    @State private var eznShowCoupons = false
    @State private var eznShowTrialRoute = false
    @State private var eznShowLearningGuide = false
    @State private var eznShowReferralOffer = false
    @State private var eznShowReferralsRoute = false
    @AppStorage("ezn.learning.guide.shown") private var eznLearningGuideShown = false
    @AppStorage("ezn.referral.lastShown") private var eznReferralShownAt = 0.0
    @State private var eznDidSchedulePopup = false

    private let eznBanners: [(String, String, String, [Color])] = [
        ("新学期 · 成长计划", "为孩子安排一周两次的稳定课堂", "sparkles", [Color.eznHex(0x0A4D97), Color.eznHex(0x3C8DDB)]),
        ("课堂回放已更新", "Unit 1 · Lesson 2 精彩回顾", "play.rectangle.fill", [Color.eznHex(0x365BC4), Color.eznHex(0x86A9FF)]),
        ("会员专属绘本", "本周上新 4 本分级读物", "books.vertical.fill", [Color.eznHex(0xB8542D), Color.eznHex(0xF3A36D)])
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                eznHeader
                eznStudentBar
                eznBannerCarousel
                eznQuickActions
                eznSmallBanners
                eznHomeworkBlock
                eznFeatureCards
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationBarHidden(true)
        .overlay(alignment: .top) {
            if eznShowMessage, let eznMessage = eznStore.eznAll(.notification).first {
                eznMessageBar(eznMessage)
                    .padding(.horizontal, 12)
                    .padding(.top, 4)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .sheet(isPresented: $eznShowStudents) {
            EZNStudentPickerSheet()
                .presentationDetents([.medium])
        }
        .sheet(isPresented: $eznShowNotification) {
            EZNNotificationSheet()
        }
        .sheet(isPresented: $eznShowTrialOffer) {
            EZNTrialOfferSheet(eznOnStart: {
                eznShowTrialOffer = false
                eznSettings.eznLastPopupDay = Date().eznDayString()
                eznShowTrialRoute = true
            })
        }
        .sheet(isPresented: $eznShowCouponOffer) {
            EZNCouponOfferSheet(eznOnUse: {
                eznShowCouponOffer = false
                eznShowCoupons = true
            })
        }
        .navigationDestination(isPresented: $eznShowCoupons) { EZNCouponsScreen() }
        .navigationDestination(isPresented: $eznShowTrialRoute) { EZNTrialLandingScreen() }
        .navigationDestination(isPresented: $eznShowReferralsRoute) { EZNReferralsScreen() }
        .sheet(isPresented: $eznShowLearningGuide) {
            EZNLearningGuideSheet {
                eznLearningGuideShown = true
                eznShowLearningGuide = false
            }
            .presentationDetents([.height(320)])
        }
        .sheet(isPresented: $eznShowReferralOffer) {
            EZNReferralOfferSheet(eznOnView: {
                eznShowReferralOffer = false
                eznShowReferralsRoute = true
            })
            .presentationDetents([.height(360)])
        }
        .task {
            eznSchedulePopupIfNeeded()
            try? await Task.sleep(nanoseconds: 10_000_000_000)
            withAnimation(.easeInOut(duration: 0.3)) { eznShowMessage = false }
        }
        .task(id: eznBannerIndex) {
            try? await Task.sleep(nanoseconds: 4_500_000_000)
            if !Task.isCancelled {
                withAnimation { eznBannerIndex = (eznBannerIndex + 1) % eznBanners.count }
            }
        }
    }

    private var eznHeader: some View {
        HStack(spacing: 10) {
            Image(systemName: "graduationcap.fill")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 36, height: 36)
                .background(
                    LinearGradient(colors: [EZNTheme.primary, EZNTheme.secondaryBlue], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
            VStack(alignment: .leading, spacing: 1) {
                Text("单词卡")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(EZNTheme.textPrimary)
                Text("陪孩子每天进步一点点")
                    .font(.system(size: 10))
                    .foregroundStyle(EZNTheme.textSecondary)
            }
            Spacer()
            Button {
                eznShowNotification = true
            } label: {
                Image(systemName: "bell")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(EZNTheme.textPrimary)
                    .frame(width: 38, height: 38)
                    .background(.white)
                    .clipShape(Circle())
                    .overlay(alignment: .topTrailing) {
                        if eznStore.eznAll(.notification).contains(where: { $0.status == "unread" }) {
                            Circle().fill(EZNTheme.danger).frame(width: 8, height: 8).padding(8)
                        }
                    }
            }
            .buttonStyle(.plain)
        }
        .padding(.top, 6)
    }

    private var eznStudentBar: some View {
        Button {
            eznShowStudents = true
        } label: {
            HStack(spacing: 10) {
                EZNAvatar(eznName: eznStore.eznSelectedStudentName, eznSize: 34)
                VStack(alignment: .leading, spacing: 2) {
                    Text(eznStore.eznSelectedStudentName)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(EZNTheme.textPrimary)
                    Text("\(eznStore.eznSelectedStudent?.subtitle ?? "") · \(eznStore.eznSelectedStudent?.eznValue("level") ?? "G2")")
                        .font(.system(size: 10))
                        .foregroundStyle(EZNTheme.textSecondary)
                }
                Spacer()
                Text("切换学员")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(EZNTheme.primary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(EZNTheme.paleBlue)
                    .clipShape(Capsule())
            }
            .padding(10)
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var eznBannerCarousel: some View {
        TabView(selection: $eznBannerIndex) {
            ForEach(Array(eznBanners.enumerated()), id: \.offset) { eznIndex, eznBanner in
                ZStack(alignment: .bottomLeading) {
                    LinearGradient(colors: eznBanner.3, startPoint: .topLeading, endPoint: .bottomTrailing)
                    Circle().fill(.white.opacity(0.1)).frame(width: 160).offset(x: 130, y: -60)
                    Circle().fill(.white.opacity(0.08)).frame(width: 90).offset(x: 160, y: 50)
                    VStack(alignment: .leading, spacing: 7) {
                        Text(eznBanner.0)
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(.white)
                        Text(eznBanner.1)
                            .font(.system(size: 11))
                            .foregroundStyle(.white.opacity(0.82))
                        HStack(spacing: 4) {
                            Text("去看看").font(.system(size: 10, weight: .semibold))
                            Image(systemName: "arrow.right").font(.system(size: 9, weight: .semibold))
                        }
                        .foregroundStyle(EZNTheme.primary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(.white)
                        .clipShape(Capsule())
                        .padding(.top, 3)
                    }
                    .padding(20)
                    Image(systemName: eznBanner.2)
                        .font(.system(size: 54, weight: .light))
                        .foregroundStyle(.white.opacity(0.28))
                        .padding(.trailing, 24)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .trailing)
                }
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .padding(.horizontal, 2)
                .tag(eznIndex)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .frame(height: 168)
        .overlay(alignment: .bottom) {
            HStack(spacing: 5) {
                ForEach(0..<eznBanners.count, id: \.self) { eznIndex in
                    Capsule()
                        .fill(eznIndex == eznBannerIndex ? Color.white : Color.white.opacity(0.45))
                        .frame(width: eznIndex == eznBannerIndex ? 16 : 5, height: 5)
                }
            }
            .padding(.bottom, 10)
        }
    }

    private var eznQuickActions: some View {
        let eznActions: [(String, String, EZNAction)] = [
            ("calendar", "课表", .tab(1)),
            ("books.vertical", "内容专区", .route(.eznContent)),
            ("star.circle", "积分商城", .route(.eznPointsStore)),
            ("mic", "免费试听", .route(.eznTrial)),
            ("crown", "会员中心", .member)
        ]
        return HStack(spacing: 4) {
            ForEach(Array(eznActions.enumerated()), id: \.offset) { _, eznAction in
                if case .route(let eznRoute) = eznAction.2 {
                    NavigationLink(value: eznRoute) {
                        eznQuickActionLabel(eznAction.0, eznAction.1)
                    }
                    .buttonStyle(.plain)
                } else {
                    Button {
                        eznPerform(eznAction.2)
                    } label: {
                        eznQuickActionLabel(eznAction.0, eznAction.1)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 4)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }


    private func eznQuickActionLabel(_ eznIcon: String, _ eznTitle: String) -> some View {
        VStack(spacing: 7) {
            Image(systemName: eznIcon)
                .font(.system(size: 20, weight: .medium))
                .foregroundStyle(EZNTheme.primary)
                .frame(width: 46, height: 46)
                .background(EZNTheme.paleBlue)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            Text(eznTitle)
                .font(.system(size: 11))
                .foregroundStyle(EZNTheme.textPrimary)
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
    }

    private enum EZNAction {
        case tab(Int)
        case route(EZNAppRoute)
        case member
    }

    private func eznPerform(_ eznAction: EZNAction) {
        switch eznAction {
        case .tab(let eznIndex):
            eznSelectTab(eznIndex)
        case .route(let eznRoute):
            eznPush(eznRoute)
        case .member:
            eznMembership.eznIsPaywallPresented = true
        }
    }

    private var eznSmallBanners: some View {
        HStack(spacing: 10) {
            NavigationLink(value: EZNAppRoute.eznTrial) {
                eznSmallBanner(eznIcon: "gift.fill", eznTitle: "0 元试听", eznSubtitle: "1 对 1 外教体验", eznColor: EZNTheme.orange)
            }
            .buttonStyle(.plain)
            NavigationLink(value: EZNAppRoute.eznTaskCenter) {
                eznSmallBanner(eznIcon: "checkmark.seal.fill", eznTitle: "任务中心", eznSubtitle: "做任务领积分", eznColor: EZNTheme.primary)
            }
            .buttonStyle(.plain)
        }
    }

    private func eznSmallBanner(eznIcon: String, eznTitle: String, eznSubtitle: String, eznColor: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: eznIcon)
                .font(.system(size: 17))
                .foregroundStyle(eznColor)
                .frame(width: 32, height: 32)
                .background(eznColor.opacity(0.12))
                .clipShape(Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(eznTitle).font(.system(size: 12, weight: .semibold)).foregroundStyle(EZNTheme.textPrimary)
                Text(eznSubtitle).font(.system(size: 9)).foregroundStyle(EZNTheme.textSecondary)
            }
            Spacer(minLength: 0)
        }
        .padding(10)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .contentShape(Rectangle())
    }

    @ViewBuilder
    private var eznHomeworkBlock: some View {
        if let eznClassroom = eznStore.eznFinishedClassrooms.first,
           let eznHomework = eznStore.eznHomeworks(eznClassroomCode: eznClassroom.code).first(where: { $0.status == "unfinished" }) {
            VStack(alignment: .leading, spacing: 10) {
                EZNSectionHeader(eznTitle: "课堂作业", eznTrailing: "去完成") {
                    eznPush(.eznHomework(eznClassroom.code))
                }
                NavigationLink(value: EZNAppRoute.eznHomework(eznClassroom.code)) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 8) {
                            EZNAvatar(eznName: eznStore.eznSelectedStudentName, eznSize: 30)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(eznStore.eznSelectedStudentName).font(.system(size: 12, weight: .semibold))
                                Text("上课时间：\((eznClassroom.date ?? Date()).eznFormat("M月d日 HH:mm"))")
                                    .font(.system(size: 9)).foregroundStyle(EZNTheme.textSecondary)
                            }
                            Spacer()
                            EZNTag(eznText: "待上传", eznForeground: EZNTheme.warning, eznBackground: EZNTheme.lightWarning)
                        }
                        HStack(spacing: 8) {
                            Image(systemName: "book.closed.fill").foregroundStyle(EZNTheme.primary)
                            Text(eznClassroom.subtitle).font(.system(size: 12, weight: .medium))
                            Spacer()
                            Image(systemName: "chevron.right").font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                        }
                        Text(eznHomework.title)
                            .font(.system(size: 11))
                            .foregroundStyle(EZNTheme.warning)
                            .padding(8)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(EZNTheme.lightWarning)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                    .padding(12)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var eznFeatureCards: some View {
        VStack(spacing: 10) {
            NavigationLink(value: EZNAppRoute.eznContent) {
                eznFeatureCard(
                    eznTitle: "亲子绘本时光",
                    eznSubtitle: "精选分级绘本，读给孩子听",
                    eznIcon: "book.pages.fill",
                    eznColors: [Color.eznHex(0xFFF0D8), Color.eznHex(0xFFD7A8)]
                )
            }
            .buttonStyle(.plain)
            NavigationLink(value: EZNAppRoute.eznCourses) {
                eznFeatureCard(
                    eznTitle: "查看我的系统课",
                    eznSubtitle: "单元、课次与学习目标全掌握",
                    eznIcon: "graduationcap.fill",
                    eznColors: [Color.eznHex(0xE5F2FF), Color.eznHex(0xBFDFFF)]
                )
            }
            .buttonStyle(.plain)
            NavigationLink(value: EZNAppRoute.eznAssetsClassHour) {
                eznFeatureCard(
                    eznTitle: "学习资产一目了然",
                    eznSubtitle: "课时、补课机会与测评机会",
                    eznIcon: "chart.pie.fill",
                    eznColors: [Color.eznHex(0xE7F8EF), Color.eznHex(0xBFEFD5)]
                )
            }
            .buttonStyle(.plain)
        }
    }

    private func eznFeatureCard(eznTitle: String, eznSubtitle: String, eznIcon: String, eznColors: [Color]) -> some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 5) {
                Text(eznTitle).font(.system(size: 15, weight: .semibold)).foregroundStyle(EZNTheme.textPrimary)
                Text(eznSubtitle).font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                HStack(spacing: 3) {
                    Text("查看详情").font(.system(size: 10, weight: .medium))
                    Image(systemName: "arrow.right").font(.system(size: 9, weight: .semibold))
                }
                .foregroundStyle(EZNTheme.primary)
                .padding(.top, 3)
            }
            Spacer()
            Image(systemName: eznIcon)
                .font(.system(size: 38, weight: .light))
                .foregroundStyle(EZNTheme.primary.opacity(0.55))
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LinearGradient(colors: eznColors, startPoint: .topLeading, endPoint: .bottomTrailing))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .contentShape(Rectangle())
    }

    private func eznMessageBar(_ eznMessage: EZNRecord) -> some View {
        HStack(spacing: 9) {
            Image(systemName: "bell.badge.fill")
                .font(.system(size: 16))
                .foregroundStyle(EZNTheme.warning)
            VStack(alignment: .leading, spacing: 2) {
                Text(eznMessage.title).font(.system(size: 12, weight: .semibold)).foregroundStyle(EZNTheme.textPrimary)
                Text(eznMessage.subtitle).font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary).lineLimit(1)
            }
            Spacer()
            Button {
                withAnimation { eznShowMessage = false }
            } label: {
                Image(systemName: "xmark").font(.system(size: 10, weight: .bold)).foregroundStyle(EZNTheme.textSecondary)
                    .frame(width: 26, height: 26).background(EZNTheme.pageBackground).clipShape(Circle())
            }
            .buttonStyle(.plain)
        }
        .padding(10)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .shadow(color: .black.opacity(0.1), radius: 12, y: 6)
    }

    private func eznPush(_ eznRoute: EZNAppRoute) {
        eznSelectTabRoute(eznRoute)
    }

    private var eznPopupDay: String { Date().eznDayString() }

    private func eznSchedulePopupIfNeeded() {
        guard !eznDidSchedulePopup else { return }
        eznDidSchedulePopup = true
        let eznCouponsAvailable = !eznStore.eznAll(.coupon).filter { $0.status == "20" }.isEmpty
        let eznHasReferral = !eznStore.eznAll(.referral).isEmpty
        let eznTrialMissing = eznStore.eznAll(.trialBooking).filter { $0.status == "booked" }.isEmpty
        let eznSameDay = eznSettings.eznLastPopupDay == eznPopupDay
        let eznReferralCooldownPassed = Date().timeIntervalSince1970 - eznReferralShownAt >= 43_200
        guard !eznSameDay else { return }
        Task {
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            if eznCouponsAvailable {
                eznSettings.eznLastPopupDay = eznPopupDay
                eznShowCouponOffer = true
            } else if !eznLearningGuideShown {
                eznSettings.eznLastPopupDay = eznPopupDay
                eznShowLearningGuide = true
            } else if eznHasReferral && eznReferralCooldownPassed {
                eznSettings.eznLastPopupDay = eznPopupDay
                eznReferralShownAt = Date().timeIntervalSince1970
                eznShowReferralOffer = true
            } else if eznTrialMissing {
                eznSettings.eznLastPopupDay = eznPopupDay
                eznShowTrialOffer = true
            }
        }
    }

    private func eznSelectTabRoute(_ eznRoute: EZNAppRoute) {
        eznStore.eznNotice = "请从对应页面查看\(eznRoute.eznDisplayHint)"
    }
}

private extension EZNAppRoute {
    var eznDisplayHint: String {
        switch self {
        case .eznContent: return "内容专区"
        case .eznPointsStore: return "积分商城"
        case .eznTrial: return "免费试听"
        case .eznTaskCenter: return "任务中心"
        case .eznCourses: return "我的系统课"
        case .eznAssetsClassHour: return "我的课时"
        case .eznHomework: return "课堂作业"
        default: return "相关页面"
        }
    }
}

struct EZNLearningGuideSheet: View {
    let eznOnDismiss: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "sparkles")
                .font(.system(size: 38))
                .foregroundStyle(EZNTheme.primary)
                .frame(width: 80, height: 80)
                .background(EZNTheme.paleBlue)
                .clipShape(Circle())
            Text("学习中心上线").font(.system(size: 21, weight: .bold))
            Text("在底部「学习」中查看每一节课的精彩瞬间、老师反馈与学习报告，陪孩子一起回顾成长。")
                .font(.system(size: 13))
                .foregroundStyle(EZNTheme.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
            Button("知道了") { eznOnDismiss() }
                .buttonStyle(EZNPrimaryButtonStyle())
                .padding(.horizontal, 30)
        }
        .padding(24)
    }
}

struct EZNReferralOfferSheet: View {
    let eznOnView: () -> Void
    @Environment(\.dismiss) private var eznDismiss

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: "person.2.fill")
                .font(.system(size: 34))
                .foregroundStyle(EZNTheme.primary)
                .frame(width: 76, height: 76)
                .background(EZNTheme.paleBlue)
                .clipShape(Circle())
            Text("邀请好友，一起成长").font(.system(size: 21, weight: .bold))
            Text("好友注册或完成试听，双方都可获得积分奖励。分享你的专属海报，让好课程被更多家庭看见。")
                .font(.system(size: 13))
                .foregroundStyle(EZNTheme.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
            Button("查看邀请记录") {
                eznDismiss()
                eznOnView()
            }
            .buttonStyle(EZNPrimaryButtonStyle())
            .padding(.horizontal, 26)
            Button("稍后再说") { eznDismiss() }
                .font(.system(size: 13)).foregroundStyle(EZNTheme.textSecondary)
        }
        .padding(24)
    }
}

struct EZNStudentPickerSheet: View {
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @Environment(\.dismiss) private var eznDismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(eznStore.eznStudents) { eznStudent in
                    Button {
                        eznStore.eznSelectStudent(eznStudent.code)
                        eznDismiss()
                    } label: {
                        HStack(spacing: 12) {
                            EZNAvatar(eznName: eznStudent.title, eznSize: 42)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(eznStudent.title).font(.system(size: 15, weight: .medium))
                                Text("\(eznStudent.subtitle) · \(eznStudent.eznValue("level") ?? "")")
                                    .font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                            }
                            Spacer()
                            if eznStudent.code == eznStore.eznSelectedStudent?.code {
                                Image(systemName: "checkmark.circle.fill").foregroundStyle(EZNTheme.primary)
                            }
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .navigationTitle("选择学员")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct EZNNotificationSheet: View {
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @Environment(\.dismiss) private var eznDismiss

    var body: some View {
        NavigationStack {
            Group {
                if eznStore.eznAll(.notification).isEmpty {
                    EZNEmptyState(eznIcon: "bell.slash", eznTitle: "暂无消息")
                } else {
                    List(eznStore.eznAll(.notification)) { eznItem in
                        VStack(alignment: .leading, spacing: 5) {
                            Text(eznItem.title).font(.system(size: 14, weight: .semibold))
                            Text(eznItem.subtitle).font(.system(size: 12)).foregroundStyle(EZNTheme.textSecondary)
                            Text((eznItem.date ?? Date()).eznFormat("M月d日 HH:mm"))
                                .font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("消息")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { eznDismiss() }
                }
            }
        }
    }
}

struct EZNTrialOfferSheet: View {
    let eznOnStart: () -> Void
    @Environment(\.dismiss) private var eznDismiss

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "gift.fill")
                .font(.system(size: 38))
                .foregroundStyle(EZNTheme.orange)
                .frame(width: 80, height: 80)
                .background(EZNTheme.lightWarning)
                .clipShape(Circle())
            Text("免费试听课").font(.system(size: 22, weight: .bold))
            Text("4-8 岁适龄外教 1 对 1，25 分钟体验课堂。\n预约后课程顾问会在 1 天内与您联系。")
                .font(.system(size: 13))
                .foregroundStyle(EZNTheme.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
            Button("立即预约") {
                eznDismiss()
                eznOnStart()
            }
            .buttonStyle(EZNPrimaryButtonStyle())
            .padding(.horizontal, 24)
            Button("暂不需要") { eznDismiss() }
                .font(.system(size: 13))
                .foregroundStyle(EZNTheme.textSecondary)
        }
        .padding(24)
        .presentationDetents([.medium])
    }
}

struct EZNCouponOfferSheet: View {
    let eznOnUse: () -> Void
    @Environment(\.dismiss) private var eznDismiss

    var body: some View {
        VStack(spacing: 16) {
            Text("限时福利").font(.system(size: 13, weight: .semibold)).foregroundStyle(EZNTheme.warning)
            Text("30 元新客券已到账").font(.system(size: 23, weight: .bold))
            Text("购买系统课或会员时可抵扣，今天使用更划算。")
                .font(.system(size: 13)).foregroundStyle(EZNTheme.textSecondary)
                .multilineTextAlignment(.center)
            HStack(spacing: 20) {
                VStack { Text("¥30").font(.system(size: 30, weight: .bold)).foregroundStyle(EZNTheme.danger); Text("满 199 可用").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary) }
                VStack { Text("4 张").font(.system(size: 30, weight: .bold)).foregroundStyle(EZNTheme.primary); Text("优惠券待使用").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary) }
            }
            .padding(18)
            .frame(maxWidth: .infinity)
            .background(EZNTheme.lightDanger)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            Button {
                eznDismiss()
                eznOnUse()
            } label: {
                Text("去使用").font(.system(size: 16, weight: .semibold)).foregroundStyle(.white)
                    .frame(maxWidth: .infinity).frame(height: 48)
                    .background(EZNTheme.primary).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .buttonStyle(.plain)
            Button("稍后再说") { eznDismiss() }
                .font(.system(size: 13)).foregroundStyle(EZNTheme.textSecondary)
        }
        .padding(24)
        .presentationDetents([.medium])
    }
}
