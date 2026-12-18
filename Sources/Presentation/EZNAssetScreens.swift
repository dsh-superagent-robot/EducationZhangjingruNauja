// Architecture: EventDrivenState
// Layer: Presentation

import SwiftUI

struct EZNClassHourScreen: View {
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @State private var eznFilter: String = "全部"
    @State private var eznShowFilter = false

    private var eznAccount: EZNRecord? { eznStore.eznLessonAccount }
    private var eznLedgers: [EZNRecord] {
        let eznAll = eznStore.eznAll(.lessonLedger).sorted { ($0.date ?? .distantPast) > ($1.date ?? .distantPast) }
        if eznFilter == "全部" { return eznAll }
        if eznFilter == "存入" { return eznAll.filter { $0.number > 0 } }
        return eznAll.filter { $0.number < 0 }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("我的课时").font(.system(size: 18, weight: .bold))
                        Spacer()
                        Text("系统课").font(.system(size: 11, weight: .medium)).foregroundStyle(EZNTheme.primary)
                            .padding(.horizontal, 10).padding(.vertical, 5).background(EZNTheme.paleBlue).clipShape(Capsule())
                    }
                    HStack(spacing: 6) {
                        EZNAvatar(eznName: eznStore.eznSelectedStudentName, eznSize: 28)
                        Text("\(eznStore.eznSelectedStudentName)的课时账户").font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                    }
                    VStack(spacing: 10) {
                        HStack {
                            eznBalanceItem("剩余课时", (eznAccount?.number ?? 0).eznLessonText(), EZNTheme.primary, eznBig: true)
                            Divider().frame(height: 38)
                            eznBalanceItem("购买", eznDouble(eznAccount?.eznValue("purchased")).eznLessonText(), EZNTheme.textPrimary)
                            Divider().frame(height: 38)
                            eznBalanceItem("赠送 / 兑换", eznDouble(eznAccount?.eznValue("gifted")).eznLessonText(), EZNTheme.warning)
                        }
                        HStack(spacing: 10) {
                            eznSmallBalance("预约中课时", eznDouble(eznAccount?.eznValue("booked")).eznLessonText())
                            eznSmallBalance("已消耗课时", eznDouble(eznAccount?.eznValue("used")).eznLessonText())
                        }
                    }
                    .padding(14)
                    .background(EZNTheme.paleBlue)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .padding(16)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                NavigationLink(value: EZNAppRoute.eznClassPackage("PKG-96")) {
                    HStack {
                        Image(systemName: "cart.fill").foregroundStyle(EZNTheme.primary)
                        Text("购买课时包").font(.system(size: 13, weight: .medium))
                        Spacer()
                        Text("查看方案").font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                        Image(systemName: "chevron.right").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                    }
                    .padding(14)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("课时流水").font(.system(size: 15, weight: .semibold))
                        Spacer()
                        Button {
                            eznShowFilter = true
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "line.3.horizontal.decrease.circle")
                                Text(eznFilter).font(.system(size: 11))
                            }
                            .foregroundStyle(EZNTheme.primary)
                        }
                        .buttonStyle(.plain)
                    }
                    if eznLedgers.isEmpty {
                        EZNEmptyState(eznIcon: "list.bullet.rectangle", eznTitle: "暂无课时流水")
                    } else {
                        VStack(spacing: 0) {
                            ForEach(eznLedgers) { eznLedger in
                                eznLedgerRow(eznLedger)
                                if eznLedger.id != eznLedgers.last?.id { Divider() }
                            }
                        }
                        .padding(.horizontal, 14)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                }
            }
            .padding(16)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("我的课时")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog("课时筛选", isPresented: $eznShowFilter, titleVisibility: .visible) {
            ForEach(["全部", "存入", "消耗"], id: \.self) { eznOption in
                Button(eznOption) { eznFilter = eznOption }
            }
            Button("取消", role: .cancel) {}
        }
    }

    private func eznDouble(_ eznString: String?) -> Double {
        Double(eznString ?? "0") ?? 0
    }

    private func eznBalanceItem(_ eznTitle: String, _ eznValue: String, _ eznColor: Color, eznBig: Bool = false) -> some View {
        VStack(spacing: 3) {
            Text(eznValue).font(.system(size: eznBig ? 26 : 17, weight: .bold)).foregroundStyle(eznColor)
            Text(eznTitle).font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }

    private func eznSmallBalance(_ eznTitle: String, _ eznValue: String) -> some View {
        VStack(spacing: 3) {
            Text(eznValue).font(.system(size: 16, weight: .semibold)).foregroundStyle(EZNTheme.textPrimary)
            Text(eznTitle).font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 9)
        .background(.white.opacity(0.7))
        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
    }

    private func eznLedgerRow(_ eznLedger: EZNRecord) -> some View {
        let eznIncoming = eznLedger.number > 0
        return HStack(alignment: .top, spacing: 10) {
            Text(eznIncoming ? "存入" : "消耗")
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(eznIncoming ? EZNTheme.success : EZNTheme.warning)
                .padding(.horizontal, 7).padding(.vertical, 4)
                .background(eznIncoming ? EZNTheme.lightSuccess : EZNTheme.lightWarning)
                .clipShape(RoundedRectangle(cornerRadius: 5))
            VStack(alignment: .leading, spacing: 3) {
                Text(eznLedger.subtitle).font(.system(size: 12, weight: .medium))
                Text(eznLedger.title).font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                Text((eznLedger.date ?? Date()).eznFormat("yyyy-MM-dd HH:mm")).font(.system(size: 9)).foregroundStyle(EZNTheme.textSecondary)
            }
            Spacer()
            Text("\(eznLedger.number > 0 ? "+" : "")\(eznLedger.number.eznLessonText()) 课时")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(eznIncoming ? EZNTheme.danger : EZNTheme.success)
        }
        .padding(.vertical, 11)
    }
}

