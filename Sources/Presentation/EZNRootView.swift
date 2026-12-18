// Architecture: EventDrivenState
// Layer: Presentation

import SwiftUI

struct EZNRootView: View {
    @EnvironmentObject private var eznSettings: EZNAppSettings
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @EnvironmentObject private var eznMembership: EZNMembershipStore
    @State private var eznDeclinedPrivacy = false

    var body: some View {
        Group {
            if let eznLoadError = eznStore.eznLoadError {
                eznLoadFailure(eznLoadError)
            } else if !eznStore.eznReady {
                eznLoading
            } else if !eznSettings.eznPrivacyAgreed {
                if eznDeclinedPrivacy {
                    eznDeclined
                } else {
                    EZNPrivacyConsentScreen(eznOnAgree: {
                        eznSettings.eznPrivacyAgreed = true
                    }, eznOnDecline: {
                        eznDeclinedPrivacy = true
                    })
                }
            } else if !eznSettings.eznOnboardingCompleted {
                EZNOnboardingView(eznOnFinish: {
                    eznSettings.eznOnboardingCompleted = true
                })
            } else {
                EZNMainTabView()
            }
        }
        .task {
            await eznStore.eznBootstrap()
            await eznMembership.eznStart()
        }
        .eznToast($eznStore.eznNotice)
        .fullScreenCover(isPresented: $eznMembership.eznIsPaywallPresented) {
            EZNSubscriptionScreen(eznContext: .member)
                .interactiveDismissDisabled(true)
        }
    }

    private var eznLoading: some View {
        ZStack {
            LinearGradient(
                colors: [Color.white, Color.eznHex(0xEAF4FF)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()
            VStack(spacing: 16) {
                Image(systemName: "graduationcap.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(EZNTheme.primary)
                ProgressView()
                Text("正在准备学习空间")
                    .font(.system(size: 14))
                    .foregroundStyle(EZNTheme.textSecondary)
            }
        }
    }

    private func eznLoadFailure(_ eznMessage: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 40))
                .foregroundStyle(EZNTheme.warning)
            Text("学习数据读取失败")
                .font(.system(size: 18, weight: .semibold))
            Text(eznMessage)
                .font(.system(size: 13))
                .foregroundStyle(EZNTheme.textSecondary)
                .multilineTextAlignment(.center)
            Button("重新加载") {
                Task { await eznStore.eznBootstrap() }
            }
            .buttonStyle(EZNPrimaryButtonStyle())
            .padding(.horizontal, 40)
        }
        .padding(24)
    }

    private var eznDeclined: some View {
        VStack(spacing: 16) {
            Image(systemName: "hand.raised.fill")
                .font(.system(size: 42))
                .foregroundStyle(EZNTheme.textSecondary)
            Text("尚未同意隐私政策")
                .font(.system(size: 19, weight: .semibold))
            Text("您选择不同意隐私政策，应用将暂停使用。您可以重新阅读并同意后继续。")
                .font(.system(size: 13))
                .foregroundStyle(EZNTheme.textSecondary)
                .multilineTextAlignment(.center)
            Button("重新阅读") { eznDeclinedPrivacy = false }
                .buttonStyle(EZNPrimaryButtonStyle())
                .padding(.horizontal, 40)
        }
        .padding(24)
    }
}

struct EZNPrivacyConsentScreen: View {
    let eznOnAgree: () -> Void
    let eznOnDecline: () -> Void

