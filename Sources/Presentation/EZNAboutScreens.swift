// Architecture: EventDrivenState
// Layer: Presentation

import SwiftUI

enum EZNPolicyKind: String, Identifiable, Hashable {
    case course
    case service
    case privacy

    var id: String { rawValue }

    var eznTitle: String {
        switch self {
        case .course: return "课程购买条款"
        case .service: return "用户服务条款"
        case .privacy: return "隐私政策"
        }
    }
}

struct EZNPolicyScreen: View {
    let eznKind: EZNPolicyKind
    @Environment(\.openURL) private var eznOpenURL
    @State private var eznCacheText = "计算中..."
    @State private var eznClearing = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                if eznKind == .privacy {
                    Text("最后更新：2024年11月27日")
                        .font(.system(size: 12))
                        .foregroundStyle(EZNTheme.textSecondary)
                }
                ForEach(Array(EZNLegalText.eznSections(eznKind).enumerated()), id: \.offset) { _, eznSection in
                    Text(eznSection.0)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(EZNTheme.textPrimary)
                        .padding(.top, 4)
                    ForEach(Array(eznSection.1.enumerated()), id: \.offset) { _, eznParagraph in
                        Text(eznParagraph)
                            .font(.system(size: 13))
                            .foregroundStyle(EZNTheme.textPrimary.opacity(0.86))
                            .lineSpacing(5)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                if eznKind == .course {
                    Text("本条款由单词卡平台与订购方签署，适用于课程课时包及会员订阅服务。具体权益以购买页面展示及实际服务为准。")
                        .font(.system(size: 13))
                        .foregroundStyle(EZNTheme.textPrimary.opacity(0.86))
                        .lineSpacing(5)
                        .padding(.top, 8)
                }
            }
            .padding(18)
        }
        .background(Color.white.ignoresSafeArea())
        .navigationTitle(eznKind.eznTitle)
        .navigationBarTitleDisplayMode(.inline)
    }
}

