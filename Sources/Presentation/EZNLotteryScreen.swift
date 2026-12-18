// Architecture: EventDrivenState
// Layer: Presentation

import SwiftUI

struct EZNLotteryScreen: View {
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @AppStorage("ezn.lottery.draws") private var eznDraws = 3
    @State private var eznRotation: Double = 0
    @State private var eznSpinning = false
    @State private var eznResult: String?
    @State private var eznShowResult = false
    @State private var eznNotice: String?

    private let eznRewards = ["50 积分", "英文绘本", "100 积分", "体验课", "定制水杯", "谢谢参与"]

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                ZStack(alignment: .bottomLeading) {
                    LinearGradient(colors: [Color.eznHex(0xFFE9B8), Color.eznHex(0xFFBE5F)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("幸运大转盘").font(.system(size: 24, weight: .bold))
                        Text("完成任务即可获得抽奖机会").font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                        Text("剩余次数 \(eznDraws)").font(.system(size: 13, weight: .semibold)).foregroundStyle(EZNTheme.danger)
                    }
                    .padding(18)
                }
                .frame(height: 105)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                ZStack {
                    Circle()
                        .fill(LinearGradient(colors: [Color.eznHex(0xFFF8E8), Color.eznHex(0xFFE0AC)], startPoint: .top, endPoint: .bottom))
                        .frame(width: 300, height: 300)
                    EZNLotteryWheel(eznRewards: eznRewards)
                        .frame(width: 280, height: 280)
                        .rotationEffect(.degrees(eznRotation))
                    VStack(spacing: 3) {
                        Image(systemName: "arrowtriangle.down.fill").font(.system(size: 30)).foregroundStyle(EZNTheme.danger)
                        Text("抽奖").font(.system(size: 11, weight: .bold)).foregroundStyle(.white)
                    }
                    .padding(8)
                    .background(EZNTheme.danger)
                    .clipShape(Circle())
                    .padding(.bottom, 140)
                }
                .padding(.top, 8)

                Button {
                    Task { await eznSpin() }
                } label: {
                    Text(eznSpinning ? "抽奖中..." : (eznDraws > 0 ? "立即抽奖" : "做任务 得次数"))
                }
                .buttonStyle(EZNPrimaryButtonStyle(eznColor: eznDraws > 0 ? EZNTheme.danger : EZNTheme.textSecondary))
                .disabled(eznSpinning)
                .padding(.horizontal, 30)

                HStack {
                    NavigationLink(value: EZNAppRoute.eznLotteryRecords) {
                        Text("我的奖励").font(.system(size: 12)).foregroundStyle(EZNTheme.primary)
                    }
                    .buttonStyle(.plain)
                    Spacer()
                    NavigationLink(value: EZNAppRoute.eznTaskCenter) {
                        Text("做任务得次数").font(.system(size: 12)).foregroundStyle(EZNTheme.primary)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 8)

                VStack(alignment: .leading, spacing: 8) {
                    Text("中奖记录").font(.system(size: 15, weight: .semibold))
                    if eznStore.eznAll(.lotteryRecord).isEmpty {
                        EZNEmptyState(eznIcon: "gift", eznTitle: "还没有中奖记录")
                    } else {
                        ForEach(eznStore.eznAll(.lotteryRecord).sorted { ($0.date ?? .distantPast) > ($1.date ?? .distantPast) }) { eznRecord in
                            HStack {
                                Image(systemName: "gift.fill").foregroundStyle(EZNTheme.warning)
                                Text(eznRecord.title).font(.system(size: 12))
                                Spacer()
                                Text((eznRecord.date ?? Date()).eznFormat("M月d日")).font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                            }
                            .padding(10)
                            .background(EZNTheme.pageBackground)
                            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                        }
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .padding(16)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("抽奖活动")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $eznShowResult) {
            EZNLotteryResultSheet(eznReward: eznResult ?? "谢谢参与") {
                eznShowResult = false
            }
        }
        .eznToast($eznNotice)
    }

    private func eznSpin() async {
        guard !eznSpinning else { return }
        guard eznDraws > 0 else {
            eznNotice = "抽奖次数不足，去完成分享或邀请任务吧"
            return
        }
        eznSpinning = true
        eznDraws -= 1
        let eznIndex = Int.random(in: 0...5)
        let eznTarget = 3600.0 + Double(eznIndex * 60 + 30)
        withAnimation(.easeOut(duration: 6.5)) {
            eznRotation += eznTarget
        }
        let eznReward = eznRewards[eznIndex]
        let eznRecord = EZNRecord(
            kind: .lotteryRecord,
            code: "LOT-\(Int(Date().timeIntervalSince1970))",
            title: eznReward,
            subtitle: eznReward == "谢谢参与" ? "未中奖" : "抽中奖励",
            status: eznReward == "英文绘本" ? "pendingAddress" : (eznReward == "谢谢参与" ? "none" : "won"),
            date: Date(),
            tags: [eznReward]
        )
        try? await Task.sleep(nanoseconds: 6_500_000_000)
        if eznReward != "谢谢参与" {
            _ = await eznStore.eznSave(eznRecord)
        }
        eznResult = eznReward
        try? await Task.sleep(nanoseconds: 500_000_000)
        eznSpinning = false
        eznShowResult = true
    }
}

struct EZNLotteryWheel: View {
    let eznRewards: [String]

    var body: some View {
        GeometryReader { eznProxy in
            let eznSize = min(eznProxy.size.width, eznProxy.size.height)
            let eznRadius = eznSize / 2
            ZStack {
                ForEach(0..<6, id: \.self) { eznIndex in
                    let eznStart = Double(eznIndex) * 60 + 10
                    let eznEnd = eznStart + 40
                    Path { eznPath in
                        let eznCenter = CGPoint(x: eznRadius, y: eznRadius)
                        eznPath.move(to: eznCenter)
                        eznPath.addArc(
                            center: eznCenter,
                            radius: eznRadius - 8,
                            startAngle: .degrees(eznStart - 90),
                            endAngle: .degrees(eznEnd - 90),
                            clockwise: false
                        )
                        eznPath.closeSubpath()
                    }
                    .fill(eznIndex % 2 == 0 ? Color.eznHex(0xFFF6E3) : Color.eznHex(0xFFE7C0))
                    .overlay(
                        Path { eznPath in
                            let eznCenter = CGPoint(x: eznRadius, y: eznRadius)
                            eznPath.move(to: eznCenter)
                            eznPath.addArc(
                                center: eznCenter,
                                radius: eznRadius - 8,
                                startAngle: .degrees(eznStart - 90),
                                endAngle: .degrees(eznEnd - 90),
                                clockwise: false
                            )
                            eznPath.closeSubpath()
                        }
                        .stroke(Color.white, lineWidth: 2)
                    )
                }
                ForEach(0..<6, id: \.self) { eznIndex in
                    let eznAngle = (Double(eznIndex) * 60 + 30 - 90) * .pi / 180
                    Text(eznRewards[eznIndex])
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(EZNTheme.textPrimary)
                        .rotationEffect(.degrees(Double(eznIndex) * 60 + 30))
                        .offset(
                            x: cos(eznAngle) * eznRadius * 0.62,
                            y: sin(eznAngle) * eznRadius * 0.62
                        )
                }
                Circle()
                    .fill(EZNTheme.danger)
                    .frame(width: 54, height: 54)
                    .overlay(Image(systemName: "sparkles").foregroundStyle(.white))
            }
        }
    }
}

struct EZNLotteryResultSheet: View {
    let eznReward: String
    let eznOnClose: () -> Void
    @EnvironmentObject private var eznStore: EZNWorkspaceStore

    var body: some View {
        NavigationStack {
            VStack(spacing: 14) {
                Image(systemName: eznReward == "谢谢参与" ? "hand.wave.fill" : "gift.fill")
                .font(.system(size: 48))
                .foregroundStyle(eznReward == "谢谢参与" ? EZNTheme.textSecondary : EZNTheme.warning)
            Text(eznReward == "谢谢参与" ? "谢谢参与" : "恭喜中奖").font(.system(size: 22, weight: .bold))
            Text(eznReward).font(.system(size: 16, weight: .medium)).foregroundStyle(EZNTheme.primary)
            if eznReward == "英文绘本" {
                Text("请填写收货地址，我们会在 10 个工作日内为您寄出。")
                    .font(.system(size: 12)).foregroundStyle(EZNTheme.textSecondary).multilineTextAlignment(.center)
                NavigationLink(value: EZNAppRoute.eznAddresses) {
                    Text("填写收货地址").font(.system(size: 14, weight: .semibold)).foregroundStyle(.white)
                        .frame(maxWidth: .infinity).frame(height: 46).background(EZNTheme.primary).clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
                Button("完成") { eznOnClose() }
                    .buttonStyle(EZNOutlineButtonStyle())
                Text("奖励可在“我的奖励”中查看").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
            }
            .padding(24)
            .navigationDestination(for: EZNAppRoute.self) { EZNRouteView(eznRoute: $0) }
        }
        .presentationDetents([.height(340)])
    }
}

struct EZNLotteryRecordsScreen: View {
    @EnvironmentObject private var eznStore: EZNWorkspaceStore

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                if eznStore.eznAll(.lotteryRecord).isEmpty {
                    EZNEmptyState(eznIcon: "gift", eznTitle: "暂无奖励记录")
                } else {
                    ForEach(eznStore.eznAll(.lotteryRecord).sorted { ($0.date ?? .distantPast) > ($1.date ?? .distantPast) }) { eznRecord in
                        HStack(spacing: 12) {
                            Image(systemName: "gift.fill").font(.system(size: 20)).foregroundStyle(EZNTheme.warning)
                                .frame(width: 42, height: 42).background(EZNTheme.lightWarning).clipShape(RoundedRectangle(cornerRadius: 10))
                            VStack(alignment: .leading, spacing: 3) {
                                Text(eznRecord.title).font(.system(size: 14, weight: .semibold))
                                Text((eznRecord.date ?? Date()).eznFormat("yyyy-MM-dd HH:mm")).font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                            }
                            Spacer()
                            Text(eznRecord.status == "won" ? "已发放" : (eznRecord.status == "pendingAddress" ? "待填地址" : "未中奖"))
                                .font(.system(size: 10)).foregroundStyle(eznRecord.status == "won" ? EZNTheme.success : EZNTheme.textSecondary)
                        }
                        .padding(14).background(.white).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                }
            }
            .padding(16)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("我的奖励")
        .navigationBarTitleDisplayMode(.inline)
    }
}