    @State private var eznPolicy: EZNPolicyKind?
    @State private var eznScrolled = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.eznHex(0xF9FCFF), Color.white],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            VStack(spacing: 0) {
                Spacer(minLength: 28)
                VStack(spacing: 18) {
                    Image(systemName: "graduationcap.fill")
                        .font(.system(size: 46))
                        .foregroundStyle(EZNTheme.primary)
                        .frame(width: 92, height: 92)
                        .background(EZNTheme.paleBlue)
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    Text("欢迎来到单词卡")
                        .font(.system(size: 23, weight: .bold))
                        .foregroundStyle(EZNTheme.textPrimary)
                    Text("为了向您提供课程等服务，单词卡会使用您的个人信息。请在使用前查看并同意《隐私政策》与《用户服务条款》。")
                        .font(.system(size: 14))
                        .foregroundStyle(EZNTheme.textSecondary)
                        .lineSpacing(6)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)

                    ScrollView {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("我们会在您使用以下功能时申请对应权限：相册与相机用于上传作业和头像；麦克风与语音识别用于朗读和录音转写；日历用于同步课表。您可以随时在系统设置中关闭。")
                                .font(.system(size: 12))
                                .foregroundStyle(EZNTheme.textSecondary)
                                .lineSpacing(5)
                            HStack(spacing: 4) {
                                Text("查看")
                                Button("《隐私政策》") { eznPolicy = .privacy }
                                Text("和")
                                Button("《用户服务条款》") { eznPolicy = .service }
                            }
                            .font(.system(size: 12))
                            .foregroundStyle(EZNTheme.primary)
                        }
                        .padding(14)
                        .background(EZNTheme.pageBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .frame(maxHeight: 190)
                    .padding(.horizontal, 24)
                    .onAppear { eznScrolled = true }

                    Text("点击“同意并继续”即表示您已阅读并同意以上协议的全部内容。")
                        .font(.system(size: 11))
                        .foregroundStyle(EZNTheme.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 28)
                }
                Spacer(minLength: 20)
                VStack(spacing: 10) {
                    Button("同意并继续") { eznOnAgree() }
                        .buttonStyle(EZNPrimaryButtonStyle())
                    Button("不同意") { eznOnDecline() }
                        .font(.system(size: 14))
                        .foregroundStyle(EZNTheme.textSecondary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 42)
                        .contentShape(Rectangle())
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 20)
            }
        }
        .sheet(item: $eznPolicy) { eznKind in
            NavigationStack { EZNPolicyScreen(eznKind: eznKind) }
        }
    }
}

struct EZNOnboardingView: View {
    let eznOnFinish: () -> Void
    @State private var eznPage = min(2, max(0, UserDefaults.standard.integer(forKey: "eznOnboardingPage")))
    @EnvironmentObject private var eznMembership: EZNMembershipStore

    var body: some View {
        ZStack {
            TabView(selection: $eznPage) {
                EZNOnboardingFeaturePage(
                    eznPageIndex: 0,
                    eznTitle: "每一次课堂，\n都看得见成长",
                    eznDescription: "课表、作业、课堂报告与老师反馈集中呈现，孩子的学习进度一目了然。",
                    eznVisual: .report
                )
                .tag(0)

                EZNOnboardingFeaturePage(
                    eznPageIndex: 1,
                    eznTitle: "把好内容，\n装进每天的生活",
                    eznDescription: "课堂回放、分级绘本与经典儿歌随时打开，让英语自然融入亲子时光。",
                    eznVisual: .content
                )
                .tag(1)

                EZNSubscriptionScreen(eznContext: .onboarding, eznOnClose: eznOnFinish)
                    .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .background(Color.white)

            VStack {
                HStack(spacing: 6) {
                    ForEach(0..<3, id: \.self) { eznIndex in
                        Capsule()
                            .fill(eznIndex == eznPage ? EZNTheme.primary : EZNTheme.primary.opacity(0.18))
                            .frame(width: eznIndex == eznPage ? 20 : 6, height: 6)
                    }
                }
                .padding(.top, 12)
                Spacer()
            }

            if eznPage < 2 {
                VStack {
                    Spacer()
                    Button(eznPage == 0 ? "继续" : "继续") {
                        withAnimation(.easeInOut(duration: 0.35)) { eznPage += 1 }
                    }
                    .buttonStyle(EZNPrimaryButtonStyle(eznHeight: 52))
                    .padding(.horizontal, 28)
                    .padding(.bottom, 22)
                }
            }
        }
    }
}

struct EZNOnboardingFeaturePage: View {
    enum EZNVisual {
        case report
        case content
    }