struct EZNAssetsMakeupScreen: View {
    @EnvironmentObject private var eznStore: EZNWorkspaceStore

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("可用补课机会").font(.system(size: 13, weight: .medium)).foregroundStyle(EZNTheme.textSecondary)
                        Spacer()
                        NavigationLink(value: EZNAppRoute.eznMakeupRules) {
                            Text("规则").font(.system(size: 12)).foregroundStyle(EZNTheme.primary)
                        }
                        .buttonStyle(.plain)
                    }
                    Text(eznStore.eznMakeupBalance.eznLessonText())
                        .font(.system(size: 42, weight: .bold))
                        .foregroundStyle(EZNTheme.primary)
                    Text("开课前 24 小时内取消系统课，将消耗 1 次补课机会")
                        .font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(LinearGradient(colors: [Color.eznHex(0xF2F9FF), Color.eznHex(0xCCE6FF)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                EZNGenericAssetLedger(eznKind: .makeupLedger, eznTitle: "补课机会流水", eznAssetName: "补课机会")
            }
            .padding(16)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("我的补课机会")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct EZNGenericAssetLedger: View {
    let eznKind: EZNRecordKind
    let eznTitle: String
    let eznAssetName: String
    @EnvironmentObject private var eznStore: EZNWorkspaceStore

    private var eznRows: [EZNRecord] {
        eznStore.eznAll(eznKind).sorted { ($0.date ?? .distantPast) > ($1.date ?? .distantPast) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(eznTitle).font(.system(size: 15, weight: .semibold))
            if eznRows.isEmpty {
                EZNEmptyState(eznIcon: "tray", eznTitle: "暂无\(eznAssetName)流水")
            } else {
                VStack(spacing: 0) {
                    ForEach(eznRows) { eznRow in
                        HStack(alignment: .top, spacing: 10) {
                            Text(eznRow.status == "in" || eznRow.number > 0 ? "流入" : "消耗")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundStyle(eznRow.number > 0 ? EZNTheme.success : EZNTheme.warning)
                                .padding(.horizontal, 7).padding(.vertical, 4)
                                .background(eznRow.number > 0 ? EZNTheme.lightSuccess : EZNTheme.lightWarning)
                                .clipShape(RoundedRectangle(cornerRadius: 5))
                            VStack(alignment: .leading, spacing: 3) {
                                Text(eznRow.title).font(.system(size: 12, weight: .medium))
                                Text((eznRow.date ?? Date()).eznFormat("yyyy-MM-dd HH:mm"))
                                    .font(.system(size: 9)).foregroundStyle(EZNTheme.textSecondary)
                            }
                            Spacer()
                            Text("\(eznRow.number > 0 ? "+" : "")\(Int(eznRow.number))")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(eznRow.number > 0 ? EZNTheme.success : EZNTheme.warning)
                        }
                        .padding(.vertical, 11)
                        if eznRow.id != eznRows.last?.id { Divider() }
                    }
                }
                .padding(.horizontal, 14)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
    }
}

struct EZNMakeupRulesScreen: View {
    private let eznRules = [
        "用户购买系统课课时后，会根据购买的课时自动赠送对应次数的补课机会。",
        "补课机会有效期为购买课包的初始有效期。续费购买系统课课时后，课时有效期延长，但补课机会有效期不会延长。",
        "补课机会仅支持系统课课堂使用。当系统课课堂开课时间为 24 小时内，且账户中有可用补课机会时，可在家长端自主取消课堂，并同时消耗 1 次补课机会。",
        "如购买的系统课课时发生退款，剩余的可用补课机会也会自动收回。",
        "补课机会仅能在对应课包课时用完前使用。一旦课时完全耗尽或课时到期，该课包内剩余的补课机会将自动失效，无法继续使用。"
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                ForEach(Array(eznRules.enumerated()), id: \.offset) { eznIndex, eznRule in
                    HStack(alignment: .top, spacing: 10) {
                        Text("\(eznIndex + 1)")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 22, height: 22)
                            .background(EZNTheme.primary)
                            .clipShape(Circle())
                        Text(eznRule).font(.system(size: 13)).lineSpacing(5).foregroundStyle(EZNTheme.textPrimary.opacity(0.85))
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
            .padding(16)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("补课规则")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct EZNAssetsAssessmentScreen: View {
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @State private var eznShowDetails = false

    private var eznAvailable: Int {
        eznStore.eznAll(.assessmentInfo).filter { ["1", "2"].contains($0.status) }.count
    }
    private var eznRemaining: Double {
        eznStore.eznAll(.assessmentLedger).reduce(0) { $0 + $1.number }
    }
    private var eznUnlocked: EZNRecord? {
        eznStore.eznAll(.assessmentInfo)
            .filter { $0.status == "1" }
            .sorted { ($0.endDate ?? .distantFuture) < ($1.endDate ?? .distantFuture) }
            .first
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("机会解锁明细").font(.system(size: 13, weight: .medium))
                        Spacer()
                        Button {
                            eznShowDetails = true
                        } label: {
                            Image(systemName: "chevron.right").font(.system(size: 11)).foregroundStyle(EZNTheme.primary)
                        }
                        .buttonStyle(.plain)
                    }
                    HStack(spacing: 30) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("\(eznAvailable)").font(.system(size: 36, weight: .bold)).foregroundStyle(EZNTheme.primary)
                            Text("当前可测评").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                        }
                        VStack(alignment: .leading, spacing: 3) {
                            Text(eznRemaining.eznLessonText()).font(.system(size: 36, weight: .bold)).foregroundStyle(EZNTheme.warning)
                            Text("剩余机会资产").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                        }
                    }
                    if let eznUnlocked {
                        HStack(spacing: 6) {
                            Image(systemName: "bell.fill")
                            Text("最近 1 次可测评机会：\((eznUnlocked.endDate ?? Date()).eznFormat("M月d日")) 到期")
                        }
                        .font(.system(size: 10)).foregroundStyle(EZNTheme.primary)
                        .padding(9).frame(maxWidth: .infinity, alignment: .leading)
                        .background(LinearGradient(colors: [Color.eznHex(0xCBE5FF), Color.eznHex(0x98CBFF)], startPoint: .top, endPoint: .bottom))
                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                    }
                }
                .padding(18)
                .background(LinearGradient(colors: [Color.eznHex(0xEAF4FF), Color.eznHex(0xC8E2FF)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                HStack {
                    NavigationLink(value: EZNAppRoute.eznAssessmentRules) {
                        Text("测评规则").font(.system(size: 12)).foregroundStyle(EZNTheme.primary)
                    }
                    .buttonStyle(.plain)
                    Spacer()
                    Text("完成测评将消耗 1 次机会").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                }
                .padding(.horizontal, 4)

                EZNGenericAssetLedger(eznKind: .assessmentLedger, eznTitle: "测评机会流水", eznAssetName: "蓝思测评机会")
            }
            .padding(16)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("我的蓝思测评机会")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $eznShowDetails) {
            EZNAssessmentDetailSheet()
        }
    }
}

struct EZNAssessmentDetailSheet: View {
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @Environment(\.dismiss) private var eznDismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    HStack(spacing: 8) {
                        Image(systemName: "info.circle.fill").foregroundStyle(EZNTheme.warning)
                        Text("蓝思测评机会需满足对应课程条件后自动解锁，解锁完成后才会展示在此处。")
                            .font(.system(size: 11)).foregroundStyle(EZNTheme.warning)
                    }
                    .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                    .background(EZNTheme.lightWarning)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    ForEach(eznStore.eznAll(.assessmentInfo).sorted { $0.code < $1.code }) { eznInfo in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(eznInfo.subtitle).font(.system(size: 12, weight: .medium))
                                Text("解锁：\((eznInfo.date ?? Date()).eznFormat("yyyy-MM-dd"))")
                                    .font(.system(size: 9)).foregroundStyle(EZNTheme.textSecondary)
                                Text("过期：\((eznInfo.endDate ?? Date()).eznFormat("yyyy-MM-dd"))")
                                    .font(.system(size: 9)).foregroundStyle(EZNTheme.textSecondary)
                            }
                            Spacer()
                            let eznStatus = Int(eznInfo.status) ?? 0
                            Text(["待解锁", "已解锁", "测评中", "已完成", "已过期"][max(0, min(4, eznStatus))])
                                .font(.system(size: 10, weight: .medium))
                                .foregroundStyle(eznStatus == 1 ? .white : EZNTheme.warning)
                                .padding(.horizontal, 8).padding(.vertical, 4)
                                .background(eznStatus == 1 ? EZNTheme.secondaryBlue : EZNTheme.lightWarning)
                                .clipShape(Capsule())
                        }
                        .padding(12)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                }
                .padding(16)
            }
            .background(EZNTheme.pageBackground.ignoresSafeArea())
            .navigationTitle("机会解锁明细")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("关闭") { eznDismiss() } } }
        }
        .presentationDetents([.medium])
    }
}

struct EZNAssessmentRulesScreen: View {
    private let eznRules: [(String, String)] = [
        ("剩余蓝思测评机会", "指账户当前未消耗、未处于冻结状态的剩余有效机会，包含已解锁与未解锁的机会。"),
        ("蓝思机会解锁", "首次蓝思机会于课包首课完课后 30 天解锁；第二次及以后蓝思机会解锁间隔 180 天。"),
        ("测评机会增加", "购买包含蓝思测评权益的对应课包，系统自动发放对应数量的蓝思测评机会。"),
        ("测评机会减少", "成功完整完成 1 次蓝思测评，实时扣除 1 次测评机会；已解锁的测评机会 21 天内未使用自动失效作废；办理课包退费时，系统同步扣除该课包附赠的机会。")
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(eznRules, id: \.0) { eznRule in
                    VStack(alignment: .leading, spacing: 5) {
                        Text(eznRule.0).font(.system(size: 14, weight: .semibold))
                        Text(eznRule.1).font(.system(size: 12)).foregroundStyle(EZNTheme.textSecondary).lineSpacing(4)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
            .padding(16)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("测评规则")
        .navigationBarTitleDisplayMode(.inline)
    }
}
