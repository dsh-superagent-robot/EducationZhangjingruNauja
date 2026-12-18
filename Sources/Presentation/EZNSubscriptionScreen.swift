// Architecture: EventDrivenState
// Layer: Presentation

import SwiftUI

struct EZNSubscriptionScreen: View {
    enum EZNContext {
        case member
        case onboarding
    }

    @EnvironmentObject private var eznMembership: EZNMembershipStore
    @Environment(\.dynamicTypeSize) private var eznDynamicType
    @Environment(\.dismiss) private var eznDismiss
    @Environment(\.openURL) private var eznOpenURL
    @State private var eznPolicy: EZNPolicyKind?

    let eznContext: EZNContext
    var eznOnClose: (() -> Void)?

    var body: some View {
        GeometryReader { eznProxy in
            let eznHeight = eznProxy.size.height
            let eznCompact = eznHeight < 720
            let eznNeedsScroll = eznDynamicType.isAccessibilitySize

            Group {
                if eznNeedsScroll {
                    ScrollView(showsIndicators: false) {
                        eznContent(eznCompact: eznCompact)
                    }
                } else {
                    eznContent(eznCompact: eznCompact)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                LinearGradient(
                    colors: [Color.eznHex(0xF3F8FF), Color.white, Color.eznHex(0xEEF4FF)],
                    startPoint: .top, endPoint: .bottom
                )
                .ignoresSafeArea()
            )
            .overlay(alignment: .topLeading) {
                Button {
                    eznClose()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(EZNTheme.textPrimary)
                        .frame(width: 36, height: 36)
                        .background(.white.opacity(0.9))
                        .clipShape(Circle())
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .padding(.leading, 18)
                .padding(.top, 10)
                .accessibilityLabel("关闭")
            }
        }
        .sheet(item: $eznPolicy) { eznKind in
            NavigationStack { EZNPolicyScreen(eznKind: eznKind) }
        }
        .onChange(of: eznMembership.eznIsEntitled) { eznNewValue in
            if eznNewValue, eznContext == .onboarding {
                eznOnClose?()
            }
        }
        .task {
            await eznMembership.eznStart()
        }
    }

    private func eznContent(eznCompact: Bool) -> some View {
        VStack(spacing: eznCompact ? 10 : 16) {
            eznHero(eznCompact: eznCompact)

            VStack(spacing: eznCompact ? 3 : 5) {
                Text("开启单词卡会员")
                    .font(.system(size: eznCompact ? 24 : 28, weight: .bold))
                    .foregroundStyle(EZNTheme.textPrimary)
                Text("专属内容与回放，陪孩子把每一次学习坚持下去")
                    .font(.system(size: 13))
                    .foregroundStyle(EZNTheme.textSecondary)
                    .multilineTextAlignment(.center)
            }

            eznBenefits(eznCompact: eznCompact)

            eznPlanPicker(eznCompact: eznCompact)

            Button {
                Task { await eznMembership.eznPurchaseSelected() }
            } label: {
                if eznMembership.eznIsPurchasing {
                    ProgressView().tint(.white)
                } else {
                    Text("立即开通 · \(eznSelectedPlan.eznPrice)/\(eznSelectedPlan.eznPeriod == "每周" ? "周" : "年")")
                }
            }
            .buttonStyle(EZNPrimaryButtonStyle(eznHeight: eznCompact ? 46 : 50))
            .disabled(eznMembership.eznIsPurchasing)
            .padding(.horizontal, 20)

            HStack(spacing: 18) {
                Button("恢复购买") {
                    Task { await eznMembership.eznRestore() }
                }
                Button("会员服务条款") { eznPolicy = .course }
                Button("隐私政策") { eznPolicy = .privacy }
            }
            .font(.system(size: 11))
            .foregroundStyle(EZNTheme.textSecondary)
            .buttonStyle(.plain)
            .disabled(eznMembership.eznIsPurchasing)

            Text("订阅将自动续订，可随时在系统设置中取消。购买即表示同意相关条款。")
                .font(.system(size: 10))
                .foregroundStyle(EZNTheme.textSecondary.opacity(0.85))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .padding(.bottom, eznCompact ? 8 : 16)
        }
        .padding(.top, eznCompact ? 46 : 56)
        .frame(maxWidth: .infinity)
    }

    private func eznHero(eznCompact: Bool) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(LinearGradient(
                    colors: [Color.eznHex(0x0B4E93), Color.eznHex(0x2077C9), Color.eznHex(0x7EB8FF)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ))
            Circle()
                .fill(.white.opacity(0.1))
                .frame(width: 190, height: 190)
                .offset(x: 130, y: -60)
            Circle()
                .fill(.white.opacity(0.08))
                .frame(width: 110, height: 110)
                .offset(x: -150, y: 80)
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Image(systemName: "crown.fill").foregroundStyle(EZNTheme.gold)
                        Text("单词卡 · 会员")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.9))
                    }
                    Text("把课堂带回家")
                        .font(.system(size: eznCompact ? 20 : 23, weight: .bold))
                        .foregroundStyle(.white)
                    Text("绘本、儿歌与课堂回放\n随时打开，随时学习")
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.82))
                        .lineSpacing(3)
                }
                Spacer(minLength: 0)
                ZStack {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(.white.opacity(0.16))
                        .frame(width: eznCompact ? 88 : 104, height: eznCompact ? 100 : 116)
                    VStack(spacing: 8) {
                        Image(systemName: "book.pages.fill")
                            .font(.system(size: 25))
                            .foregroundStyle(.white)
                        Image(systemName: "music.note.list")
                            .font(.system(size: 20))
                            .foregroundStyle(EZNTheme.gold)
                        Image(systemName: "play.rectangle.fill")
                            .font(.system(size: 20))
                            .foregroundStyle(.white.opacity(0.9))
                    }
                }
            }
            .padding(.horizontal, 22)
            .padding(.vertical, eznCompact ? 16 : 20)
        }
        .frame(height: eznCompact ? 142 : 170)
        .padding(.horizontal, 20)
        .shadow(color: EZNTheme.primary.opacity(0.16), radius: 18, y: 10)
    }

    private func eznBenefits(eznCompact: Bool) -> some View {
        let eznItems: [(String, String, String)] = [
            ("play.rectangle.on.rectangle", "无限课堂回放", "随时复习每一节课"),
            ("books.vertical.fill", "会员专属绘本", "精选分级阅读内容"),
            ("music.note", "经典儿歌畅听", "磨耳朵，练语感"),
            ("sparkles", "学习报告留存", "成长轨迹清晰可见")
        ]
        return LazyVGrid(
            columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)],
            spacing: eznCompact ? 8 : 10
        ) {
            ForEach(eznItems, id: \.1) { eznItem in
                HStack(spacing: 10) {
                    Image(systemName: eznItem.0)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(EZNTheme.primary)
                        .frame(width: 32, height: 32)
                        .background(EZNTheme.paleBlue)
                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(eznItem.1)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(EZNTheme.textPrimary)
                        Text(eznItem.2)
                            .font(.system(size: 10))
                            .foregroundStyle(EZNTheme.textSecondary)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 0)
                }
                .padding(eznCompact ? 8 : 10)
                .background(.white.opacity(0.9))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
        .padding(.horizontal, 20)
    }

    private func eznPlanPicker(eznCompact: Bool) -> some View {
        HStack(spacing: 12) {
            ForEach(eznMembership.eznPlans) { eznPlan in
                let eznSelected = eznMembership.eznSelectedPlanID == eznPlan.id
                Button {
                    eznMembership.eznSelectedPlanID = eznPlan.id
                } label: {
                    VStack(alignment: .leading, spacing: 5) {
                        HStack {
                            Text(eznPlan.eznName)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(EZNTheme.textPrimary)
                            Spacer()
                            if !eznPlan.eznBadge.isEmpty {
                                Text(eznPlan.eznBadge)
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 3)
                                    .background(EZNTheme.danger)
                                    .clipShape(Capsule())
                            }
                        }
                        HStack(alignment: .firstTextBaseline, spacing: 2) {
                            Text(eznPlan.eznPrice)
                                .font(.system(size: eznCompact ? 20 : 23, weight: .bold))
                                .foregroundStyle(EZNTheme.primary)
                            Text("/\(eznPlan.eznPeriod)")
                                .font(.system(size: 10))
                                .foregroundStyle(EZNTheme.textSecondary)
                        }
                        Text(eznPlan.eznDescription)
                            .font(.system(size: 9))
                            .foregroundStyle(EZNTheme.textSecondary)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(eznSelected ? EZNTheme.paleBlue : .white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(eznSelected ? EZNTheme.primary : EZNTheme.divider, lineWidth: eznSelected ? 2 : 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 20)
    }

    private var eznSelectedPlan: EZNMembershipPlan {
        eznMembership.eznPlans.first { $0.id == eznMembership.eznSelectedPlanID }
            ?? eznMembership.eznPlans[0]
    }

    private func eznClose() {
        if let eznOnClose {
            eznOnClose()
        } else {
            eznMembership.eznCancelPaywall()
        }
    }
}