    let eznPageIndex: Int
    let eznTitle: String
    let eznDescription: String
    let eznVisual: EZNVisual

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 60)
            eznIllustration
                .frame(height: 330)
                .padding(.horizontal, 26)
            VStack(spacing: 12) {
                Text(eznTitle)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(EZNTheme.textPrimary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                Text(eznDescription)
                    .font(.system(size: 14))
                    .foregroundStyle(EZNTheme.textSecondary)
                    .lineSpacing(6)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 34)
            }
            .padding(.top, 24)
            Spacer()
            Spacer(minLength: 90)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            LinearGradient(
                colors: eznPageIndex == 0
                    ? [Color.eznHex(0xEFF7FF), .white]
                    : [Color.eznHex(0xFFF7EC), .white],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()
        )
    }

    @ViewBuilder
    private var eznIllustration: some View {
        switch eznVisual {
        case .report:
            ZStack {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(.white)
                    .shadow(color: EZNTheme.primary.opacity(0.12), radius: 24, y: 14)
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        EZNAvatar(eznName: "Mia", eznSize: 40)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Mia 的学习周报").font(.system(size: 14, weight: .semibold))
                            Text("本周完成 3 次课堂 · 2 份作业").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                        }
                        Spacer()
                        Text("92").font(.system(size: 28, weight: .bold)).foregroundStyle(EZNTheme.primary)
                        Text("分").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                    }
                    HStack(alignment: .bottom, spacing: 10) {
                        ForEach([0.45, 0.62, 0.55, 0.8, 0.72, 0.95], id: \.self) { eznValue in
                            Capsule()
                                .fill(LinearGradient(colors: [EZNTheme.secondaryBlue, EZNTheme.primary], startPoint: .bottom, endPoint: .top))
                                .frame(width: 18, height: 118 * eznValue)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 120, alignment: .bottom)
                    HStack {
                        Label("发音 3 星", systemImage: "star.fill").foregroundStyle(EZNTheme.warning)
                        Spacer()
                        Label("进步 15%", systemImage: "arrow.up.right").foregroundStyle(EZNTheme.success)
                    }
                    .font(.system(size: 10, weight: .medium))
                }
                .padding(20)
            }
            .rotationEffect(.degrees(-2))
        case .content:
            ZStack {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(LinearGradient(colors: [Color.eznHex(0xFFE6C7), Color.eznHex(0xFFF9F1)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .shadow(color: EZNTheme.orange.opacity(0.18), radius: 24, y: 14)
                HStack(spacing: 14) {
                    VStack(spacing: 10) {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(LinearGradient(colors: [Color.eznHex(0x3D8BD9), Color.eznHex(0x8EC9FF)], startPoint: .top, endPoint: .bottom))
                            .frame(width: 120, height: 170)
                            .overlay(
                                VStack(spacing: 8) {
                                    Image(systemName: "moon.stars.fill").font(.system(size: 28)).foregroundStyle(.white)
                                    Text("The Moon Boat").font(.system(size: 10, weight: .semibold)).foregroundStyle(.white)
                                    Text("睡前绘本 · L2").font(.system(size: 8)).foregroundStyle(.white.opacity(0.8))
                                }
                            )
                        HStack(spacing: 10) {
                            Image(systemName: "play.fill").font(.system(size: 12)).foregroundStyle(.white)
                                .frame(width: 32, height: 32).background(EZNTheme.orange).clipShape(Circle())
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Twinkle Twinkle").font(.system(size: 9, weight: .semibold))
                                Capsule().fill(EZNTheme.orange.opacity(0.3)).frame(width: 70, height: 4)
                                    .overlay(alignment: .leading) { Capsule().fill(EZNTheme.orange).frame(width: 42, height: 4) }
                            }
                        }
                        .padding(8)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    VStack(spacing: 12) {
                        ForEach(0..<3) { eznIndex in
                            HStack(spacing: 8) {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill([Color.eznHex(0xFFD3A8), Color.eznHex(0xC7E3FF), Color.eznHex(0xD9F0D0)][eznIndex])
                                    .frame(width: 46, height: 46)
                                    .overlay(Image(systemName: ["book.closed.fill", "music.note", "seal.fill"][eznIndex]).foregroundStyle(.white))
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(["A Day at the Park", "Mary Had a Lamb", "本周学习勋章"][eznIndex])
                                        .font(.system(size: 9, weight: .semibold))
                                    Text(["生活绘本", "经典儿歌", "连续学习 7 天"][eznIndex])
                                        .font(.system(size: 8))
                                        .foregroundStyle(EZNTheme.textSecondary)
                                }
                                Spacer(minLength: 0)
                            }
                            .padding(8)
                            .background(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                    }
                }
                .padding(18)
            }
            .rotationEffect(.degrees(2))
        }
    }
}