enum EZNLegalText {
    static func eznSections(_ eznKind: EZNPolicyKind) -> [(String, [String])] {
        switch eznKind {
        case .course:
            return [
                ("一、课程与权益", [
                    "1. 您购买的课程课时包、会员服务与积分商品，以支付成功页面及订单记录载明的数量、周期为准。",
                    "2. 课时以 0.1 课时为最小记录单位，购买、赠送与消耗均会在“我的课时”中形成流水。",
                    "3. 会员订阅通过 App Store 自动续订，您可以在系统“设置-Apple 账户-订阅”中随时管理或取消。"
                ]),
                ("二、退款与取消", [
                    "1. 购买后未使用的课程课时包，可在客服协助下申请退款；已使用的课时将按实际消耗结算。",
                    "2. 会员订阅由 Apple 按系统规则处理退款与取消，取消后权益在已付费周期结束时失效。",
                    "3. 积分、优惠券与已兑换的虚拟权益一经使用不支持退回。"
                ]),
                ("三、使用规范", [
                    "1. 课程账号及课程内容仅供家庭内部学习使用，不得录制、转售或向第三方传播。",
                    "2. 如发现异常使用、共享账号或恶意退款，平台有权暂停相应权益并核查。",
                    "3. 平台将按课程安排提供服务，因不可抗力调整课程时间的，将提前通知并协助重新安排。"
                ])
            ]
        case .service:
            return [
                ("一、总则", [
                    "在使用本应用（以下简称“本服务”）之前，请仔细阅读本用户服务条款。您开始使用本服务即表示已阅读并同意本条款。",
                    "本服务由单词卡平台提供，旨在帮助家长了解孩子的学习安排、查看课堂与作业反馈、管理学习资产与会员权益。"
                ]),
                ("二、服务内容", [
                    "1. 本服务提供课表查看、课堂与学习报告、作业提交、会员订阅、积分与学习资产管理等功能。",
                    "2. 部分内容或功能可能需要您另行购买课程或开通会员，具体以页面展示为准。",
                    "3. 本应用无需注册账号即可使用基础功能；购买会员时由 Apple 账户完成支付与验证。"
                ]),
                ("三、用户行为", [
                    "1. 您应妥善保管设备，并对通过本设备进行的操作负责。",
                    "2. 您不得利用本服务从事违法、侵权或干扰服务正常运行的行为。",
                    "3. 您上传的作业、图片与反馈内容应真实、合法，并确保拥有相应权利。"
                ]),
                ("四、知识产权", [
                    "本应用内的文字、图形、课程内容、界面设计及相关素材的知识产权归平台或相应权利人所有。",
                    "未经许可，任何单位或个人不得以任何方式复制、修改、传播或用于商业用途。"
                ]),
                ("五、变更与终止", [
                    "平台可能根据业务发展调整服务内容，并将以页面公告等合理方式通知。若您不同意变更，可停止使用本服务。",
                    "如您违反本条款，平台有权视情况限制或终止相应服务。"
                ]),
                ("六、联系我们", [
                    "如对本条款有任何疑问，请通过“我的-意见反馈”与我们联系，我们将在 1 个工作日内处理。"
                ])
            ]
        case .privacy:
            return [
                ("引言", [
                    "单词卡非常重视您的个人信息和隐私保护。本《隐私政策》适用于您使用单词卡应用及相关服务。",
                    "本政策说明我们如何收集、使用、存储和保护您的信息，以及您享有的权利。请在使用前仔细阅读。"
                ]),
                ("一、我们收集的信息", [
                    "1.1 学员信息：您主动填写的学员昵称、生日、头像，用于展示学习报告与个性化内容。",
                    "1.2 学习信息：课表、课堂记录、作业内容、学习报告与学习时长，用于提供学习服务与展示成长轨迹。",
                    "1.3 设备与日志信息：设备型号、系统版本、应用版本、网络状态与错误日志，用于保障服务稳定与安全。",
                    "1.4 订购信息：会员订阅由 Apple 处理，我们不会获取您的银行卡号或支付密码。"
                ]),
                ("二、我们如何使用信息", [
                    "2.1 提供课程与学习功能，生成学习报告与个性化推荐。",
                    "2.2 处理订单、会员权益与售后服务。",
                    "2.3 保障账户与系统安全，排查故障并改进产品体验。",
                    "2.4 在取得您单独同意后，向您发送课程提醒与活动通知。"
                ]),
                ("三、权限说明", [
                    "3.1 相机与相册：用于上传作业图片、更换头像与保存学习图片。",
                    "3.2 麦克风与语音识别：用于课堂录音、绘本朗读与实时文字转写。",
                    "3.3 日历：用于将课表同步至系统日历；如您拒绝，不影响其他功能。",
                    "3.4 您可以在系统设置中随时关闭上述权限。"
                ]),
                ("四、信息共享与披露", [
                    "4.1 除为提供服务所必需或法律法规另有规定外，我们不会向第三方出售或提供您的个人信息。",
                    "4.2 为完成图片上传，我们可能使用合规的对象存储服务；相关数据仅用于作业、头像与反馈展示。",
                    "4.3 我们不会将您的信息用于与提供服务无关的用途。"
                ]),
                ("五、信息存储与保护", [
                    "5.1 我们在中华人民共和国境内收集和产生的个人信息将存储于境内。",
                    "5.2 我们采取加密存储、访问控制等措施保护您的信息；学习记录默认保存在本机应用目录中。",
                    "5.3 我们仅在实现服务目的所必需的期限内保留您的信息，超出期限后将删除或匿名化处理。"
                ]),
                ("六、您的权利", [
                    "6.1 您可以在“我的-学员管理”中查看、修改或删除学员信息。",
                    "6.2 您可以在“关于我们-清除缓存”中清理本机临时文件。",
                    "6.3 您可以通过“我的-意见反馈”联系我们，行使查询、更正、删除等权利。"
                ])
            ]
        }
    }
}

struct EZNAboutScreen: View {
    @Environment(\.openURL) private var eznOpenURL
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @State private var eznCacheText = "计算中..."
    @State private var eznClearing = false
    @State private var eznShowClearConfirm = false

    private var eznVersion: String {
        let eznShort = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
        let eznBuild = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(eznShort) (\(eznBuild))"
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                VStack(spacing: 14) {
                    Image(systemName: "graduationcap.fill")
                        .font(.system(size: 38))
                        .foregroundStyle(EZNTheme.primary)
                        .frame(width: 82, height: 82)
                        .background(EZNTheme.paleBlue)
                        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    Text("单词卡")
                        .font(.system(size: 20, weight: .bold))
                    Text("单词卡是一家专注于少儿英语素养培养的学习平台，致力于用科学的课程体系、清晰的课堂反馈与温暖的陪伴，帮助孩子建立语言自信，提升语言理解与表达能力。")
                        .font(.system(size: 13))
                        .foregroundStyle(EZNTheme.textSecondary)
                        .lineSpacing(5)
                        .multilineTextAlignment(.leading)
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                VStack(spacing: 0) {
                    NavigationLink(value: EZNAppRoute.eznPolicy(.service)) {
                        eznRow("用户服务条款", eznValue: "")
                    }
                    Divider().padding(.leading, 16)
                    NavigationLink(value: EZNAppRoute.eznPolicy(.privacy)) {
                        eznRow("隐私政策", eznValue: "")
                    }
                    Divider().padding(.leading, 16)
                    NavigationLink(value: EZNAppRoute.eznPolicy(.course)) {
                        eznRow("课程购买条款", eznValue: "")
                    }
                    Divider().padding(.leading, 16)
                    eznRow("应用版本", eznValue: eznVersion, eznShowsArrow: false)
                    Divider().padding(.leading, 16)
                    Button {
                        eznShowClearConfirm = true
                    } label: {
                        eznRow("清除缓存", eznValue: eznClearing ? "清除中..." : eznCacheText, eznShowsArrow: false)
                    }
                    .buttonStyle(.plain)
                }
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                VStack(spacing: 6) {
                    Text("备案号：京ICP备2026000000号")
                        .font(.system(size: 11))
                        .foregroundStyle(EZNTheme.textSecondary)
                    Text("Copyright © 2026 单词卡")
                        .font(.system(size: 11))
                        .foregroundStyle(EZNTheme.textSecondary)
                }
                .padding(.top, 16)
            }
            .padding(16)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("关于我们")
        .navigationBarTitleDisplayMode(.inline)
        .task { eznRefreshCacheSize() }
        .confirmationDialog("确定清除缓存吗？", isPresented: $eznShowClearConfirm, titleVisibility: .visible) {
            Button("清除缓存", role: .destructive) { eznClearCache() }
            Button("取消", role: .cancel) {}
        } message: {
            Text("将清理临时文件与网络缓存，不会删除学习记录和会员权益。")
        }
    }

    private func eznRow(_ eznTitle: String, eznValue: String, eznShowsArrow: Bool = true) -> some View {
        HStack {
            Text(eznTitle).font(.system(size: 15)).foregroundStyle(EZNTheme.textPrimary)
            Spacer()
            if !eznValue.isEmpty {
                Text(eznValue).font(.system(size: 13)).foregroundStyle(EZNTheme.textSecondary)
            }
            if eznShowsArrow {
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(EZNTheme.textSecondary.opacity(0.6))
            }
        }
        .padding(.horizontal, 16)
        .frame(minHeight: 52)
        .contentShape(Rectangle())
    }

    private func eznRefreshCacheSize() {
        let eznTmp = FileManager.default.temporaryDirectory
        let eznSize = (try? FileManager.default.contentsOfDirectory(at: eznTmp, includingPropertiesForKeys: [.fileSizeKey]))?
            .reduce(Int64(0)) { $0 + Int64((try? $1.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0) } ?? 0
        let eznCache = URLCache.shared.currentDiskUsage + URLCache.shared.currentMemoryUsage
        let eznTotal = eznSize + Int64(eznCache)
        eznCacheText = ByteCountFormatter.string(fromByteCount: eznTotal, countStyle: .file)
    }

    private func eznClearCache() {
        guard !eznClearing else { return }
        eznClearing = true
        URLCache.shared.removeAllCachedResponses()
        let eznTmp = FileManager.default.temporaryDirectory
        if let eznItems = try? FileManager.default.contentsOfDirectory(at: eznTmp, includingPropertiesForKeys: nil) {
            for eznItem in eznItems {
                try? FileManager.default.removeItem(at: eznItem)
            }
        }
        eznClearing = false
        eznRefreshCacheSize()
        eznStore.eznNotice = "缓存已清除"
    }
}
